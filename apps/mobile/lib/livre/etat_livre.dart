import 'package:domain/domain.dart';

import '../calcul/executeur.dart';
import '../data/data_layer.dart';

/// Ce que l'écran livre affiche (LUM-096) : la progression, chaque niveau
/// avec son état, et les versets à revoir. Tout vient des règles de
/// progression du domaine (LUM-072, LUM-073), rien n'est recalculé ici.
class EtatLivre {
  const EtatLivre({
    required this.idLivre,
    required this.versetsVus,
    required this.versetsEligibles,
    required this.pourcentage,
    required this.niveaux,
    required this.versetsDus,
    required this.revisionProposee,
  });

  final String idLivre;

  /// Versets éligibles déjà vus, et leur total (PROG-03).
  final int versetsVus;
  final int versetsEligibles;
  final int pourcentage;

  /// Les niveaux, de 1 au dernier.
  final List<EtatNiveau> niveaux;

  /// Versets à revoir aujourd'hui (PROG-09).
  final int versetsDus;

  /// Vrai s'il y en a assez pour une série de révision (5 au moins).
  final bool revisionProposee;
}

/// Un niveau du livre.
class EtatNiveau {
  const EtatNiveau({
    required this.niveau,
    required this.etat,
    required this.seriesValidees,
    this.peutCommencer = false,
    this.enCours,
    this.derniere,
  });

  final int niveau;

  /// Verrouillé, ouvert, en cours ou terminé (LUM-072).
  final LevelState etat;

  /// Séries de découverte validées à ce niveau (il en faut 2 pour ouvrir le
  /// suivant, PROG-05).
  final int seriesValidees;

  /// Vrai si une nouvelle série de découverte peut commencer.
  final bool peutCommencer;

  /// La série de découverte commencée et pas finie, à continuer.
  final SerieEnCours? enCours;

  /// La dernière série de découverte terminée ou abandonnée.
  final DerniereSerie? derniere;
}

/// Une série commencée : réponses données sur le nombre de questions.
class SerieEnCours {
  const SerieEnCours({required this.repondues, required this.total});

  final int repondues;

  /// `null` si le journal ne donne pas le nombre de questions.
  final int? total;
}

/// Le résultat de la dernière série d'un niveau.
class DerniereSerie {
  const DerniereSerie({
    required this.score,
    required this.total,
    required this.etat,
  });

  final int score;
  final int total;

  /// Validée, non validée ou abandonnée.
  final SeriesState etat;
}

/// Calcule l'[EtatLivre] d'après le [journal] du livre, à [maintenant].
EtatLivre etatLivre({
  required BookFacts faits,
  required Iterable<JournalEvent> journal,
  required DateTime maintenant,
}) {
  final etat = projectJournal(journal).book(faits.bookId);
  final progression = bookProgress(etat, faits);
  final etats = levelStates(etat, faits);
  final dus = dueItems(etat, maintenant.toUtc()).length;
  return EtatLivre(
    idLivre: faits.bookId,
    versetsVus: progression.seenEligibleCount,
    versetsEligibles: progression.eligibleCount,
    pourcentage: progression.displayedPercentage,
    versetsDus: dus,
    revisionProposee: isReviewAvailable(etat, maintenant.toUtc()),
    niveaux: [
      for (var n = 1; n <= faits.levelCount; n++)
        _niveau(n, etats[n] ?? LevelState.locked, etat, faits, progression),
    ],
  );
}

EtatNiveau _niveau(
  int niveau,
  LevelState etatNiveau,
  BookState etat,
  BookFacts faits,
  BookProgress progression,
) {
  final enCours = discoverySeriesInProgress(etat, niveau);
  // La dernière série finie du niveau : celle de plus grand rang.
  final finies =
      etat.series.values
          .where(
            (s) =>
                s.kind == SeriesKind.discovery &&
                s.level == niveau &&
                !s.isInProgress,
          )
          .toList()
        ..sort((a, b) => a.index.compareTo(b.index));
  final derniere = finies.lastOrNull;
  return EtatNiveau(
    niveau: niveau,
    etat: etatNiveau,
    seriesValidees: progression.passedSeriesByLevel[niveau] ?? 0,
    peutCommencer: canStartDiscoverySeries(etat, faits, niveau),
    enCours: enCours == null
        ? null
        : SerieEnCours(
            repondues: enCours.answers.length,
            total: enCours.questionCount,
          ),
    derniere: derniere == null
        ? null
        : DerniereSerie(
            score: derniere.correctCount,
            total: derniere.questionCount ?? derniere.answers.length,
            etat: seriesStateOf(
              derniere,
              gridRow: faits.gridRowByLevel[niveau] ?? niveau,
              questionCount: derniere.questionCount ?? derniere.answers.length,
            ),
          ),
  );
}

/// Lit le corpus et le journal de [donnees], puis calcule l'état du livre.
///
/// La projection du journal est faite par [executeur] (LUM-093) : hors du
/// fil d'interface quand c'est celui de la plateforme.
Future<EtatLivre> chargerEtatLivre(
  DataLayer donnees,
  String idLivre, {
  DateTime? maintenant,
  Executeur executeur = const ExecuteurDirect(),
}) async => executeur.executer(_etatLivre, (
  faits: await loadBookFacts(donnees.corpus, idLivre),
  journal: await donnees.events.byBook(idLivre),
  maintenant: maintenant ?? DateTime.now().toUtc(),
));

EtatLivre _etatLivre(
  ({BookFacts faits, List<JournalEvent> journal, DateTime maintenant}) a,
) => etatLivre(faits: a.faits, journal: a.journal, maintenant: a.maintenant);
