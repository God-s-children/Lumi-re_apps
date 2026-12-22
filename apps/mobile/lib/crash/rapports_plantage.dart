import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sentry/sentry.dart';

import '../providers/apparence.dart';
import '../providers/couche_donnees.dart';
import '../ui/screens/ecran_a_propos.dart';
import 'filtre_rapports.dart';

part 'rapports_plantage.g.dart';

/// L'adresse d'envoi des rapports, donnée à la compilation par
/// `--dart-define=SENTRY_DSN=…` (docs/runbooks/rapports_plantage.md). Vide,
/// comme sur un poste de développement : aucun rapport, aucun réglage.
@Riverpod(keepAlive: true)
String adresseRapports(Ref ref) => const String.fromEnvironment('SENTRY_DSN');

/// « Envoyer les rapports de plantage », dans les paramètres : activé par
/// défaut (Q1), gardé d'une ouverture à l'autre.
///
/// Sans préférences, on ne sait pas si la personne a refusé : rien ne part.
@Riverpod(keepAlive: true)
class EnvoiRapports extends _$EnvoiRapports {
  static const cle = 'envoiRapports';

  @override
  bool build() {
    final preferences = ref.watch(preferencesProvider);
    return preferences != null && (preferences.getBool(cle) ?? true);
  }

  Future<void> choisir({required bool envoyer}) async {
    state = envoyer;
    await ref.read(preferencesProvider)?.setBool(cle, envoyer);
  }
}

@Riverpod(keepAlive: true)
RapportsPlantage rapportsPlantage(Ref ref) => RapportsPlantage(
  adresse: ref.watch(adresseRapportsProvider),
  permis: () => ref.read(envoiRapportsProvider),
);

/// Envoie à Sentry les erreurs que personne n'a rattrapées (LUM-107).
///
/// Paquet `sentry`, et non `sentry_flutter` : voir la décision Q1.
class RapportsPlantage {
  RapportsPlantage({
    required this.adresse,
    required this.permis,
    this.transport,
  });

  final String adresse;

  /// Le choix de la personne, relu à chaque rapport.
  final bool Function() permis;

  /// Remplacé dans les tests, pour ne rien envoyer.
  final Transport? transport;

  /// Une erreur d'affichage peut se répéter à chaque image : sans limite,
  /// un seul téléphone viderait en deux minutes les 5 000 rapports du mois.
  static const maximumParOuverture = 10;

  Future<void>? _demarrage;
  var _envoyes = 0;

  /// À appeler une fois au lancement. N'attend rien : l'application
  /// s'ouvre sans que Sentry soit prêt.
  void demarrer() {
    if (adresse.isEmpty) return;
    _demarrage ??= _initialiser();
  }

  Future<void> _initialiser() => Sentry.init((o) {
    o
      ..dsn = adresse
      ..environment = const String.fromEnvironment(
        'SENTRY_ENVIRONMENT',
        defaultValue: 'dev',
      )
      ..release = 'lumiere@$versionApplication+$buildApplication'
      ..debug = false
      ..sendDefaultPii = false
      ..tracesSampleRate = null
      ..sendClientReports = false
      ..maxBreadcrumbs = 0
      ..enablePrintBreadcrumbs = false
      // Dernier passage avant l'envoi : le choix est relu ici, pour qu'il
      // vaille aussi pour un rapport déjà en préparation. On compte ici, et
      // non dans [envoyer], car Sentry écoute aussi les erreurs de l'isolat.
      ..beforeSend = (rapport, _) {
        if (!permis() || _envoyes >= maximumParOuverture) return null;
        _envoyes++;
        return filtrerRapport(rapport);
      };
    if (transport case final t?) o.transport = t;
  });

  /// Envoie l'erreur, si la personne le permet. Ne lève jamais : un rapport
  /// qui échoue ne doit pas devenir une erreur de plus.
  Future<void> envoyer(Object erreur, StackTrace? pile) async {
    final demarrage = _demarrage;
    if (demarrage == null) return;
    try {
      if (!permis() || _envoyes >= maximumParOuverture) return;
      await demarrage;
      await Sentry.captureException(
        ThrowableMechanism(Mechanism(type: 'lumiere', handled: false), erreur),
        stackTrace: pile,
      );
    } on Object catch (e) {
      debugPrint('Rapport de plantage non envoyé : $e');
    }
  }
}

/// La Bible embarquée ou la progression qui ne s'ouvrent pas : l'application
/// l'affiche, donc personne ne reçoit cette erreur. On l'envoie une fois,
/// car Riverpod réessaie tout seul.
final class SurveillanceDonnees extends ProviderObserver {
  var _signalee = false;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (_signalee || context.provider != coucheDonneesProvider) return;
    _signalee = true;
    unawaited(
      context.container
          .read(rapportsPlantageProvider)
          .envoyer(error, stackTrace),
    );
  }
}
