import '../model/encouragement.dart';
import '../model/journal.dart';

/// Le moteur d'encouragements (section 12, Dev B, LUM-081 à LUM-083).
///
/// Il choisit un message de la banque relue et remplace ses variables ; il
/// n'écrit jamais de phrase nouvelle (PR-3).
abstract interface class EncouragementEngine {
  /// Le message pour [context]. La sélection est déterministe et écarte les
  /// derniers messages de [history] (ENC-05). Il y a toujours un message de
  /// repli pour chaque déclencheur.
  Encouragement select(
    EncouragementContext context,
    Iterable<EncouragementShownEvent> history,
  );
}
