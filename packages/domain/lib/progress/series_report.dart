/// Le bilan d'une série terminée (LUM-098, section 4.6 a) : score, seuil,
/// pourcentage du livre avant et après, paliers franchis, niveaux ouverts
/// ou terminés, et les événements qui en découlent (`MilestoneEvent`,
/// contextes d'encouragement).
library;

import '../model/corpus.dart';
import '../model/encouragement.dart';
import '../model/journal.dart';
import '../model/projections.dart';
import '../model/series.dart';
import '../ports/progress_tracker.dart';
import '../config/parametres.dart';
import 'journal_progress_tracker.dart';
import 'levels.dart';
import 'projection.dart';
import 'series_lifecycle.dart';

/// Ce que l'écran de bilan affiche.
class SeriesReport {
  const SeriesReport({
    required this.seriesId,
    required this.bookId,
    required this.kind,
    required this.level,
    required this.seriesIndex,
    required this.score,
    required this.total,
    required this.thresholdPercent,
    required this.state,
    required this.percentBefore,
    required this.percentAfter,
    this.newVerses = 0,
    this.seenVerses = 0,
    this.eligibleVerses = 0,
    this.newMilestones = const [],
    this.unlockedLevels = const [],
    this.completedLevels = const [],
    this.advancedVerses = 0,
    this.masteredVerses = 0,
    this.backToFirstBoxVerses = 0,
  });

  final String seriesId;
  final String bookId;
  final SeriesKind kind;
  final int level;

  /// Rang de la série dans son niveau, à partir de 0.
  final int seriesIndex;

  /// Réponses justes.
  final int score;

  /// Nombre de questions.
  final int total;

  /// Seuil de validation de la ligne de grille du niveau, en pourcentage
  /// (60, 70 ou 75, PROG-06).
  final int thresholdPercent;

  /// Validée ou non validée.
  final SeriesState state;

  /// Pourcentage du livre (versets éligibles vus, PROG-03) avant la série
  /// et après.
  final int percentBefore;
  final int percentAfter;

  /// Versets éligibles vus pour la première fois dans cette série, vus en
  /// tout, et total du livre : dans un grand livre, une série ne change pas
  /// toujours le pourcentage affiché.
  final int newVerses;
  final int seenVerses;
  final int eligibleVerses;

  /// Paliers de couverture franchis par cette série et jamais encore
  /// célébrés (PROG-04), du plus petit au plus grand.
  final List<int> newMilestones;

  /// Niveaux ouverts par cette série (PROG-05).
  final List<int> unlockedLevels;

  /// Niveaux terminés (épuisés) par cette série.
  final List<int> completedLevels;

  /// Versets qui avancent d'une boîte de révision : revus et sus (PROG-09).
  final int advancedVerses;

  /// Versets sus après la dernière boîte : ils sortent de la révision.
  final int masteredVerses;

  /// Versets manqués : ils (re)partent en boîte 1 et reviendront demain.
  final int backToFirstBoxVerses;

  bool get passed => state == SeriesState.passed;
}

