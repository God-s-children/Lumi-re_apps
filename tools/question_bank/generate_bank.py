#!/usr/bin/env python3
"""
Générateur batch reprenable de la banque de questions.

Sans clé API : utilise --seeded-pilot pour recopier/étendre depuis un modèle
local, ou --dry-run pour afficher le plan de chapitres à couvrir.

Avec API :
  OPENAI_API_KEY / OPENAI_BASE_URL  (compatible Ollama)
  ANTHROPIC_API_KEY
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from collections import Counter
from pathlib import Path
from typing import Any

from common import (
    BANK_DIR,
    DEFAULT_CORPUS_GZ,
    ID_RE,
    TYPE_WEIGHTS,
    TYPES,
    close_corpus,
    load_book_json,
    open_corpus,
    verse_exists,
    verse_text,
)


SYSTEM_PROMPT = """Tu es un auteur de quiz biblique protestant francophone.
Texte de référence exclusif : Louis Segond 1910 (fourni verset par verset).
Retourne UNIQUEMENT un tableau JSON valide `[ {...}, {...} ]` sans texte autour ni objets hors du tableau.
Règles strictes (alignées sur validate_bank.py / schema.json) :
- 100 % original, jamais de reformulation paresseuse d'un autre quiz.
- Aucun indice grammatical français (pas de trou devinable sans connaître le récit).
- Distracteurs plausibles de la même catégorie (personnage/lieu/fait).
- Champs obligatoires par question : id, book_id, chapter, verse_start, verse_end,
  reference, difficulty (1|2|3), type, prompt, answer, explanation (≥ 12 car.), tags.
- passage_hint : string ou null ; jamais un spoiler de la réponse.
- mcq / fill_fact : exactement 4 choices distincts ; answer = index entier 0..3 ;
  la réponse correcte ne doit PAS apparaître mot pour mot dans prompt ;
  longueurs des choices équilibrées (ratio max/min ≤ 4).
- true_false : answer = booléen JSON true ou false (pas de chaîne, pas de choices).
  Exemple : {"type":"true_false","prompt":"Vrai ou faux : …","answer":true, …}
- match_pairs : 3 ou 4 objets dans pairs ; chaque {left, right} EST déjà la bonne paire
  alignée ; answer vaut TOUJOURS [0, 1, …, n-1] (jamais une permutation des droits).
  Exemple : "pairs":[{"left":"Pierre","right":"disciple"},…], "answer":[0,1,2]
- order_events : 3 ou 4 items distincts déjà dans l'ordre chronologique correct ;
  answer = [0, 1, …, n-1].
- fill_fact : trou factuel / nom propre uniquement ; prompt DOIT contenir exactement
  « ____ » ; 4 choices ; answer = 0..3. ≤ 15 % du livre.
  Exemple : {"type":"fill_fact","prompt":"Jésus dit : pêcheurs d'____.","choices":["hommes","poissons","rois","anges"],"answer":0, …}
