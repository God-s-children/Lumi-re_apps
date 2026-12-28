"""Utilitaires partagés pour la banque de questions Lumière."""

from __future__ import annotations

import gzip
import json
import os
import re
import sqlite3
import tempfile
from pathlib import Path
from typing import Any, Iterator

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_CORPUS_GZ = ROOT / "apps/mobile/assets/corpus/corpus.sqlite.gz"
BANK_DIR = ROOT / "data/question_bank"
SCHEMA_PATH = BANK_DIR / "schema.json"

TYPES = ("mcq", "true_false", "match_pairs", "order_events", "fill_fact")
# Poids relatifs des formats (fill_fact plafonné à 15 %).
TYPE_WEIGHTS = {
    "mcq": 0.40,
    "true_false": 0.18,
    "match_pairs": 0.15,
    "order_events": 0.15,
    "fill_fact": 0.12,
}

# IDs question : book_id OSIS (1Sam, 3John, Song…) + chapitre 2–3 chiffres
# (Ps-119-001) + rang 3 chiffres.
ID_RE = re.compile(r"^[A-Za-z0-9]+-\d{2,3}-\d{3}$")
ID_PATTERN = r"^[A-Za-z0-9]+-[0-9]{2,3}-[0-9]{3}$"


def open_corpus(path: Path | None = None) -> tuple[sqlite3.Connection, Path | None]:
    """Ouvre corpus.sqlite ou .gz ; retourne (conn, temp_path_ou_None)."""
    src = Path(path) if path else DEFAULT_CORPUS_GZ
    if not src.exists():
        raise FileNotFoundError(src)
    tmp: Path | None = None
    if src.suffix == ".gz" or src.name.endswith(".sqlite.gz"):
        fd, name = tempfile.mkstemp(suffix=".sqlite")
        os.close(fd)
        tmp = Path(name)
        tmp.write_bytes(gzip.decompress(src.read_bytes()))
        db_path = tmp
    else:
        db_path = src
    con = sqlite3.connect(str(db_path))
    con.row_factory = sqlite3.Row
    return con, tmp


def close_corpus(con: sqlite3.Connection, tmp: Path | None) -> None:
    con.close()
    if tmp is not None and tmp.exists():
        tmp.unlink()


def load_book_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text(encoding="utf-8"))


def iter_bank_files() -> Iterator[Path]:
    yield from sorted(BANK_DIR.glob("*.json"))


def verse_exists(con: sqlite3.Connection, book_id: str, chapter: int, verse: int) -> bool:
    row = con.execute(
        "SELECT 1 FROM verses WHERE book_id=? AND chapter=? AND number=?",
        (book_id, chapter, verse),
    ).fetchone()
    return row is not None


def verse_text(con: sqlite3.Connection, book_id: str, chapter: int, verse: int) -> str | None:
    row = con.execute(
        "SELECT text FROM verses WHERE book_id=? AND chapter=? AND number=?",
        (book_id, chapter, verse),
    ).fetchone()
    return None if row is None else row["text"]


PREPARED_TABLE_SQL = """
CREATE TABLE IF NOT EXISTS prepared_questions (
  id TEXT PRIMARY KEY,
  book_id TEXT NOT NULL REFERENCES books(id),
  chapter INTEGER NOT NULL,
  verse_start INTEGER NOT NULL,
  verse_end INTEGER NOT NULL,
  reference TEXT NOT NULL,
  difficulty INTEGER NOT NULL,
  type TEXT NOT NULL,
  prompt TEXT NOT NULL,
  passage_hint TEXT,
  payload_json TEXT NOT NULL,
  explanation TEXT NOT NULL,
  tags_json TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_prepared_book_diff
  ON prepared_questions(book_id, difficulty);
"""
