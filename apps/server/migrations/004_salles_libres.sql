-- Salons ouverts à tous (LUM-161) : visibles dans la liste des parties
-- ouvertes. Une salle est privée tant que l'hôte ne l'ouvre pas.
ALTER TABLE salles ADD COLUMN libre BOOLEAN NOT NULL DEFAULT false;
