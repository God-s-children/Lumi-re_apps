/// Schéma de `corpus.sqlite` (LUM-016), recopié de la section 3.4 d de
/// `docs/Lumiere-Tickets.md`. Une modification du schéma se fait dans les
/// deux fichiers, et impose une nouvelle version du corpus (`data/VERSION`).
library;

/// Instructions `CREATE` du corpus, dans l'ordre.
const String schemaCorpus = r'''
-- Structure biblique
CREATE TABLE testaments (id TEXT PRIMARY KEY, nom TEXT NOT NULL);              -- 'AT', 'NT'
CREATE TABLE categories (id TEXT PRIMARY KEY, nom TEXT NOT NULL,
                         testament_id TEXT NOT NULL REFERENCES testaments(id),
                         rang INTEGER NOT NULL UNIQUE);
CREATE TABLE books (
  id TEXT PRIMARY KEY,                 -- code OSIS, ex. 'Mark'
  usfm TEXT NOT NULL UNIQUE,           -- ex. 'MRK'
  rang INTEGER NOT NULL UNIQUE,        -- 1..66
  nom_court TEXT NOT NULL,             -- 'Marc'
  nom_long TEXT NOT NULL,              -- 'Évangile selon Marc'
  forme_nominale TEXT NOT NULL,        -- 'l''Évangile selon Marc'
  forme_genitive TEXT NOT NULL,        -- 'de l''Évangile selon Marc'
  testament_id TEXT NOT NULL REFERENCES testaments(id),
  category_id TEXT NOT NULL REFERENCES categories(id),
  nb_chapitres INTEGER NOT NULL,
  nb_versets INTEGER NOT NULL,
  nb_eligibles INTEGER NOT NULL,
  nb_niveaux INTEGER NOT NULL,         -- 1..10 (ANN-ALLOC-1)
  palier_b INTEGER NOT NULL DEFAULT 0  -- 1 si annoté manuellement (Marc et Genèse au lancement)
);
CREATE TABLE chapters (id TEXT PRIMARY KEY, book_id TEXT NOT NULL REFERENCES books(id),
                       numero INTEGER NOT NULL, nb_versets INTEGER NOT NULL,
                       UNIQUE(book_id, numero));
CREATE TABLE verses (
  id TEXT PRIMARY KEY,                 -- 'Mark.4.39'
  ord INTEGER NOT NULL UNIQUE,         -- 41004039
  book_id TEXT NOT NULL REFERENCES books(id),
  chapter INTEGER NOT NULL,
  number INTEGER NOT NULL,
  text TEXT NOT NULL,                  -- texte affiché (NFC)
  text_norm TEXT NOT NULL,             -- texte normalisé (VAL-01)
  UNIQUE(book_id, chapter, number)
);

-- Palier A (tous les versets)
CREATE TABLE verse_annotations (
  verse_id TEXT PRIMARY KEY REFERENCES verses(id),
  eligible INTEGER NOT NULL,           -- 0/1
  exclusion_reason TEXT,               -- 'trop_court', 'genealogie', 'derogation', …
  maskable_json TEXT NOT NULL,         -- [d, f, c, s, …] : début, fin (inclus), catégorie, score × 100 ; voir construction.dart
  notoriety REAL NOT NULL,             -- 0..1
  difficulty REAL NOT NULL,            -- 0..1
  level INTEGER,                       -- niveau alloué, NULL si non éligible
  sensitive INTEGER NOT NULL DEFAULT 0, -- 1 = sensible hors contexte (palier B)
  hors_episode INTEGER NOT NULL DEFAULT 0 -- 1 = jamais dans « De quel épisode ? » (palier B)
);
CREATE TABLE level_allocation (book_id TEXT NOT NULL REFERENCES books(id), level INTEGER NOT NULL,
                               grid_row INTEGER NOT NULL, nb_versets INTEGER NOT NULL,
                               PRIMARY KEY(book_id, level));
CREATE TABLE proper_names (forme_norm TEXT NOT NULL, canonique TEXT NOT NULL, type TEXT NOT NULL,
                          PRIMARY KEY (forme_norm, canonique));

-- Palier B (Marc et Genèse au lancement, autres livres au jalon J6)
CREATE TABLE entities (id TEXT PRIMARY KEY, type TEXT NOT NULL,   -- 'PERS:jean-baptiste'
                       nom_affiche TEXT NOT NULL, description TEXT);
CREATE TABLE mentions (verse_id TEXT NOT NULL REFERENCES verses(id), debut INTEGER NOT NULL,
                       fin INTEGER NOT NULL, forme TEXT NOT NULL,
                       entity_id TEXT NOT NULL REFERENCES entities(id),
                       PRIMARY KEY(verse_id, debut));
CREATE TABLE speakers (verse_id TEXT NOT NULL REFERENCES verses(id), debut INTEGER NOT NULL,
                       fin INTEGER NOT NULL, entity_id TEXT NOT NULL REFERENCES entities(id),
                       PRIMARY KEY(verse_id, debut));
CREATE TABLE events (id TEXT PRIMARY KEY, book_id TEXT NOT NULL REFERENCES books(id),
                     sequence TEXT NOT NULL, rang INTEGER NOT NULL, libelle TEXT NOT NULL,
                     key_verse_id TEXT NOT NULL REFERENCES verses(id),
                     UNIQUE(book_id, sequence, rang));
CREATE TABLE event_verses (event_id TEXT NOT NULL REFERENCES events(id),
                           verse_id TEXT NOT NULL REFERENCES verses(id),
                           PRIMARY KEY(event_id, verse_id));
CREATE TABLE pericopes (id TEXT PRIMARY KEY, book_id TEXT NOT NULL REFERENCES books(id),
                        titre TEXT NOT NULL, first_ord INTEGER NOT NULL, last_ord INTEGER NOT NULL);

-- Encouragements (banque relue, LUM-081)
CREATE TABLE encouragements (id TEXT PRIMARY KEY, evenement TEXT NOT NULL,
                             conditions_json TEXT NOT NULL, texte TEXT NOT NULL);

-- Banque de questions préparées (formats Biblolingo / 66 livres)
CREATE TABLE prepared_questions (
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
CREATE INDEX idx_prepared_book_diff ON prepared_questions(book_id, difficulty);

-- Métadonnées
CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
  -- corpus_version, allocation_version, source_sha256, generated_from, attribution_openbible

-- Index utiles au générateur
CREATE INDEX idx_verses_book_chapter ON verses(book_id, chapter);
CREATE INDEX idx_annot_level ON verse_annotations(level, eligible);
CREATE INDEX idx_mentions_entity ON mentions(entity_id);
CREATE INDEX idx_events_book_seq ON events(book_id, sequence, rang);
''';
