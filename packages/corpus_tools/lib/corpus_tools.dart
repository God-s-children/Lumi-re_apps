/// Outils de construction du corpus de Lumière (`corpus.sqlite`) :
/// import du texte USFM, lexiques, annotations, allocation des niveaux.
library;

/// Aide de la ligne de commande.
const String usage = '''
corpus_tools : outils du corpus de Lumière.

Commandes :
  check    contrôle l'intégrité du texte et de la versification, écrit
           build/rapport_integrite.md et échoue sur toute anomalie non
           justifiée dans data/source/versification.md (LUM-015)
  noms-propres
           extrait les noms propres candidats dans
           build/noms_propres_candidats.csv, à relire dans LUM-022 (LUM-021)
  annotations check [dossier] [--livre <Livre>] [--termine]
           contrôle les fichiers d'annotation de data/annotations/ (ou du
           dossier donné) : versets, entités, formes, rangs, péricopes,
           statuts (LUM-030). --livre n'en contrôle qu'un ; --termine dit
           ce qui manque pour le marquer « termine », secondes relectures
           comprises
  eligibilite
           statut d'éligibilité de chaque verset ; statistiques livre par
           livre dans build/rapport_eligibilite.md (LUM-023)
  notoriete
           notoriété de chaque verset éligible (références croisées
           d'OpenBible.info, centile par livre) ; les plus cités de chaque
           livre dans build/rapport_notoriete.md (LUM-025)
  difficulte
           difficulté de chaque verset éligible (notoriété, longueur, noms
           propres) ; résumé par livre dans build/rapport_difficulte.md
           (LUM-026)
  allocation
           répartit les versets éligibles de chaque livre en niveaux, du
           plus facile au plus difficile ; résumé dans
           build/rapport_allocation.md (LUM-027)
  encouragements check [--stats]
           contrôle data/encouragements/banque.yaml : clés, déclencheurs,
           variables de la liste fermée, messages actifs relus (LUM-081).
           --stats affiche le nombre de messages par événement (LUM-084).
           Si data/encouragements/grammaires.yaml existe, énumère les
           combinaisons et exige qu'elles soient dans
           expansions_relues.txt (LUM-082) ; sinon écrit
           build/expansions_a_relire.txt
  sample [--livre <Livre>] [--n 50] [--graine 1] [--forcer]
           tire n versets du livre (tous s'il en a moins), de façon
           reproductible, et écrit docs/relectures/<Livre>.csv à remplir
           par les relecteurs (LUM-028). Sans --livre, tire les 66 livres
           et saute un CSV déjà présent (LUM-029)
  sample-report
           taux d'erreur des CSV de docs/relectures/<Livre>.csv, par livre
           (LUM-029). Au-dessus de 5 % sur un livre entièrement relu, la
           commande échoue
  questions-sample [--livre <Livre>] [--graine 1] [--forcer]
           tire 30 questions par patron pour un livre de palier B, et 10
           questions pour un livre de palier A ; écrit
           docs/relectures/questions/<Livre>.csv (LUM-110)
  questions-report
           taux de relecture des CSV de docs/relectures/questions/,
           par livre et par patron (LUM-110)
  preannoter <Livre>
           propose une entité pour chaque mention de nom propre du livre
           (code OSIS, par exemple Mark) : écrit data/annotations/<Livre>/
           mentions.yaml et build/a_verifier_<Livre>.csv (LUM-031)
  preannoter-locuteurs <Livre>
           propose le locuteur de chaque parole (paroles de Jésus balisées
           \\wj, verbes « dit », « répondit »… suivis de « : »), à partir de
           mentions.yaml : écrit data/annotations/<Livre>/locuteurs.yaml et
           build/a_verifier_locuteurs_<Livre>.csv (LUM-032)
  preannoter-pericopes <Livre>
           propose un découpage en péricopes (chapitres, titres de section,
           transitions, paragraphes) : écrit data/annotations/<Livre>/
           pericopes.yaml (LUM-032)
  build [--check]
           construit build/corpus.sqlite et build/manifest.json avec les
           livres de data/livres.yaml et le palier B de data/annotations/ ;
           --check construit deux fois et vérifie que le résultat est
           identique et sous 25 Mo (LUM-016)
''';
