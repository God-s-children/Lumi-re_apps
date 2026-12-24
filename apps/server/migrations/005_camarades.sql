-- Camarades, blocages et invitations (LUM-155).
-- Un lien n'a qu'une ligne : le plus petit identifiant est toujours dans
-- compte_a. Il vaut « demande » tant que l'autre n'a pas accepté.
CREATE TABLE liens (
  compte_a UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  compte_b UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  statut TEXT NOT NULL,
  demandeur UUID NOT NULL,
  cree_le TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (compte_a, compte_b),
  CHECK (compte_a < compte_b)
);
CREATE INDEX liens_compte_b ON liens (compte_b);

-- Une ligne par sens : chacun peut bloquer l'autre, et ne lève que le sien.
CREATE TABLE blocages (
  bloqueur UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  bloque UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  PRIMARY KEY (bloqueur, bloque)
);
CREATE INDEX blocages_bloque ON blocages (bloque);

CREATE TABLE invitations (
  salle_id UUID NOT NULL REFERENCES salles(id) ON DELETE CASCADE,
  invite UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  de UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  PRIMARY KEY (salle_id, invite)
);
CREATE INDEX invitations_invite ON invitations (invite);
