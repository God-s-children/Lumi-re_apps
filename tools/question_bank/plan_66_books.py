#!/usr/bin/env python3
"""Calcule un plan de répartition jusqu'à 10 000 questions pour les 66 livres."""

from __future__ import annotations

import argparse
import json
import math
from collections import defaultdict

from common import (
    BANK_DIR,
    DEFAULT_CORPUS_GZ,
    TYPE_WEIGHTS,
    close_corpus,
    open_corpus,
)

# Chapitres typiquement « listes » (généalogies / recensements) : poids réduit.
LOW_NARRATIVE_HINTS = (
    "généalog",  # pas dans le texte SQLite ; on pondère par nb de versets courts
)


def chapter_weight(verse_count: int, avg_verse_len: float) -> float:
    """Plus de poids aux chapitres denses / narratifs ; moins aux listes sèches."""
    base = math.sqrt(max(verse_count, 1))
    # Versets très courts en moyenne → souvent listes / titres.
    if avg_verse_len < 45:
        base *= 0.45
    elif avg_verse_len < 70:
        base *= 0.75
    elif avg_verse_len > 120:
        base *= 1.15
    return max(base, 0.2)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--corpus", type=str, default=str(DEFAULT_CORPUS_GZ))
    ap.add_argument("--target-total", type=int, default=10_000)
    ap.add_argument(
        "--out",
        type=str,
        default=str(BANK_DIR / "plan_10000.json"),
    )
    args = ap.parse_args()

    con, tmp = open_corpus(args.corpus)
    try:
        books = list(
            con.execute(
                "SELECT id, rang, nom_court, testament_id, nb_chapitres, nb_versets "
                "FROM books ORDER BY rang"
            )
        )
        chapters = list(
            con.execute(
                "SELECT book_id, numero AS number, nb_versets AS verse_count "
                "FROM chapters ORDER BY book_id, numero"
            )
        )
        # Longueur moyenne des versets par chapitre.
        lengths = con.execute(
            "SELECT book_id, chapter, AVG(LENGTH(text)) AS avg_len "
            "FROM verses GROUP BY book_id, chapter"
        )
        avg_len = {(r["book_id"], r["chapter"]): float(r["avg_len"]) for r in lengths}
    finally:
        close_corpus(con, tmp)

    ch_by_book: dict[str, list] = defaultdict(list)
    for c in chapters:
        ch_by_book[c["book_id"]].append(c)

    # Poids livre = somme des poids chapitres.
    book_weights: dict[str, float] = {}
    chapter_plans: list[dict] = []
    for b in books:
        bid = b["id"]
        wsum = 0.0
        for c in ch_by_book.get(bid, []):
            al = avg_len.get((bid, c["number"]), 80.0)
            w = chapter_weight(int(c["verse_count"]), al)
            wsum += w
            chapter_plans.append(
                {
                    "book_id": bid,
                    "chapter": int(c["number"]),
                    "verse_count": int(c["verse_count"]),
                    "weight": round(w, 4),
                    "target_questions": 0,  # rempli après normalisation
                }
            )
        book_weights[bid] = wsum if wsum > 0 else 1.0

    total_w = sum(book_weights.values())
    target = args.target_total

    # Allocation par livre (au moins 20 pour un livre non vide).
    book_targets: dict[str, int] = {}
    remaining = target
    ranked = sorted(book_weights.items(), key=lambda x: -x[1])
    for i, (bid, w) in enumerate(ranked):
        if i == len(ranked) - 1:
            n = remaining
        else:
            n = max(20, int(round(target * (w / total_w))))
            n = min(n, remaining - 20 * (len(ranked) - i - 1))
            n = max(n, 20)
        book_targets[bid] = n
        remaining -= n

    # Ajustement exact.
    drift = target - sum(book_targets.values())
    if drift != 0:
        top = ranked[0][0]
        book_targets[top] = max(20, book_targets[top] + drift)

    # Répartition chapitre + formats.
    for cp in chapter_plans:
        bid = cp["book_id"]
        bw = book_weights[bid]
        share = (cp["weight"] / bw) if bw else 0
        cp["target_questions"] = max(
            0, int(round(book_targets[bid] * share))
        )

    # Recaler par livre les cibles chapitres.
    by_b: dict[str, list] = defaultdict(list)
    for cp in chapter_plans:
        by_b[cp["book_id"]].append(cp)
    for bid, cps in by_b.items():
        s = sum(c["target_questions"] for c in cps)
        need = book_targets[bid]
        if s == 0 and cps:
            cps[0]["target_questions"] = need
            continue
        while s < need:
            cps[s % len(cps)]["target_questions"] += 1
            s += 1
        while s > need:
            for c in sorted(cps, key=lambda x: -x["target_questions"]):
                if c["target_questions"] > 0:
                    c["target_questions"] -= 1
                    s -= 1
                    break

    format_mix = {
        t: round(TYPE_WEIGHTS[t] * target) for t in TYPE_WEIGHTS
    }
    # Ajuster fill_fact ≤ 15 %.
    max_fill = int(target * 0.15)
    if format_mix["fill_fact"] > max_fill:
        extra = format_mix["fill_fact"] - max_fill
        format_mix["fill_fact"] = max_fill
        format_mix["mcq"] += extra

    books_out = []
    for b in books:
        bid = b["id"]
        books_out.append(
            {
                "book_id": bid,
                "short_name": b["nom_court"],
                "testament": b["testament_id"],
                "rank": b["rang"],
                "chapters": b["nb_chapitres"],
                "verses": b["nb_versets"],
                "target_questions": book_targets[bid],
                "chapters_plan": [
                    {
                        "chapter": c["chapter"],
                        "target_questions": c["target_questions"],
                    }
                    for c in by_b[bid]
                    if c["target_questions"] > 0
                ],
            }
        )

    plan = {
        "target_total": target,
        "actual_total": sum(book_targets.values()),
        "format_mix_global": format_mix,
        "books": books_out,
        "summary": {
            "AT": sum(
                book_targets[b["id"]] for b in books if b["testament_id"] == "AT"
            ),
            "NT": sum(
                book_targets[b["id"]] for b in books if b["testament_id"] == "NT"
            ),
            "books": len(books),
            "chapters": len(chapters),
        },
    }

    from pathlib import Path

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(plan, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(f"Plan écrit : {out}")
    print(
        f"Total {plan['actual_total']} questions — "
        f"AT {plan['summary']['AT']} / NT {plan['summary']['NT']} — "
        f"{plan['summary']['books']} livres, {plan['summary']['chapters']} chapitres"
    )
    print("Top 8 livres :")
    for row in sorted(books_out, key=lambda x: -x["target_questions"])[:8]:
        print(f"  {row['book_id']:6} {row['target_questions']:4}  ({row['short_name']})")
    print("Mix formats (global) :", format_mix)


if __name__ == "__main__":
    main()