/// Le bilan de [series], d'après [journal] qui contient déjà sa fin
/// (`completed`). L'état « avant » est celui du journal sans aucun
/// événement de cette série.
SeriesReport seriesReport({
  required Series series,
  required BookFacts facts,
  required Iterable<JournalEvent> journal,
  ProgressTracker tracker = const JournalProgressTracker(),
}) {
  final events = journal.toList();
  final before = [
    for (final e in events)
      if (!_belongsTo(e, series.id)) e,
  ];
  final progressBefore = tracker.bookProgress(facts, before);
  final progressAfter = tracker.bookProgress(facts, events);
  final stateAfter = projectJournal(events).book(series.bookId);
  final record = stateAfter.series[series.id];
  // Les boîtes de révision avant et après, pour chaque verset de la série.
  final boxesBefore = projectJournal(before).book(series.bookId).revision;
  final boxesAfter = stateAfter.revision;
  var advanced = 0;
  var mastered = 0;
  var backToFirst = 0;
  final touched = {
    for (final e in events)
      if (e is AnswerEvent && e.seriesId == series.id) ...e.supportVerseIds,
  };
  for (final verseId in touched) {
    final b = boxesBefore[verseId];
    final a = boxesAfter[verseId];
    if (b != null && a == null) {
      mastered++;
    } else if (a != null && b != null && a.box > b.box) {
      advanced++;
    } else if (a != null && a.box == 1 && (b == null || a.dueAt != b.dueAt)) {
      backToFirst++;
    }
  }
  final gridRow = facts.gridRowByLevel[series.level] ?? 1;
  return SeriesReport(
    seriesId: series.id,
    bookId: series.bookId,
    kind: series.kind,
    level: series.level,
    seriesIndex: record?.index ?? 0,
    score: record?.correctCount ?? 0,
    total: series.questions.length,
    thresholdPercent: (seriesPassThreshold(gridRow) * 100).round(),
    state: record == null
        ? SeriesState.inProgress
        : seriesStateOf(
            record,
            gridRow: gridRow,
            questionCount: series.questions.length,
          ),
    percentBefore: progressBefore.displayedPercentage,
    percentAfter: progressAfter.displayedPercentage,
    newVerses:
        progressAfter.seenEligibleCount - progressBefore.seenEligibleCount,
    seenVerses: progressAfter.seenEligibleCount,
    eligibleVerses: progressAfter.eligibleCount,
    newMilestones: tracker.newMilestones(progressBefore, progressAfter, events),
    unlockedLevels: [
      for (final l in progressAfter.unlockedLevels)
        if (!progressBefore.unlockedLevels.contains(l)) l,
    ],
    completedLevels: [
      for (final l in progressAfter.exhaustedLevels)
        if (!progressBefore.exhaustedLevels.contains(l)) l,
    ],
    advancedVerses: advanced,
    masteredVerses: mastered,
    backToFirstBoxVerses: backToFirst,
  );
}

/// Un `MilestoneEvent` par palier de [report] : enregistré une fois le
/// bilan affiché, il empêche de célébrer deux fois le même palier
/// (PROG-04). [newEventId] donne un identifiant par événement.
List<MilestoneEvent> milestoneEvents(
  SeriesReport report,
  EventStamp stamp, {
  required String Function() newEventId,
}) => [
  for (final t in report.newMilestones)
    JournalEvent.milestone(
      eventId: newEventId(),
      profileId: stamp.profileId,
      deviceId: stamp.deviceId,
      occurredAt: stamp.occurredAt.toUtc(),
      corpusVersion: stamp.corpusVersion,
      generatorVersion: stamp.generatorVersion,
      bookId: report.bookId,
      threshold: t,
    ) as MilestoneEvent,
];

/// Les événements de fin de série qui appellent un encouragement (section
/// 4.6 a) : palier (le plus haut, s'il y en a plusieurs), niveaux ouverts,
/// série validée ou non (ou révision terminée), niveaux terminés.
///
/// L'ordre de priorité et la limite de 2 messages sont appliqués par
/// `BankEncouragementEngine.selectForEvents`. Chaque contexte a son propre
/// identifiant, tiré de [eventId] (celui de la fin de série), pour que le
/// choix du message reste déterministe.
List<EncouragementContext> seriesEncouragementContexts(
  SeriesReport report, {
  required String eventId,
  Book? book,
  String? categoryName,
}) {
  EncouragementContext context(
    EncouragementTrigger trigger, {
    int? level,
    int? milestone,
  }) => EncouragementContext(
    trigger: trigger,
    eventId: '$eventId:${trigger.name}${level ?? ''}',
    book: book,
    categoryName: categoryName,
    score: report.score,
    total: report.total,
    level: level ?? report.level,
    seriesIndex: report.seriesIndex,
    percentage: report.percentAfter,
    milestone: milestone,
  );

  return [
    if (report.newMilestones.isNotEmpty)
      context(
        EncouragementTrigger.coverageMilestone,
        milestone: report.newMilestones.last,
      ),
    for (final l in report.unlockedLevels)
      context(EncouragementTrigger.levelUnlocked, level: l),
    if (report.kind == SeriesKind.review)
      context(EncouragementTrigger.reviewCompleted)
    else
      context(
        report.passed
            ? EncouragementTrigger.seriesPassed
            : EncouragementTrigger.seriesFailed,
      ),
    for (final l in report.completedLevels)
      context(EncouragementTrigger.levelCompleted, level: l),
  ];
}

bool _belongsTo(JournalEvent e, String seriesId) => switch (e) {
  AnswerEvent(seriesId: final id) => id == seriesId,
  SeriesEvent(seriesId: final id) => id == seriesId,
  _ => false,
};
