/// Choix d'un encouragement (LUM-083, ENC-05, section 4.6 b des tickets).
///
/// 1. Contexte : l'événement et ses valeurs ([EncouragementContext]).
/// 2. Filtrage : messages actifs et relus, du bon déclencheur, dont toutes
///    les conditions sont vraies et toutes les variables ont une valeur.
/// 3. Non-répétition : on écarte les 5 derniers messages affichés pour ce
///    déclencheur (`EncouragementShownEvent` du journal).
/// 4. Repli : s'il ne reste rien, on prend un message générique (sans
///    condition) de ce déclencheur, même déjà affiché.
/// 5. Choix : `hash(eventId) mod nombre de messages`, déterministe.
/// 6. Remplissage des variables ([renderEncouragement]).
/// 7. L'application affiche le message et enregistre [shownEvent].
library;

import 'dart:convert';

import '../config/parametres.dart';
import '../journal/event_store.dart';
import '../model/encouragement.dart';
import '../model/journal.dart';
import '../ports/encouragement_engine.dart';
import 'bank.dart';
import 'render.dart';

/// [EncouragementEngine] sur la banque relue (LUM-081).
class BankEncouragementEngine implements EncouragementEngine {
  /// Seuls les messages actifs et relus de [bank] sont gardés (PR-3).
  BankEncouragementEngine(List<EncouragementMessage> bank)
    : _messages = List.unmodifiable(
        bank.where((m) => m.active && m.isReviewed).toList()
          ..sort((a, b) => a.id.compareTo(b.id)),
      );

  /// La banque publiée dans le corpus (`CorpusRepository.encouragements`) :
  /// elle ne contient que des messages actifs et relus, contrôlés avant la
  /// construction ; le corpus ne garde pas le nom du relecteur, d'où ce
  /// constructeur qui n'en exige pas. Les messages inactifs restent écartés.
  BankEncouragementEngine.published(List<EncouragementMessage> bank)
    : _messages = List.unmodifiable(
        bank.where((m) => m.active).toList()
          ..sort((a, b) => a.id.compareTo(b.id)),
      );

  final List<EncouragementMessage> _messages;

  /// Vrai si la banque a au moins un message pour [trigger].
  bool hasMessagesFor(EncouragementTrigger trigger) =>
      _messages.any((m) => m.trigger == trigger);

  /// Lève une [StateError] si aucun message de [context.trigger] n'est
  /// utilisable, même en repli : la banque publiée doit avoir un message
  /// générique pour chaque déclencheur (contrôlé par `bankProblems`).
  @override
  Encouragement select(
    EncouragementContext context,
    Iterable<EncouragementShownEvent> history,
  ) {
    final eligible = [
      for (final m in _messages)
        if (m.trigger == context.trigger &&
            conditionsMatch(m.conditions, context) &&
            _variablesAvailable(m.text, context))
          m,
    ];
    final recent = recentMessageIds(context.trigger, history);
    var candidates = [
      for (final m in eligible)
        if (!recent.contains(m.id)) m,
    ];
    if (candidates.isEmpty) {
      candidates = [
        for (final m in _messages)
          if (m.trigger == context.trigger &&
              _isGeneric(m.conditions) &&
              _variablesAvailable(m.text, context))
            m,
      ];
    }
    if (candidates.isEmpty) {
      throw StateError('aucun message pour ${context.trigger.name}');
    }
    final m = candidates[stableHash(context.eventId) % candidates.length];
    return Encouragement(
      messageId: m.id,
      trigger: m.trigger,
      text: renderEncouragement(m.text, context),
    );
  }

  /// Plusieurs événements en même temps (fin de série qui franchit un
  /// palier et ouvre un niveau…) : 2 messages au plus, dans l'ordre de
  /// [triggerPriority] (section 4.6 a). Les autres sont ignorés.
  List<Encouragement> selectForEvents(
    List<EncouragementContext> contexts,
    Iterable<EncouragementShownEvent> history,
  ) {
    final sorted = [...contexts]
      ..sort(
        (a, b) => triggerPriority
            .indexOf(a.trigger)
            .compareTo(triggerPriority.indexOf(b.trigger)),
      );
    return [
      for (final c in sorted.take(maxEncouragementsAtOnce)) select(c, history),
    ];
  }
}

