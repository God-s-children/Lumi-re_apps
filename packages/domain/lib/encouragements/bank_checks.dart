import '../config/parametres.dart';
import '../model/journal.dart';
import 'bank.dart';
import 'render.dart';

/// Les problèmes de la banque (LUM-081) ; une liste vide si elle peut être
/// intégrée au corpus. `corpus_tools encouragements check` et
/// `corpus_tools build` échouent s'il y en a.
///
/// Un message **actif** doit être relu (PR-3). Un brouillon inactif peut ne
/// pas l'être, mais son texte doit déjà être bien écrit.
List<String> bankProblems(List<EncouragementMessage> messages) {
  final problems = <String>[];
  final ids = <String>{};
  for (final m in messages) {
    void problem(String message) => problems.add('${m.id} : $message');
    if (m.id.trim().isEmpty) problems.add('message sans id');
    if (!ids.add(m.id)) problem('id en double');
    if (m.text.trim().isEmpty) problem('texte vide');
    for (final p in templateProblems(m.text)) {
      problem(p);
    }
    if (m.active && !m.isReviewed) {
      problem('message actif non relu (reviewed_by et reviewed_on requis)');
    }
    // Section 4.6 a : 60 caractères sous la correction d'une question, 140
    // ailleurs, variables remplacées par leur valeur la plus longue. Seuls
    // les messages actifs sont tenus : un brouillon peut encore être
    // raccourci à la rédaction (LUM-084).
    if (m.active) {
      final max = _underQuestion.contains(m.trigger)
          ? encouragementMaxLengthUnderQuestion
          : encouragementMaxLength;
      final length = longestRenderedLength(m.text);
      if (length > max) {
        problem('$length caractères au plus long, pour $max permis');
      }
    }
    final c = m.conditions;
    for (final (nom, valeur) in [
      ('score_min', c.scoreMin),
      ('score_max', c.scoreMax),
    ]) {
      if (valeur != null && (valeur < 0 || valeur > 1)) {
        problem('$nom doit être entre 0 et 1');
      }
    }
    if (c.scoreMin != null && c.scoreMax != null && c.scoreMin! > c.scoreMax!) {
      problem('score_min plus grand que score_max');
    }
    if (c.levelMin != null && c.levelMax != null && c.levelMin! > c.levelMax!) {
      problem('level_min plus grand que level_max');
    }
    if (c.milestone != null && !coverageMilestones.contains(c.milestone)) {
      problem('milestone doit valoir ${coverageMilestones.join(', ')}');
    }
  }
  // ENC-05 : dès qu'un déclencheur a un message actif, il lui faut au moins
  // un message actif générique (sans condition), pour le repli.
  final active = messages.where((m) => m.active);
  for (final trigger in {for (final m in active) m.trigger}) {
    final hasGeneric = active.any(
      (m) =>
          m.trigger == trigger &&
          m.conditions == const EncouragementConditions(),
    );
    if (!hasGeneric) {
      problems.add(
        '${trigger.name} : aucun message actif sans condition pour le repli',
      );
    }
  }
  return problems;
}

/// Les messages affichés sous la correction d'une question.
const Set<EncouragementTrigger> _underQuestion = {
  EncouragementTrigger.questionCorrect,
  EncouragementTrigger.questionIncorrect,
};
