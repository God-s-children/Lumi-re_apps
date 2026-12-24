// LUM-107 : un rapport de plantage ne contient que l'erreur, sa trace, la
// version, le système et le navigateur.
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/crash/filtre_rapports.dart';
import 'package:lumiere/crash/rapports_plantage.dart';
import 'package:lumiere/ui/screens/ecran_a_propos.dart';
import 'package:sentry/sentry.dart';

import 'faux_envoi.dart';

/// Une erreur de base de données recopie la requête et ses valeurs.
class ErreurAvecReponse implements Exception {
  @override
  String toString() => 'INSERT INTO evenements VALUES ("profil-42", "Moïse")';
}

void main() {
  test('beforeSend retire les champs interdits', () {
    final rapport = SentryEvent(
      release: 'lumiere@1.0.0+1',
      environment: 'beta',
      serverName: 'telephone-de-marie',
      transaction: '/livre/Mark/niveau/1/serie',
      culprit: 'Moïse',
      logger: 'Moïse',
      message: SentryMessage('réponse saisie : Moïse'),
      user: SentryUser(id: 'profil-42', ipAddress: '203.0.113.7'),
      breadcrumbs: [Breadcrumb(message: 'saisie : Moïse')],
      tags: {'profil': 'profil-42'},
      fingerprint: ['profil-42'],
      // Un champ obsolète qui existe encore : il ne doit pas partir.
      // ignore: deprecated_member_use
      extra: {'journal': 'Moïse'},
      request: SentryRequest(
        url: 'https://exemple.invalid/livre/Mark',
        queryString: 'profil=profil-42',
        cookies: 'profil-42',
        headers: {'User-Agent': 'Firefox', 'Cookie': 'profil-42'},
      ),
      contexts: Contexts(
        device: SentryDevice(name: 'telephone-de-marie', memorySize: 4),
        operatingSystem: SentryOperatingSystem(name: 'Android', version: '16'),
        culture: SentryCulture(locale: 'fr_FR', timezone: 'Europe/Paris'),
      )..['journal'] = {'reponse': 'Moïse'},
      exceptions: [
        SentryException(
          type: 'SqliteException',
          value: 'valeurs : profil-42, Moïse',
          mechanism: Mechanism(
            type: 'lumiere',
            handled: false,
            description: 'Moïse',
            data: {'reponse': 'Moïse'},
          ),
          stackTrace: SentryStackTrace(
            frames: [
              SentryStackFrame(
                function: 'enregistrer',
                fileName: 'journal.dart',
                lineNo: 12,
                contextLine: 'Moïse',
                vars: {'reponse': 'Moïse'},
              ),
            ],
          ),
        ),
      ],
    );

    final envoye = filtrerRapport(rapport).toJson();
    final texte = envoye.toString();
    for (final interdit in [
      'Moïse',
      'profil',
      '203.0.113.7',
      'marie',
      'Mark',
      'Cookie',
      'Paris',
      'fr_FR',
    ]) {
      expect(texte, isNot(contains(interdit)));
    }
    for (final garde in [
      'SqliteException',
      'enregistrer',
      'journal.dart',
      'lumiere@1.0.0+1',
      'beta',
      'Android',
      'Firefox',
    ]) {
      expect(texte, contains(garde));
    }
  });

  test('le rapport vraiment envoyé : type, trace et version, sans le message '
      'de l\'erreur ni adresse IP', () async {
    final envoi = FauxEnvoi();
    final rapports = RapportsPlantage(
      adresse: adresseDEssai,
      permis: () => true,
      transport: envoi,
    )..demarrer();
    addTearDown(Sentry.close);

    try {
      throw ErreurAvecReponse();
    } on ErreurAvecReponse catch (e, pile) {
      await rapports.envoyer(e, pile);
    }

    expect(envoi.enveloppes, hasLength(1));
    final texte = envoi.enveloppes.single;
    expect(texte, contains('ErreurAvecReponse'));
    expect(texte, contains('sentry_filter_test.dart'));
    expect(texte, contains('lumiere@$versionApplication+$buildApplication'));
    expect(texte, isNot(contains('Moïse')));
    expect(texte, isNot(contains('profil-42')));
    final rapport = envoi.rapport(0);
    expect(rapport['environment'], 'dev');
    for (final champ in [
      'user',
      'message',
      'breadcrumbs',
      'server_name',
      'transaction',
      'tags',
      'extra',
    ]) {
      expect(rapport, isNot(contains(champ)));
    }
  });
}