- explanation : 1–2 phrases courtes + référence exacte (ex. Marc 2.5).
- id : motif Livre-CC-NNN (ex. Mark-01-003, 1Sam-01-001, Ps-119-001).
- Ne répète aucun prompt déjà fourni dans la liste des énoncés existants.
"""

VERSE_CHUNK = 40
VERSE_CHUNK_THRESHOLD = 60
BATCH_SIZE = 10


def call_openai_compatible(prompt: str, model: str) -> str:
    base = os.environ.get("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
    key = os.environ.get("OPENAI_API_KEY", "")
    if not key and "11434" not in base:
        raise RuntimeError(
            "OPENAI_API_KEY manquant (ou configurez Ollama via OPENAI_BASE_URL)"
        )
    body = {
        "model": model,
        "temperature": 0.4,
        "messages": [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": prompt},
        ],
    }
    req = urllib.request.Request(
        f"{base}/chat/completions",
        data=json.dumps(body).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            **({"Authorization": f"Bearer {key}"} if key else {}),
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=180) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    return data["choices"][0]["message"]["content"]


def _anthropic_request(body: dict[str, Any], key: str) -> dict[str, Any]:
    req = urllib.request.Request(
        "https://api.anthropic.com/v1/messages",
        data=json.dumps(body).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "x-api-key": key,
            "anthropic-version": "2023-06-01",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=180) as resp:
        return json.loads(resp.read().decode("utf-8"))


def call_anthropic(prompt: str, model: str) -> str:
    """Appelle Messages API ; agrège tous les blocs content de type text.

    Désactive le thinking (évite max_tokens consommé en réflexion seule).
    Si l'API refuse le champ thinking (HTTP 400), réessaie une fois sans.
    """
    key = os.environ.get("ANTHROPIC_API_KEY")
    if not key:
        raise RuntimeError("ANTHROPIC_API_KEY manquant")
    base_body: dict[str, Any] = {
        "model": model,
        "max_tokens": 8192,
        "system": SYSTEM_PROMPT,
        "messages": [{"role": "user", "content": prompt}],
    }
    body = {**base_body, "thinking": {"type": "disabled"}}
    try:
        data = _anthropic_request(body, key)
    except urllib.error.HTTPError as e:
        if e.code != 400:
            raise
        # Modèle ancien / champ inconnu : retry sans thinking.
        data = _anthropic_request(base_body, key)
    return anthropic_text_from_response(data)


def anthropic_text_from_response(data: dict[str, Any]) -> str:
    """Extrait le texte utile d'une réponse Messages (ignore thinking, etc.)."""
    blocks = data.get("content") or []
    texts: list[str] = []
    types: list[str] = []
    for block in blocks:
        if not isinstance(block, dict):
            types.append(type(block).__name__)
            continue
        btype = block.get("type") or "?"
        types.append(str(btype))
        if btype == "text" and isinstance(block.get("text"), str):
            texts.append(block["text"])
    if not texts:
        raise RuntimeError(
            "Réponse Anthropic sans bloc text ; types reçus : "
            + (", ".join(types) if types else "(content vide)")
        )
    return "\n".join(texts)


def _dicts_from_parsed(parsed: Any) -> list[dict[str, Any]]:
    """Normalise un nœud JSON en liste de dicts question."""
    if isinstance(parsed, list):
        return [x for x in parsed if isinstance(x, dict)]
    if isinstance(parsed, dict):
        qs = parsed.get("questions")
        if isinstance(qs, list):
            return [x for x in qs if isinstance(x, dict)]
        return [parsed]
    return []


def extract_json_list(text: str) -> list[dict[str, Any]]:
    """Parse tableau `[...]`, objet `{"questions":[...]}`, ou objets JSON consécutifs.

    Gère fences markdown, `{...}\\n{...}`, `{...}, {...}`, texte avant/après,
    et réponses partiellement tronquées (garde les objets déjà décodés).
    """
    raw = text.strip()
    fence = re.search(r"```(?:json)?\s*([\s\S]*?)```", raw, re.IGNORECASE)
    if fence:
        raw = fence.group(1).strip()

    # Tentative : JSON entier (tableau ou objet enveloppe).
    try:
        whole = json.loads(raw)
        out = _dicts_from_parsed(whole)
        if out:
            return out
    except json.JSONDecodeError:
        pass

    # Boucle raw_decode : objets/tableaux consécutifs, virgules, texte parasite.
    decoder = json.JSONDecoder()
    collected: list[dict[str, Any]] = []
    idx = 0
    n = len(raw)
    while idx < n:
        while idx < n and raw[idx] not in "{[":
            idx += 1
        if idx >= n:
            break
        try:
            parsed, end = decoder.raw_decode(raw, idx)
        except json.JSONDecodeError:
            # Troncature ou caractère invalide : avancer d'un cran pour tenter
            # le prochain objet éventuel.
            idx += 1
            continue
        collected.extend(_dicts_from_parsed(parsed))
        idx = end
    if collected:
        return collected
    raise ValueError("Pas de JSON tableau/objet dans la réponse modèle")


def next_id(book_id: str, chapter: int, existing: set[str]) -> str:
    n = 1
    while True:
        qid = f"{book_id}-{chapter:02d}-{n:03d}"
        if qid not in existing:
            return qid
        n += 1


