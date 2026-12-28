#!/usr/bin/env python3
"""Injecte data/question_bank/*.json dans prepared_questions d'un corpus SQLite."""

from __future__ import annotations

import argparse
import gzip
import json
import os
import shutil
import sqlite3
import sys
import tempfile
from pathlib import Path

from common import (
    BANK_DIR,
    DEFAULT_CORPUS_GZ,
    PREPARED_TABLE_SQL,
    iter_bank_files,
    load_book_json,
)


def payload_for(q: dict) -> dict:
    out = {"answer": q["answer"]}
    if "choices" in q:
        out["choices"] = q["choices"]
    if "pairs" in q:
        out["pairs"] = q["pairs"]
    if "items" in q:
        out["items"] = q["items"]
    return out


def inject(db_path: Path) -> int:
    con = sqlite3.connect(str(db_path))
    try:
        con.executescript(PREPARED_TABLE_SQL)
        # Vérifie books.
        book_ids = {r[0] for r in con.execute("SELECT id FROM books")}
        con.execute("DELETE FROM prepared_questions")
        n = 0
        for path in iter_bank_files():
            if path.name in ("schema.json", "plan_10000.json"):
                continue
            data = load_book_json(path)
            bid = data["book_id"]
            if bid not in book_ids:
                print(f"Ignore {path.name}: book_id {bid} absent du corpus", file=sys.stderr)
                continue
            for q in data.get("questions") or []:
                con.execute(
                    "INSERT INTO prepared_questions VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)",
                    [
                        q["id"],
                        q["book_id"],
                        q["chapter"],
                        q["verse_start"],
                        q["verse_end"],
                        q["reference"],
                        q["difficulty"],
                        q["type"],
                        q["prompt"],
                        q.get("passage_hint"),
                        json.dumps(payload_for(q), ensure_ascii=False),
                        q["explanation"],
                        json.dumps(q.get("tags") or [], ensure_ascii=False),
                    ],
                )
                n += 1
        con.commit()
        return n
    finally:
        con.close()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--source", default=str(DEFAULT_CORPUS_GZ))
    ap.add_argument("--output", default=str(ROOT_BUILD()))
    ap.add_argument("--bank-dir", default=str(BANK_DIR))
    args = ap.parse_args()

    src = Path(args.source)
    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)

    fd, tmp_name = tempfile.mkstemp(suffix=".sqlite")
    os.close(fd)
    tmp = Path(tmp_name)
    try:
        if src.name.endswith(".gz"):
            tmp.write_bytes(gzip.decompress(src.read_bytes()))
        else:
            shutil.copy2(src, tmp)
        n = inject(tmp)
        if str(out).endswith(".gz"):
            out.write_bytes(gzip.compress(tmp.read_bytes(), compresslevel=9))
        else:
            shutil.copy2(tmp, out)
        print(f"{n} questions injectées → {out}")
        return 0
    finally:
        if tmp.exists():
            tmp.unlink()


def ROOT_BUILD() -> str:
    return str(Path(__file__).resolve().parents[2] / "build" / "corpus_with_bank.sqlite.gz")


if __name__ == "__main__":
    sys.exit(main())