/// Nombre maximal de messages affichés en même temps (section 4.6 a).
const int maxEncouragementsAtOnce = 2;

/// Ordre de priorité quand plusieurs événements arrivent ensemble : palier,
/// niveau ouvert, série, niveau terminé (section 4.6 a), puis les autres.
const List<EncouragementTrigger> triggerPriority = [
  EncouragementTrigger.coverageMilestone,
  EncouragementTrigger.levelUnlocked,
  EncouragementTrigger.seriesPassed,
  EncouragementTrigger.seriesFailed,
  EncouragementTrigger.levelCompleted,
  EncouragementTrigger.reviewCompleted,
  EncouragementTrigger.returnAfterAbsence,
  EncouragementTrigger.questionCorrect,
  EncouragementTrigger.questionIncorrect,
];

/// Les identifiants des [encouragementNoRepeatWindow] (5) derniers messages
/// affichés pour [trigger], d'après le journal.
Set<String> recentMessageIds(
  EncouragementTrigger trigger,
  Iterable<EncouragementShownEvent> history,
) {
  final shown = history.where((e) => e.trigger == trigger).toList()
    ..sort(compareJournalEvents);
  return {
    for (final e in shown.reversed.take(encouragementNoRepeatWindow))
      e.messageId,
  };
}

/// Vrai si toutes les conditions de [c] sont vraies dans [context]. Une
/// condition dont la valeur manque dans le contexte est fausse.
bool conditionsMatch(EncouragementConditions c, EncouragementContext context) {
  final score = context.score;
  final total = context.total;
  final ratio = score != null && total != null && total > 0
      ? score / total
      : null;
  if (c.scoreMin != null && (ratio == null || ratio < c.scoreMin!)) {
    return false;
  }
  if (c.scoreMax != null && (ratio == null || ratio > c.scoreMax!)) {
    return false;
  }
  if (c.category != null && context.categoryName != c.category) return false;
  final level = context.level;
  if (c.levelMin != null && (level == null || level < c.levelMin!)) {
    return false;
  }
  if (c.levelMax != null && (level == null || level > c.levelMax!)) {
    return false;
  }
  if (c.milestone != null && context.milestone != c.milestone) return false;
  final due = context.revisionsDue;
  if (c.revisionsMin != null && (due == null || due < c.revisionsMin!)) {
    return false;
  }
  return true;
}

/// L'événement à enregistrer une fois [message] affiché (étape 7).
EncouragementShownEvent shownEvent(
  Encouragement message, {
  required String eventId,
  required String profileId,
  required String deviceId,
  required DateTime occurredAt,
  required String corpusVersion,
  required String generatorVersion,
}) => JournalEvent.encouragementShown(
  eventId: eventId,
  profileId: profileId,
  deviceId: deviceId,
  occurredAt: occurredAt.toUtc(),
  corpusVersion: corpusVersion,
  generatorVersion: generatorVersion,
  messageId: message.messageId,
  trigger: message.trigger,
) as EncouragementShownEvent;

/// Hachage FNV-1a 32 bits de [text] (UTF-8) : le même sur la VM et dans le
/// navigateur, contrairement à `String.hashCode`.
///
/// La multiplication par le nombre premier FNV (`0x01000193`) est faite en
/// deux morceaux qui restent sous 2^53, la précision exacte des nombres
/// dans le navigateur.
int stableHash(String text) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(text)) {
    h = h ^ b;
    h = (h * 0x193 + (h & 0xff) * 0x1000000) % 0x100000000;
  }
  return h;
}

bool _isGeneric(EncouragementConditions c) =>
    c == const EncouragementConditions();

bool _variablesAvailable(String text, EncouragementContext context) {
  try {
    renderEncouragement(text, context);
    return true;
  } on StateError {
    return false;
  }
}