def load_plan(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def chapter_verses(
    con, book_id: str, chapter: int
) -> list[tuple[int, str]]:
    verses: list[tuple[int, str]] = []
    for num in range(1, 400):
        t = verse_text(con, book_id, chapter, num)
        if t is None:
            break
        verses.append((num, t))
    return verses


def verse_slices(
    verses: list[tuple[int, str]],
) -> list[list[tuple[int, str]]]:
    """Découpe les chapitres trop longs (ex. Ps 119) en tranches de 40."""
    if len(verses) <= VERSE_CHUNK_THRESHOLD:
        return [verses]
    return [
        verses[i : i + VERSE_CHUNK]
        for i in range(0, len(verses), VERSE_CHUNK)
    ]


def allocate_types(
    n: int,
    book_fill_so_far: int,
    book_total_so_far: int,
    *,
    book_type_counts: Counter[str] | None = None,
) -> list[str]:
    """Répartition des types pour un lot, en respectant fill_fact ≤ 15 % livre."""
    if n <= 0:
        return []
    counts = book_type_counts or Counter()
    # Favoriser les types sous-représentés vs TYPE_WEIGHTS.
    raw: list[str] = []
    for i in range(n):
        projected = book_total_so_far + len(raw) + 1
        max_fills = max(0, int(projected * 0.15) - book_fill_so_far)
        fills_in_batch = sum(1 for t in raw if t == "fill_fact")
        scores: dict[str, float] = {}
        for t, w in TYPE_WEIGHTS.items():
            have = counts.get(t, 0) + sum(1 for x in raw if x == t)
            target = w * max(projected, 1)
            deficit = target - have
            scores[t] = deficit + w  # léger biais vers le poids nominal
            if t == "fill_fact" and fills_in_batch >= max_fills:
                scores[t] = -1e9
        # Au moins 1 true_false dans un lot ≥ 5 si encore rare.
        pick = max(scores, key=lambda k: scores[k])
        raw.append(pick)
    if n >= 5 and "true_false" not in raw:
        for j, t in enumerate(raw):
            if t == "mcq" and raw.count("mcq") > 1:
                raw[j] = "true_false"
                break
    if n >= 6 and "fill_fact" not in raw:
        projected = book_total_so_far + n
        max_fills = max(0, int(projected * 0.15) - book_fill_so_far)
        if max_fills > 0:
            for j, t in enumerate(raw):
                if t == "mcq" and raw.count("mcq") > 1:
                    raw[j] = "fill_fact"
                    break
    return raw[:n]


def validate_question_local(
    q: dict[str, Any],
    *,
    book_id: str,
    chapter: int,
    con,
    existing_prompts: set[str],
    existing_ids: set[str],
) -> list[str]:
    """Miroir des règles de validate_bank.py pour une question isolée."""
    errs: list[str] = []
    for field in (
        "id",
        "book_id",
        "chapter",
        "verse_start",
        "verse_end",
        "reference",
        "difficulty",
        "type",
        "prompt",
        "answer",
        "explanation",
        "tags",
    ):
        if field not in q:
            errs.append(f"champ obligatoire manquant: {field}")
    if "id" in q:
        if not ID_RE.match(str(q["id"])):
            errs.append(f"id invalide {q['id']!r}")
        if q["id"] in existing_ids:
            errs.append(f"id en double {q['id']}")
    if q.get("book_id") != book_id:
        errs.append("book_id incohérent")
    if q.get("chapter") != chapter:
        errs.append(f"chapter={q.get('chapter')} ≠ {chapter}")
    if q.get("difficulty") not in (1, 2, 3):
        errs.append("difficulty invalide")
    t = q.get("type")
    if t not in TYPES:
        errs.append(f"type inconnu {t!r}")
    prompt = (q.get("prompt") or "").strip()
    if len(prompt) < 8:
        errs.append("prompt trop court")
    if prompt in existing_prompts:
        errs.append("énoncé en double")
    if len((q.get("explanation") or "")) < 12:
        errs.append("explanation trop courte")
    if not isinstance(q.get("tags"), list):
        errs.append("tags doit être une liste")

    vs = int(q.get("verse_start") or 0)
    ve = int(q.get("verse_end") or 0)
    if ve < vs:
        errs.append("verse_end < verse_start")
    if book_id and chapter and vs:
        if not verse_exists(con, book_id, chapter, vs):
            errs.append(f"verset {book_id}.{chapter}.{vs} absent du corpus")
        if ve != vs and not verse_exists(con, book_id, chapter, ve):
            errs.append(f"verset {book_id}.{chapter}.{ve} absent du corpus")

    if t in ("mcq", "fill_fact"):
        choices = q.get("choices") or []
        if len(choices) != 4:
            errs.append(f"{t} exige 4 choices")
        elif len(set(choices)) != 4:
            errs.append("choices dupliqués")
        ans = q.get("answer")
        if not isinstance(ans, int) or not 0 <= ans < 4:
            errs.append("answer index invalide")
        elif choices and 0 <= ans < len(choices):
            correct = choices[ans]
            if correct and correct in prompt:
                errs.append("la réponse apparaît mot pour mot dans l'énoncé")
            lens = [len(c) for c in choices]
            if min(lens) > 0 and max(lens) / min(lens) > 4:
                errs.append("choices de longueurs trop déséquilibrées")
    elif t == "true_false":
        if not isinstance(q.get("answer"), bool):
            errs.append("true_false.answer doit être bool")
    elif t == "match_pairs":
        pairs = q.get("pairs") or []
        if not 3 <= len(pairs) <= 4:
            errs.append("match_pairs exige 3–4 pairs")
        ans = q.get("answer")
        if not isinstance(ans, list) or len(ans) != len(pairs):
            errs.append("match_pairs.answer doit lister un index par paire")
        else:
            for p in pairs:
                if not isinstance(p, dict) or "left" not in p or "right" not in p:
                    errs.append("pair doit avoir left/right")
                    break
    elif t == "order_events":
        items = q.get("items") or []
        if not 3 <= len(items) <= 4:
            errs.append("order_events exige 3–4 items")
        if len(set(items)) != len(items):
            errs.append("items dupliqués")
        ans = q.get("answer")
        if not isinstance(ans, list) or sorted(ans) != list(range(len(items))):
            errs.append("order_events.answer doit être une permutation")

    # Propriétés additionnelles hors schéma : on tolère puis on nettoie.
    return errs


def _as_int(value: Any, default: int | None = None) -> int | None:
    if isinstance(value, bool):
        return int(value)
    if isinstance(value, int):
        return value
    if isinstance(value, float) and value.is_integer():
        return int(value)
    if isinstance(value, str):
        s = value.strip()
        if re.fullmatch(r"-?\d+", s):
            return int(s)
    return default


def _as_bool(value: Any) -> bool | None:
    if isinstance(value, bool):
        return value
    if isinstance(value, (int, float)) and value in (0, 1):
        return bool(value)
    if isinstance(value, str):
        s = value.strip().lower()
        if s in ("true", "vrai", "yes", "1"):
            return True
        if s in ("false", "faux", "no", "0"):
            return False
    return None


def _as_int_list(value: Any) -> list[int] | None:
    if not isinstance(value, list):
        return None
    out: list[int] = []
    for x in value:
        n = _as_int(x)
        if n is None:
            return None
        out.append(n)
    return out


def coerce_match_pairs_answer(q: dict[str, Any]) -> dict[str, Any]:
    """Chaque {left,right} est déjà la bonne paire → answer = [0,1,...,n-1]."""
    if q.get("type") != "match_pairs":
        return q
    pairs = q.get("pairs") or []
    if isinstance(pairs, list) and pairs:
        q = dict(q)
        q["answer"] = list(range(len(pairs)))
    return q


def repair_loaded_questions(questions: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Répare les match_pairs déjà présents (answer parfois permuté par le modèle)."""
    return [coerce_match_pairs_answer(dict(q)) for q in questions]


def normalize_question(
    q: dict[str, Any],
    *,
    book_id: str,
    chapter: int,
    qid: str,
    forced_type: str | None,
) -> dict[str, Any]:
    """Nettoie / force les champs canoniques avant écriture."""
    out = dict(q)
    out["id"] = qid
    out["book_id"] = book_id
    out["chapter"] = chapter
    if forced_type and out.get("type") not in TYPES:
        out["type"] = forced_type
    elif out.get("type") not in TYPES and forced_type:
        out["type"] = forced_type
    out.setdefault("passage_hint", None)
    out.setdefault("tags", [])
    if not isinstance(out["tags"], list):
        out["tags"] = [str(out["tags"])]

    # Coercitions numériques / booléennes (réponses modèle souvent en chaînes).
    for key in ("verse_start", "verse_end", "difficulty", "chapter"):
        if key in out:
            n = _as_int(out[key])
            if n is not None:
                out[key] = n
    out["chapter"] = chapter

    t = out.get("type")
    if t == "true_false":
        b = _as_bool(out.get("answer"))
        if b is not None:
            out["answer"] = b
        out.pop("choices", None)
    elif t in ("mcq", "fill_fact"):
        choices = out.get("choices")
        if isinstance(choices, list):
            out["choices"] = [str(c) for c in choices]
        ans = _as_int(out.get("answer"))
        if ans is not None:
            out["answer"] = ans
        if t == "fill_fact":
            prompt = str(out.get("prompt") or "")
            if "____" not in prompt and "___" in prompt:
                out["prompt"] = prompt.replace("___", "____", 1)
            elif "____" not in prompt and "…" in prompt:
                out["prompt"] = prompt.replace("…", "____", 1)
            elif "____" not in prompt and "..." in prompt:
                out["prompt"] = prompt.replace("...", "____", 1)
    elif t == "match_pairs":
        out = coerce_match_pairs_answer(out)
    elif t == "order_events":
        items = out.get("items")
        if isinstance(items, list):
            out["items"] = [str(it) for it in items]
            n = len(out["items"])
            ans = _as_int_list(out.get("answer"))
            if ans is None or sorted(ans) != list(range(n)):
                # items déjà chronologiques → identité.
                out["answer"] = list(range(n))
            else:
                out["answer"] = ans

    allowed = {
        "id",
        "book_id",
        "chapter",
        "verse_start",
        "verse_end",
        "reference",
        "difficulty",
        "type",
        "prompt",
        "passage_hint",
        "choices",
        "pairs",
        "items",
        "answer",
        "explanation",
        "tags",
    }
    cleaned = {k: out[k] for k in allowed if k in out}
    t = cleaned.get("type")
    if t not in ("mcq", "fill_fact"):
        cleaned.pop("choices", None)
    if t != "match_pairs":
        cleaned.pop("pairs", None)
    if t != "order_events":
        cleaned.pop("items", None)
    if t == "match_pairs":
        cleaned = coerce_match_pairs_answer(cleaned)
    return cleaned


def build_batch_prompt(
    *,
    book_id: str,
    chapter: int,
    verses: list[tuple[int, str]],
    type_quota: list[str],
    existing_prompts: list[str],
    id_examples: list[str],
) -> str:
    quota = Counter(type_quota)
    quota_txt = ", ".join(f"{n}× {t}" for t, n in quota.items())
    verses_txt = "\n".join(f"{book_id}.{chapter}.{n}: {t}" for n, t in verses)
    existing_txt = (
        "\n".join(f"- {p}" for p in existing_prompts[-40:])
        if existing_prompts
        else "(aucun)"
    )
    ids_txt = ", ".join(id_examples) if id_examples else f"{book_id}-{chapter:02d}-001…"
    return (
        f"Livre={book_id} chapitre={chapter}.\n"
        f"Génère EXACTEMENT {len(type_quota)} questions en un seul tableau JSON.\n"
        f"Répartition imposée des types : {quota_txt}.\n"
        f"Ids à utiliser (dans l'ordre) : {ids_txt}.\n"
        f"Verse_start/verse_end doivent exister dans les versets fournis.\n"
        f"reference : forme française courte (ex. « Marc {chapter}.3-4 »).\n"
        "Rappels formats :\n"
        '- true_false → "answer": true  (booléen JSON, pas "true", pas de choices)\n'
        '- fill_fact → "prompt": "... ____ ...", 4 choices, "answer": 0..3\n'
        '- match_pairs → chaque {left,right} est la bonne paire ; '
        '"answer": [0,1,...,n-1]\n\n'
        f"Versets Louis Segond 1910 :\n{verses_txt}\n\n"
        f"Énoncés déjà présents pour ce chapitre (NE PAS les répéter) :\n"
        f"{existing_txt}\n\n"
        "Réponds uniquement avec un tableau JSON `[...]` d'objets question."
    )


def call_provider(provider: str, prompt: str, model: str) -> str:
    if provider == "openai":
        return call_openai_compatible(prompt, model)
    return call_anthropic(prompt, model)


def call_with_retry(
    provider: str, prompt: str, model: str, *, attempts: int = 2
) -> list[dict[str, Any]]:
    """1 retry auto sur JSON invalide, 429 ou erreur réseau."""
    last_err: Exception | None = None
    for attempt in range(attempts):
        try:
            raw = call_provider(provider, prompt, model)
            return extract_json_list(raw)
        except urllib.error.HTTPError as e:
            last_err = e
            if e.code == 429 and attempt + 1 < attempts:
                time.sleep(2.0 * (attempt + 1))
                continue
            if attempt + 1 < attempts:
                time.sleep(1.0)
                continue
            raise
        except urllib.error.URLError as e:
            last_err = e
            if attempt + 1 < attempts:
                time.sleep(1.5)
                continue
            raise
        except (ValueError, json.JSONDecodeError, RuntimeError, KeyError) as e:
            last_err = e
            if attempt + 1 < attempts:
                continue
            raise
    assert last_err is not None
    raise last_err


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--corpus", default=str(DEFAULT_CORPUS_GZ))
    ap.add_argument("--plan", default=str(BANK_DIR / "plan_10000.json"))
    ap.add_argument("--books", default="", help="Ex. Mark,Gen ou vide = selon plan")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--target-total", type=int, default=0, help="Limite globale optionnelle")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument(
        "--seeded-pilot",
        action="store_true",
        help="N'appelle pas d'API : conserve les fichiers existants et affiche l'écart au plan",
    )
    ap.add_argument("--provider", choices=("openai", "anthropic"), default="openai")
    ap.add_argument("--model", default="")
    args = ap.parse_args()

    plan_path = Path(args.plan)
    if not plan_path.exists():
        print("Lancez d'abord plan_66_books.py", file=sys.stderr)
        return 1
    plan = load_plan(plan_path)

    if args.books:
        wanted = {b.strip() for b in args.books.split(",") if b.strip()}
    elif args.all:
        wanted = {b["book_id"] for b in plan["books"]}
    else:
        wanted = {"Mark"}

    con, tmp = open_corpus(args.corpus)
    try:
        for b in plan["books"]:
            bid = b["book_id"]
            if bid not in wanted:
                continue
            out = BANK_DIR / f"{bid}.json"
            existing: dict[str, Any] = {"book_id": bid, "version": 1, "questions": []}
            if out.exists():
                existing = load_book_json(out)
            questions: list[dict[str, Any]] = repair_loaded_questions(
                list(existing.get("questions") or [])
            )
            # Persiste immédiatement la réparation match_pairs des questions déjà là.
            if out.exists() and questions != list(existing.get("questions") or []):
                existing["questions"] = questions
                out.write_text(
                    json.dumps(existing, ensure_ascii=False, indent=2) + "\n",
                    encoding="utf-8",
                )
                print(f"{bid}: match_pairs existants normalisés (answer = 0..n-1)")
            have = len(questions)
            need = int(b["target_questions"])
            if args.target_total:
                need = min(need, max(20, args.target_total // max(1, len(wanted))))
            gap = max(0, need - have)
            print(f"{bid}: {have}/{need} (manque {gap})")
            if args.dry_run or args.seeded_pilot:
                for ch in b.get("chapters_plan") or []:
                    if ch["target_questions"]:
                        print(f"  ch.{ch['chapter']}: cible {ch['target_questions']}")
                continue

            model = args.model or (
                "gpt-4o-mini"
                if args.provider == "openai"
                else "claude-haiku-5-5"
            )
            ids = {q["id"] for q in questions}
            prompts_by_ch: dict[int, set[str]] = {}
            for q in questions:
                prompts_by_ch.setdefault(int(q["chapter"]), set()).add(
                    (q.get("prompt") or "").strip()
                )

            def ingest_batch(
                *,
                chapter: int,
                sl: list[tuple[int, str]],
                batch_n: int,
            ) -> int:
                """Appelle l'API pour un lot ; retourne le nombre accepté."""
                nonlocal gap, questions, ids
                if batch_n <= 0 or gap <= 0:
                    return 0
                fill_so_far = sum(
                    1 for q in questions if q.get("type") == "fill_fact"
                )
                type_counts = Counter(q.get("type") for q in questions)
                type_quota = allocate_types(
                    batch_n,
                    fill_so_far,
                    len(questions),
                    book_type_counts=type_counts,
                )
                existing_prompts = sorted(prompts_by_ch.get(chapter, set()))
                id_examples: list[str] = []
                reserved: set[str] = set(ids)
                for _ in range(batch_n):
                    qid = next_id(bid, chapter, reserved)
                    reserved.add(qid)
                    id_examples.append(qid)
                user = build_batch_prompt(
                    book_id=bid,
                    chapter=chapter,
                    verses=sl,
                    type_quota=type_quota,
                    existing_prompts=existing_prompts,
                    id_examples=id_examples,
                )
                try:
                    parsed = call_with_retry(
                        args.provider, user, model, attempts=2
                    )
                except (
                    urllib.error.URLError,
                    urllib.error.HTTPError,
                    RuntimeError,
                    ValueError,
                    KeyError,
                    json.JSONDecodeError,
                ) as e:
                    print(f"  ! échec API ch.{chapter}: {e}", file=sys.stderr)
                    return 0

                accepted = 0
                for i, raw_q in enumerate(parsed):
                    if accepted >= batch_n or gap <= 0:
                        break
                    forced = type_quota[i] if i < len(type_quota) else None
                    qid = (
                        id_examples[accepted]
                        if accepted < len(id_examples)
                        else next_id(bid, chapter, ids)
                    )
                    q = normalize_question(
                        raw_q,
                        book_id=bid,
                        chapter=chapter,
                        qid=qid,
                        forced_type=forced,
                    )
                    if q.get("type") not in TYPES and forced:
                        q["type"] = forced
                        q = normalize_question(
                            q,
                            book_id=bid,
                            chapter=chapter,
                            qid=qid,
                            forced_type=forced,
                        )
                    errs = validate_question_local(
                        q,
                        book_id=bid,
                        chapter=chapter,
                        con=con,
                        existing_prompts=prompts_by_ch.get(chapter, set()),
                        existing_ids=ids,
                    )
                    if errs:
                        print(
                            f"  ! rejet {qid}: {'; '.join(errs[:3])}",
                            file=sys.stderr,
                        )
                        continue
                    questions.append(q)
                    ids.add(q["id"])
                    prompts_by_ch.setdefault(chapter, set()).add(
                        (q.get("prompt") or "").strip()
                    )
                    gap -= 1
                    accepted += 1
                    print(f"  + {q['id']} ({q['type']})")

                if accepted:
                    existing["questions"] = questions
                    out.write_text(
                        json.dumps(existing, ensure_ascii=False, indent=2)
                        + "\n",
                        encoding="utf-8",
                    )
                return accepted

            for ch in b.get("chapters_plan") or []:
                if gap <= 0:
                    break
                chapter = int(ch["chapter"])
                already_ch = sum(
                    1 for q in questions if int(q.get("chapter") or 0) == chapter
                )
                ch_target = max(1, int(ch["target_questions"]))
                n_here = min(gap, max(0, ch_target - already_ch))
                if n_here <= 0:
                    continue
                verses = chapter_verses(con, bid, chapter)
                if not verses:
                    continue
                slices = verse_slices(verses)
                # Jusqu'à 2 passes sur le chapitre pour combler les rejets / échecs.
                for pass_idx in range(2):
                    if n_here <= 0 or gap <= 0:
                        break
                    made_pass = 0
                    for sl in slices:
                        remain = min(n_here - made_pass, gap)
                        if remain <= 0:
                            break
                        batch_n = min(max(remain, min(10, remain)), 12, remain)
                        got = ingest_batch(
                            chapter=chapter, sl=sl, batch_n=batch_n
                        )
                        made_pass += got
                    n_here -= made_pass
                    if n_here <= 0:
                        break
                    if pass_idx == 0:
                        print(
                            f"  … passe 2 ch.{chapter} (reste {n_here})",
                            file=sys.stderr,
                        )

            existing["questions"] = questions
            out.write_text(
                json.dumps(existing, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
            print(f"Écrit {out} ({len(questions)} q)")
    finally:
        close_corpus(con, tmp)
    return 0


if __name__ == "__main__":
    sys.exit(main())
