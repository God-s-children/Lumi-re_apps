#!/usr/bin/env python3
"""Réécrit la banque des livres autres que Marc, au standard du pilote.

Pas d'API : les questions sont tirées du texte, avec un énoncé qui ne
donne pas la réponse. Le verset n'est pas montré pendant un QCM, un
vrai/faux, des paires ou un ordre. La difficulté reprend le niveau du
verset. Marc reste inchangé.

Usage :
  python3 tools/question_bank/build_exigeante.py --books Matt,Luke,John,Acts
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import unicodedata
from collections import defaultdict
from pathlib import Path

from common import BANK_DIR, close_corpus, open_corpus

ROOT = Path(__file__).resolve().parents[2]
NUMBERS_PATH = ROOT / "data/lexiques/nombres.txt"

DIVINE = {"dieu", "eternel", "seigneur", "christ", "jesus"}
STOP = {
    "alors", "ainsi", "apres", "avant", "avec", "avoir", "cette", "comme",
    "dans", "dont", "elle", "elles", "encore", "entre", "etre", "fait",
    "faire", "leur", "leurs", "lorsque", "mais", "meme", "moins", "nous",
    "parce", "plus", "pour", "quand", "sans", "sera", "seront", "sont",
    "sous", "tout", "tous", "toute", "toutes", "vers", "vous", "votre",
    "vos", "celui", "celle", "ceux", "cela", "ceci", "aussi", "donc",
    "car", "que", "qui", "quoi", "dont", "une", "des", "les", "aux",
    "par", "sur", "pas", "est", "ont", "ete", "ils", "lui", "eux",
}

WORD = re.compile(r"[A-Za-zÀ-ÿ0-9']+")


def normaliser(text: str) -> str:
    decomposed = unicodedata.normalize("NFD", text.lower())
    stripped = "".join(c for c in decomposed if unicodedata.category(c) != "Mn")
    return re.sub(r"[^a-z0-9]+", " ", stripped).strip()


def words(text: str) -> list[str]:
    return WORD.findall(text)


def content_words(text: str) -> set[str]:
    return {normaliser(w) for w in words(text) if len(normaliser(w)) > 3} - STOP


def clauses(text: str) -> list[str]:
    parts = re.split(r"[,;:.!?]", text)
    out = []
    for part in parts:
        clean = part.strip(" «»\"'()[]")
        if 18 <= len(clean) <= 72 and len(words(clean)) >= 3:
            out.append(clean)
    return out


def kind(value: str) -> str:
    trimmed = value.strip()
    if re.search(r"\d", trimmed) or re.search(
        r"\b(deux|trois|quatre|cinq|six|sept|huit|neuf|dix|onze|douze|treize|quatorze|quinze|seize|vingt|trente|quarante|cinquante|soixante|cent|mille)\b",
        trimmed,
        re.I,
    ):
        return "number"
    if len(trimmed.split()) >= 4 or len(trimmed) > 42:
        return "phrase"
    if trimmed and trimmed[0].isupper():
        return "name"
    return "other"


def proche(a: str, b: str) -> bool:
    if a == b:
        return True
    if len(a) < 24 or len(b) < 24:
        return False
    sa = {w for w in a.split() if len(w) > 3}
    sb = {w for w in b.split() if len(w) > 3}
    if not sa or not sb:
        return False
    inter = len(sa & sb)
    union = len(sa | sb)
    return union > 0 and inter / union >= 0.82


def contient(haystack: str, answer: str) -> bool:
    a = answer.strip()
    if len(a) < 3:
        return False
    if a in haystack:
        return True
    an = normaliser(a)
    return len(an) >= 3 and an in normaliser(haystack)


class BookBank:
    def __init__(self, con, book_id: str, numbers: set[str], proper: set[str]):
        self.con = con
        self.book_id = book_id
        self.numbers = numbers
        self.proper = proper
        row = con.execute(
            "SELECT nom_court FROM books WHERE id = ?", (book_id,)
        ).fetchone()
        self.nom = row["nom_court"] if row else book_id
        self.verses = list(
            con.execute(
                """
                SELECT v.id, v.chapter, v.number AS verse, v.text, a.eligible, a.sensitive, a.level
                FROM verses v
                JOIN verse_annotations a ON a.verse_id = v.id
                WHERE v.book_id = ?
                ORDER BY v.chapter, v.number
                """,
                (book_id,),
            )
        )
        self.by_id = {v["id"]: v for v in self.verses}
        self.eligible = [
            v
            for v in self.verses
            if v["eligible"] == 1
            and v["sensitive"] == 0
            and v["level"] is not None
        ]
        self.book_names = self._names_in_book()
        self.book_numbers = self._numbers_in_book()
        self.clauses = []
        for v in self.eligible:
            for c in clauses(v["text"]):
                self.clauses.append((v["id"], c))

    def _names_in_book(self) -> list[str]:
        found: list[str] = []
        seen: set[str] = set()
        for v in self.verses:
            for w in words(v["text"]):
                n = normaliser(w)
                if (
            w[:1].isupper()
            and n in self.proper
            and n not in DIVINE
            and n not in seen
            and len(w) > 2
        ):
                    seen.add(n)
                    found.append(w)
        return found

    def _numbers_in_book(self) -> list[str]:
        found: list[str] = []
        seen: set[str] = set()
        for v in self.verses:
            for w in words(v["text"]):
                n = normaliser(w)
                if (n in self.numbers or w.isdigit()) and n not in seen:
                    seen.add(n)
                    found.append(w)
        return found

    def previous_text(self, verse) -> str | None:
        idx = next(i for i, v in enumerate(self.verses) if v["id"] == verse["id"])
        if idx == 0:
            return None
        return self.verses[idx - 1]["text"]

    def explanation(self, verse) -> str:
        text = f"{self.nom} {verse['chapter']}.{verse['verse']} : {verse['text']}"
        prev = self.previous_text(verse)
        if prev:
            snippet = prev if len(prev) <= 140 else prev[:137] + "…"
            text += f" Juste avant, le texte dit : {snippet}"
        return text

    def hook(self, verse_text: str, answer: str) -> str | None:
        answer_words = content_words(answer)
        toks = words(verse_text)
        for size in (5, 4, 6, 3):
            for i in range(0, max(0, len(toks) - size + 1)):
                chunk = toks[i : i + size]
                joined = " ".join(chunk)
                if content_words(joined) & answer_words:
                    continue
                if contient(joined, answer):
                    continue
                if len(joined) < 12:
                    continue
                return joined
        return None

    def distractors(self, answer: str, prompt: str, verse_id: str) -> list[str] | None:
        want = kind(answer)
        picked: list[str] = []
        seen = {normaliser(answer)}
        # Partir du verset support, pour ne pas reprendre toujours le début du livre.
        start = next((i for i, (vid, _) in enumerate(self.clauses) if vid == verse_id), 0)
        ordered = self.clauses[start + 1 :] + self.clauses[:start]
        for vid, clause in ordered:
            if vid == verse_id:
                continue
            if kind(clause) != want and not (want == "phrase" and kind(clause) == "phrase"):
                continue
            key = normaliser(clause)
            if key in seen or contient(prompt, clause) or contient(clause, answer):
                continue
            # Un distracteur trop court à côté d'une phrase se repère trop vite.
            if want == "phrase" and abs(len(clause) - len(answer)) > 36:
                continue
            seen.add(key)
            picked.append(clause)
            if len(picked) == 3:
                return picked
        # Repli : même type, longueur proche, tiré des autres versets.
        for v in self.eligible:
            if v["id"] == verse_id:
                continue
            text = v["text"].strip()
            if len(text) > 72:
                text = " ".join(words(text)[:10])
            if len(text) < 12:
                continue
            if kind(text) != want and want == "phrase" and len(text.split()) < 4:
                continue
            key = normaliser(text)
            if key in seen or contient(prompt, text):
                continue
            seen.add(key)
            picked.append(text)
            if len(picked) == 3:
                return picked
        return None


def load_numbers() -> set[str]:
    out = set()
    for line in NUMBERS_PATH.read_text().splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            out.add(normaliser(line))
    return out


def question(
    book: BookBank,
    verse,
    seq: int,
    typ: str,
    prompt: str,
    answer,
    explanation: str,
    **payload,
) -> dict:
    q = {
        "id": f"{book.book_id}-{verse['chapter']:02d}-{seq:03d}",
        "book_id": book.book_id,
        "chapter": verse["chapter"],
        "verse_start": verse["verse"],
        "verse_end": verse["verse"],
        "reference": f"{book.nom} {verse['chapter']}.{verse['verse']}",
        "difficulty": int(verse["level"]),
        "type": typ,
        "prompt": prompt,
        "passage_hint": None,
        "answer": answer,
        "explanation": explanation,
        "tags": [typ],
    }
    q.update(payload)
    return q


def clean_clause(text: str) -> str:
    clean = re.sub(r"^(et|mais|car|or|puis|alors|donc)\s+", "", text.strip(), flags=re.I)
    if not clean:
        return text.strip()
    return clean[0].upper() + clean[1:]


def _choices(answer: str, distractors: list[str], verse) -> list[str] | None:
    picked = [answer]
    seen = {normaliser(answer)}
    for item in distractors:
        key = normaliser(item)
        if key in seen:
            continue
        seen.add(key)
        picked.append(item)
        if len(picked) == 4:
            break
    if len(picked) < 4:
        return None
    lens = [len(c) for c in picked]
    if min(lens) <= 0 or max(lens) / min(lens) > 4:
        return None
    shift = (verse["chapter"] + verse["verse"]) % 4
    return picked[shift:] + picked[:shift]


def make_mcq(book: BookBank, verse, seq: int) -> dict | None:
    text = verse["text"]
    names = [
        w
        for w in words(text)
        if w[:1].isupper()
        and normaliser(w) in book.proper
        and normaliser(w) not in DIVINE
        and len(w) > 2
        and text.count(w) == 1
    ]
    if names and len(book.book_names) >= 4:
        answer = names[0]
        hook = book.hook(text, answer)
        if hook:
            prompt = (
                f"Qui intervient dans le passage où il est question de « {hook} » ?"
            )
            if not contient(prompt, answer):
                others = [
                    n for n in book.book_names if normaliser(n) != normaliser(answer)
                ]
                if len(others) >= 3:
                    start = verse["verse"] % max(1, len(others) - 2)
                    distractors = others[start : start + 3]
                    if len(distractors) < 3:
                        distractors = others[:3]
                    choices = _choices(answer, distractors, verse)
                    if choices is None:
                        return None
                    return question(
                        book,
                        verse,
                        seq,
                        "mcq",
                        prompt,
                        choices.index(answer),
                        book.explanation(verse),
                        choices=choices,
                    )

    nums = [
        w
        for w in words(text)
        if (normaliser(w) in book.numbers or w.isdigit()) and text.count(w) == 1
    ]
    if nums and len(book.book_numbers) >= 4:
        answer = nums[0]
        hook = book.hook(text, answer)
        if hook:
            prompt = f"Quel nombre le texte donne-t-il à propos de « {hook} » ?"
            if not contient(prompt, answer):
                others = [n for n in book.book_numbers if n != answer]
                distractors = others[:3]
                choices = _choices(answer, distractors, verse)
                if choices is None:
                    return None
                return question(
                    book,
                    verse,
                    seq,
                    "mcq",
                    prompt,
                    choices.index(answer),
                    book.explanation(verse),
                    choices=choices,
                )

    options = [clean_clause(c) for c in clauses(text)]
    options = [c for c in options if len(c) >= 16]
    if not options:
        return None
    answer = options[-1]
    hook = book.hook(text, answer)
    if hook is None:
        return None
    prompt = f"Dans ce passage, qu’arrive-t-il à propos de « {hook} » ?"
    if contient(prompt, answer):
        return None
    if re.search(r"\b(tu|toi|ton|ta|tes|te)\b", prompt, re.I):
        return None
    raw = book.distractors(answer, prompt, verse["id"])
    if not raw:
        return None
    # Un distracteur présent dans le verset support pourrait aussi être juste.
    if any(clean_clause(c) in text or c in text for c in raw):
        return None
    distractors = [clean_clause(c) for c in raw]
    if len({normaliser(answer), *(normaliser(d) for d in distractors)}) < 4:
        return None
    choices = _choices(answer, distractors, verse)
    if choices is None:
        return None
    return question(
        book,
        verse,
        seq,
        "mcq",
        prompt,
        choices.index(answer),
        book.explanation(verse),
        choices=choices,
    )


def make_true_false(book: BookBank, verse, seq: int, false: bool) -> dict | None:
    options = clauses(verse["text"])
    if not options:
        return None
    consequence = clean_clause(options[-1])
    hook = book.hook(verse["text"], consequence)
    if hook is None:
        return None
    claim = consequence
    if false:
        swapped = None
        for name in book.book_names:
            if name in claim:
                others = [n for n in book.book_names if normaliser(n) != normaliser(name)]
                if others:
                    swapped = claim.replace(name, others[(verse["verse"]) % len(others)], 1)
                    break
        if swapped is None:
            for num in book.book_numbers:
                if re.search(rf"\b{re.escape(num)}\b", claim):
                    others = [n for n in book.book_numbers if n != num]
                    if others:
                        swapped = re.sub(
                            rf"\b{re.escape(num)}\b",
                            others[verse["verse"] % len(others)],
                            claim,
                            count=1,
                        )
                        break
        if swapped is None or swapped == claim:
            # Pas de nom ni de nombre : la suite vient d'un autre verset.
            for other in book.eligible:
                if other["id"] == verse["id"]:
                    continue
                opts = [clean_clause(c) for c in clauses(other["text"])]
                if opts and normaliser(opts[-1]) != normaliser(claim):
                    swapped = opts[-1]
                    break
        if swapped is None or swapped == claim:
            return None
        claim = swapped
    prompt = f"Vrai ou faux : lorsque « {hook} », {claim} ?"
    if re.search(r"\b(tu|toi|ton|ta|tes|te)\b", prompt, re.I):
        return None
    return question(
        book,
        verse,
        seq,
        "true_false",
        prompt,
        not false,
        book.explanation(verse),
    )


def make_fill(book: BookBank, verse, seq: int) -> dict | None:
    text = verse["text"]
    candidates: list[tuple[str, str]] = []
    for w in words(text):
        n = normaliser(w)
        if n in DIVINE:
            continue
        if w[:1].isupper() and n in book.proper and len(w) > 2 and text.count(w) == 1:
            candidates.append((w, "name"))
        elif (n in book.numbers or w.isdigit()) and text.count(w) == 1:
            candidates.append((w, "number"))
    if not candidates:
        return None
    answer, kind_ = candidates[0]
    blanked = text.replace(answer, "____", 1)
    if contient(blanked, answer):
        return None
    pool = book.book_names if kind_ == "name" else book.book_numbers
    distractors = [p for p in pool if normaliser(p) != normaliser(answer)]
    if len(distractors) < 3:
        return None
    start = verse["verse"] % max(1, len(distractors) - 2)
    rotated = distractors[start:] + distractors[:start]
    choices = _choices(answer, rotated, verse)
    if choices is None:
        return None
    return question(
        book,
        verse,
        seq,
        "fill_fact",
        blanked,
        choices.index(answer),
        book.explanation(verse),
        choices=choices,
    )


def make_match(book: BookBank, verses: list, seq: int) -> dict | None:
    if len(verses) < 3:
        return None
    chosen = verses[:3]
    pairs = []
    for v in chosen:
        opts = clauses(v["text"])
        if len(opts) < 1:
            return None
        left_words = words(v["text"])[:4]
        left = " ".join(left_words)
        right = clean_clause(opts[-1])
        if not left or contient(left, right) or contient(right, left):
            return None
        pairs.append({"left": left, "right": right})
    lefts = [p["left"] for p in pairs]
    rights = [p["right"] for p in pairs]
    if len(set(lefts)) < 3 or len(set(rights)) < 3:
        return None
    verse = chosen[0]
    prompt = "Quel fait correspond à chacun de ces débuts de passage ?"
    return question(
        book,
        verse,
        seq,
        "match_pairs",
        prompt,
        [0, 1, 2],
        book.explanation(verse),
        pairs=pairs,
    )


def make_order(book: BookBank, verses: list, seq: int) -> dict | None:
    if len(verses) < 3:
        return None
    chosen = verses[:3]
    items = []
    for v in chosen:
        opts = clauses(v["text"])
        label = clean_clause(opts[0]) if opts else " ".join(words(v["text"])[:8])
        if len(label) < 12:
            return None
        items.append(label)
    if len(set(items)) < 3:
        return None
    verse = chosen[0]
    return question(
        book,
        verse,
        seq,
        "order_events",
        "Dans quel ordre ces faits se suivent-ils dans le récit ?",
        [0, 1, 2],
        book.explanation(verse),
        items=items,
    )


def build_book(con, book_id: str, numbers: set[str], proper: set[str]) -> list[dict]:
    book = BookBank(con, book_id, numbers, proper)
    by_level: dict[int, list] = defaultdict(list)
    for v in book.eligible:
        by_level[int(v["level"])].append(v)

    questions: list[dict] = []
    prompts: list[str] = []
    seq = 1

    def accept(q: dict | None) -> bool:
        nonlocal seq
        if q is None:
            return False
        prompt = q["prompt"].strip()
        if any(proche(normaliser(prompt), normaliser(p)) for p in prompts):
            return False
        q["id"] = f"{book_id}-{q['chapter']:02d}-{seq:03d}"
        # Les ids doivent rester uniques même si le chapitre dépasse 99 (Psaumes).
        if q["chapter"] >= 100:
            q["id"] = f"{book_id}-{q['chapter']:03d}-{seq:03d}"
        questions.append(q)
        prompts.append(prompt)
        seq += 1
        return True

    for level in range(1, 11):
        verses = by_level.get(level, [])
        if not verses:
            continue
        target = 24 if len(verses) >= 8 else max(len(verses), 6)
        made = 0
        # Tour de rôle des formats : le QCM ne doit pas remplir tout le niveau.
        makers = ("mcq", "true", "fill", "match", "false", "order", "mcq")
        cursor = 0
        guard = 0
        while made < target and guard < len(verses) * len(makers) * 2:
            verse = verses[cursor % len(verses)]
            kind_name = makers[cursor % len(makers)]
            cursor += 1
            guard += 1
            i = verses.index(verse)
            q = None
            if kind_name == "mcq":
                q = make_mcq(book, verse, seq)
            elif kind_name == "true":
                q = make_true_false(book, verse, seq, False)
            elif kind_name == "false":
                q = make_true_false(book, verse, seq, True)
            elif kind_name == "fill":
                fills = sum(1 for x in questions if x["type"] == "fill_fact")
                if questions and (fills + 1) / (len(questions) + 1) > 0.15:
                    continue
                q = make_fill(book, verse, seq)
            elif kind_name == "match":
                window = [v for v in verses[i : i + 3]]
                q = make_match(book, window, seq)
            elif kind_name == "order":
                window = [v for v in verses[i : i + 3]]
                q = make_order(book, window, seq)
            if accept(q):
                made += 1
    return questions


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--books", required=True, help="Identifiants OSIS, séparés par des virgules")
    args = ap.parse_args()
    books = [b.strip() for b in args.books.split(",") if b.strip()]
    if "Mark" in books:
        print("Marc est déjà au standard du pilote : ne pas le régénérer.", file=sys.stderr)
        return 1

    con, tmp = open_corpus()
    numbers = load_numbers()
    proper = {row["forme_norm"] for row in con.execute("SELECT forme_norm FROM proper_names")}
    try:
        for book_id in books:
            questions = build_book(con, book_id, numbers, proper)
            if len(questions) < 8:
                print(f"{book_id}: seulement {len(questions)} questions", file=sys.stderr)
                return 1
            path = BANK_DIR / f"{book_id}.json"
            payload = {"book_id": book_id, "version": 2, "questions": questions}
            path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n")
            levels = defaultdict(int)
            for q in questions:
                levels[q["difficulty"]] += 1
            print(f"{book_id}: {len(questions)} questions {dict(sorted(levels.items()))}")
    finally:
        close_corpus(con, tmp)
    return 0


if __name__ == "__main__":
    sys.exit(main())
