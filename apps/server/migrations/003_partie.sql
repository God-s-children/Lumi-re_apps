-- Déroulement d'une partie (LUM-152). Les questions restent côté serveur,
-- avec leur clé. Le client ne reçoit que la question publique.
ALTER TABLE salles ADD COLUMN question_index INTEGER;
ALTER TABLE salles ADD COLUMN question_ouverte_le TIMESTAMPTZ;
ALTER TABLE salles ADD COLUMN phase TEXT;

ALTER TABLE salle_joueurs ADD COLUMN vu_le TIMESTAMPTZ;
ALTER TABLE salle_joueurs ADD COLUMN score INTEGER NOT NULL DEFAULT 0;
ALTER TABLE salle_joueurs ADD COLUMN parti BOOLEAN NOT NULL DEFAULT false;

CREATE TABLE partie_questions (
  salle_id UUID NOT NULL REFERENCES salles(id) ON DELETE CASCADE,
  index INTEGER NOT NULL,
  question JSONB NOT NULL,
  PRIMARY KEY (salle_id, index)
);

CREATE TABLE salle_reponses (
  salle_id UUID NOT NULL REFERENCES salles(id) ON DELETE CASCADE,
  question_index INTEGER NOT NULL,
  compte_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reponse JSONB,
  points INTEGER NOT NULL,
  juste BOOLEAN NOT NULL,
  PRIMARY KEY (salle_id, question_index, compte_id)
);
