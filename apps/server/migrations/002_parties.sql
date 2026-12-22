-- Salons de partie (LUM-151). Le prénom Google sert de nom affiché :
-- le courriel ne sort jamais vers les autres joueurs.
ALTER TABLE users ADD COLUMN given_name TEXT NOT NULL DEFAULT '';

CREATE TABLE salles (
  id UUID PRIMARY KEY,
  code TEXT NOT NULL,
  hote_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  livre TEXT NOT NULL,
  niveau INTEGER NOT NULL,
  places INTEGER NOT NULL,
  statut TEXT NOT NULL,
  graine INTEGER NOT NULL,
  creee_le TIMESTAMPTZ NOT NULL,
  expire_le TIMESTAMPTZ NOT NULL
);
CREATE UNIQUE INDEX salles_code_ouvert ON salles (code)
  WHERE statut IN ('attente', 'enCours');

CREATE TABLE salle_joueurs (
  salle_id UUID NOT NULL REFERENCES salles(id) ON DELETE CASCADE,
  compte_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  nom_affiche TEXT NOT NULL,
  rejoint_le TIMESTAMPTZ NOT NULL,
  absent BOOLEAN NOT NULL DEFAULT false,
  PRIMARY KEY (salle_id, compte_id)
);

CREATE TABLE salle_creations (
  compte_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  creee_le TIMESTAMPTZ NOT NULL
);
CREATE INDEX salle_creations_compte ON salle_creations (compte_id, creee_le);
