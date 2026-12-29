#!/usr/bin/env python3
"""Contrôle qualité des fichiers data/question_bank/*.json."""

from __future__ import annotations

import argparse
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

from common import (
    BANK_DIR,
    DEFAULT_CORPUS_GZ,
    ID_RE,
    TYPES,
    close_corpus,
    iter_bank_files,
    load_book_json,
    open_corpus,
    verse_exists,
)


def validate_file(path: Path, con) -> list[str]:
    errs: list[str] = []
    if path.name in ("schema.json", "plan_10000.json"):
        return errs
    try:
        data = load_book_json(path)
    except json.JSONDecodeError as e:
        return [f"{path.name}: JSON invalide ({e})"]

    book_id = data.get("book_id")
    if book_id != path.stem:
        errs.append(f"{path.name}: book_id={book_id!r} ≠ nom de fichier {path.stem}")
    questions = data.get("questions")
    if not isinstance(questions, list) or not questions:
        errs.append(f"{path.name}: questions manquantes ou vides")
        return errs

    ids: set[str] = set()
    prompts: set[str] = set()
    type_counts: Counter[str] = Counter()

    for i, q in enumerate(questions):
        pref = f"{path.name}[{i}]"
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
                errs.append(f"{pref}: champ obligatoire manquant: {field}")
        if "id" in q:
            if not ID_RE.match(str(q["id"])):
                errs.append(f"{pref}: id invalide {q['id']!r}")
            if q["id"] in ids:
                errs.append(f"{pref}: id en double {q['id']}")
            ids.add(q["id"])
        if q.get("book_id") != book_id:
            errs.append(f"{pref}: book_id incohérent")
        if q.get("difficulty") not in range(1, 11):
            errs.append(f"{pref}: difficulty invalide")
        t = q.get("type")
        if t not in TYPES:
            errs.append(f"{pref}: type inconnu {t!r}")
        else:
            type_counts[t] += 1
        prompt = (q.get("prompt") or "").strip()
        if prompt in prompts:
            errs.append(f"{pref}: énoncé en double")
        prompts.add(prompt)
        if len((q.get("explanation") or "")) < 12:
            errs.append(f"{pref}: explanation trop courte")

        ch = int(q.get("chapter") or 0)
        vs = int(q.get("verse_start") or 0)
        ve = int(q.get("verse_end") or 0)
        if ve < vs:
            errs.append(f"{pref}: verse_end < verse_start")
        if book_id and ch and vs:
            if not verse_exists(con, book_id, ch, vs):
                errs.append(f"{pref}: verset {book_id}.{ch}.{vs} absent du corpus")
            if ve != vs and not verse_exists(con, book_id, ch, ve):
                errs.append(f"{pref}: verset {book_id}.{ch}.{ve} absent du corpus")

        # Formats.
        if t in ("mcq", "fill_fact"):
            choices = q.get("choices") or []
            if len(choices) != 4:
                errs.append(f"{pref}: {t} exige 4 choices")
            elif len(set(choices)) != 4:
                errs.append(f"{pref}: choices dupliqués")
            ans = q.get("answer")
            if not isinstance(ans, int) or not 0 <= ans < 4:
                errs.append(f"{pref}: answer index invalide")
            else:
                correct = choices[ans]
                if correct and correct.lower() in prompt.lower():
                    # autoriser si très court (ex. un mot) — on signale seulement
                    # si la réponse complète est recopiée telle quelle.
                    if correct in prompt:
                        errs.append(f"{pref}: la réponse apparaît mot pour mot dans l'énoncé")
                # longueurs équilibrées (ratio max/min ≤ 4)
                lens = [len(c) for c in choices]
                if min(lens) > 0 and max(lens) / min(lens) > 4:
                    errs.append(f"{pref}: choices de longueurs trop déséquilibrées")
        elif t == "true_false":
            if not isinstance(q.get("answer"), bool):
                errs.append(f"{pref}: true_false.answer doit être bool")
        elif t == "match_pairs":
            pairs = q.get("pairs") or []
            if not 3 <= len(pairs) <= 4:
                errs.append(f"{pref}: match_pairs exige 3–4 pairs")
            ans = q.get("answer")
            if not isinstance(ans, list) or len(ans) != len(pairs):
                errs.append(f"{pref}: match_pairs.answer doit lister un index par paire")
        elif t == "order_events":
            items = q.get("items") or []
            if not 3 <= len(items) <= 4:
                errs.append(f"{pref}: order_events exige 3–4 items")
            if len(set(items)) != len(items):
                errs.append(f"{pref}: items dupliqués")
            ans = q.get("answer")
            if not isinstance(ans, list) or sorted(ans) != list(range(len(items))):
                errs.append(f"{pref}: order_events.answer doit être une permutation")

    total = sum(type_counts.values())
    if total and type_counts["fill_fact"] / total > 0.15 + 1e-9:
        errs.append(
            f"{path.name}: fill_fact {type_counts['fill_fact']}/{total} "
            f"({100 * type_counts['fill_fact'] / total:.1f} %) > 15 %"
        )
    return errs


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--corpus", default=str(DEFAULT_CORPUS_GZ))
    ap.add_argument("--dir", default=str(BANK_DIR))
    args = ap.parse_args()

    con, tmp = open_corpus(args.corpus)
    all_errs: list[str] = []
    files = [
        p
        for p in sorted(Path(args.dir).glob("*.json"))
        if p.name not in ("schema.json", "plan_10000.json")
    ]
    try:
        if not files:
            print("Aucun fichier banque à valider.")
            return 1
        for path in files:
            errs = validate_file(path, con)
            data = load_book_json(path)
            n = len(data.get("questions") or [])
            if errs:
                print(f"✗ {path.name} ({n} q) — {len(errs)} erreur(s)")
                for e in errs:
                    print(f"  - {e}")
                all_errs.extend(errs)
            else:
                types = Counter(q["type"] for q in data["questions"])
                print(f"✓ {path.name} ({n} q) {dict(types)}")
    finally:
        close_corpus(con, tmp)

    if all_errs:
        print(f"\nÉCHEC : {len(all_errs)} problème(s).")
        return 1
    print("\nOK — banque valide.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
