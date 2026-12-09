/// Révision Leitner (LUM-073, PROG-09).
///
/// - Une réponse fausse, en découverte comme en révision, met le verset en
///   boîte 1, à revoir un jour plus tard.
/// - En révision, une réponse juste le fait passer à la boîte suivante ;
///   les boîtes 1 à 5 reviennent après 1, 3, 7, 14 et 30 jours. Après une
///   réponse juste en boîte 5, le verset sort de la file.
/// - Les échéances partent de `occurredAt` (la date de la réponse), jamais de
///   l'heure du calcul : changer l'heure de l'appareil ne bloque rien.
/// - La révision ne touche ni au pourcentage ni à l'ouverture des niveaux.
library;

import '../config/parametres.dart';
import '../model/answer.dart';
import '../model/journal.dart';
import '../model/projections.dart';
import '../model/series.dart';
import 'user_state.dart';

/// Nombre de boîtes (5).
int get leitnerBoxCount => leitnerIntervalsDays.length;

/// L'échéance d'un verset qui entre en boîte [box] à [from].
DateTime leitnerDueDate(int box, DateTime from) =>
    from.add(Duration(days: leitnerIntervalsDays[box - 1]));

/// Met à jour la file de révision après la réponse [event].
BookState applyLeitner(BookState state, AnswerEvent event) {
  final revision = {...state.revision};
  final correct = event.status == AnswerStatus.correct;
  final review = event.seriesKind == SeriesKind.review;
  for (final verseId in event.supportVerseIds) {
    final item = revision[verseId];
    RevisionItem inBox(int box) => RevisionItem(
      verseId: verseId,
      bookId: state.bookId,
      box: box,
      dueAt: leitnerDueDate(box, event.occurredAt),
      lastPatternId: event.patternId,
      lastFingerprint: event.fingerprint,
    );
    if (!correct) {
      // Faux, en découverte ou en révision : boîte 1.
      revision[verseId] = inBox(1);
    } else if (review && item != null) {
      if (item.box >= leitnerBoxCount) {
        revision.remove(verseId); // Su après la boîte 5 : sort de la file.
      } else {
        revision[verseId] = inBox(item.box + 1);
      }
    }
    // Juste en découverte : le verset n'entre pas en révision.
  }
  return state.copyWith(revision: revision);
}

/// Les versets en révision d'un livre, par échéance puis par identifiant.
List<RevisionItem> revisionQueue(BookState state) =>
    state.revision.values.toList()..sort(_byDueDate);

/// Les versets arrivés à échéance à [now] (UTC).
List<RevisionItem> dueItems(BookState state, DateTime now) => [
  for (final item in revisionQueue(state))
    if (!item.dueAt.isAfter(now)) item,
];

/// Vrai si une série de révision peut être proposée à [now] : au moins
/// `reviewMinDueItems` (5) versets à revoir.
bool isReviewAvailable(BookState state, DateTime now) =>
    dueItems(state, now).length >= reviewMinDueItems;

int _byDueDate(RevisionItem a, RevisionItem b) {
  final c = a.dueAt.compareTo(b.dueAt);
  return c != 0 ? c : a.verseId.compareTo(b.verseId);
}
