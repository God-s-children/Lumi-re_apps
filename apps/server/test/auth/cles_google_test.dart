// LUM-140 : les clés publiées par Google, contre un faux Google local.
import 'dart:convert';
import 'dart:io';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:serveur/auth/cles_google.dart';
import 'package:serveur/auth/verificateur_google.dart';
import 'package:test/test.dart';

import 'cles.dart';

void main() {
  late HttpServer google;
  late ClesGoogle cles;
  late VerificateurGoogle verificateur;
  late DateTime maintenant;
  late List<String> kids;
  var lectures = 0;
  var statut = 200;
  final signalees = <Object>[];

  setUp(() async {
    lectures = 0;
    statut = 200;
    signalees.clear();
    kids = ['a'];
    maintenant = DateTime.utc(2026, 12, 23, 12);
    google = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    google.listen((requete) async {
      lectures++;
      final cle = RSAPublicKey(clePubliqueTest.trim()).toJWK();
      requete.response
        ..statusCode = statut
        ..headers.set('cache-control', 'public, max-age=1000')
        ..headers.set('age', '400')
        ..write(
          jsonEncode({
            'keys': [
              for (final kid in kids) {...cle, 'kid': kid, 'alg': 'RS256'},
            ],
          }),
        );
      await requete.response.close();
    });
    cles = ClesGoogle(
      adresse: Uri.parse('http://127.0.0.1:${google.port}/certs'),
      maintenant: () => maintenant,
      signaler: signalees.add,
    );
    verificateur = VerificateurGoogle.enLigne(cles: cles, audience: 'client');
  });
  tearDown(() => google.close(force: true));

  Future<IdentiteGoogle> verifier(String? kid) => verificateur.verifier(
    idTokenDeTest(
      clePriveePem: clePriveeTest,
      audience: 'client',
      sub: 'anne',
      email: 'anne@example.com',
      kid: kid,
    ),
  );
  final refuse = throwsA(isA<JWTException>());

  test('un jeton est vérifié avec la clé qu\'il nomme, lue une fois', () async {
    final identites = await [verifier('a'), verifier('a')].wait;
    expect(identites.first.sub, 'anne');
    await verifier('a');
    expect(lectures, 1);
  });

  test('les clés sont relues à la fin de leur durée, âge déduit', () async {
    await verifier('a');
    maintenant = maintenant.add(const Duration(seconds: 599));
    await verifier('a');
    expect(lectures, 1);
    maintenant = maintenant.add(const Duration(seconds: 1));
    await verifier('a');
    expect(lectures, 2);
  });

  test('une clé nouvelle est cherchée tout de suite', () async {
    await verifier('a');
    kids = ['a', 'b'];
    maintenant = maintenant.add(const Duration(minutes: 1));
    expect((await verifier('b')).sub, 'anne');
  });

  test('des clés inventées ne font pas relire sans cesse', () async {
    for (var i = 0; i < 5; i++) {
      await expectLater(verifier('inventee-$i'), refuse);
    }
    await expectLater(verifier(null), refuse);
    expect(lectures, 1);
  });

  test('Google en panne : les clés connues servent encore', () async {
    await verifier('a');
    statut = 500;
    maintenant = maintenant.add(const Duration(hours: 1));
    expect((await verifier('a')).sub, 'anne');
    expect(lectures, 2);
    expect(signalees, hasLength(1));
  });

  test('Google en panne : une clé inconnue est peut-être nouvelle, le jeton '
      'n\'est pas refusé', () async {
    await verifier('a');
    statut = 500;
    maintenant = maintenant.add(const Duration(minutes: 1));
    final indisponible = throwsA(isA<ClesIndisponibles>());
    await expectLater(verifier('b'), indisponible);
    await expectLater(verifier('b'), indisponible);
    expect(signalees, hasLength(1));
    statut = 200;
    maintenant = maintenant.add(const Duration(minutes: 1));
    await expectLater(verifier('b'), refuse);
  });

  test('Google en panne au démarrage : ni accepté ni refusé, puis '
      'repris', () async {
    statut = 500;
    final indisponible = throwsA(isA<ClesIndisponibles>());
    await expectLater(verifier('a'), indisponible);
    statut = 200;
    await expectLater(verifier('a'), indisponible);
    maintenant = maintenant.add(const Duration(minutes: 1));
    expect((await verifier('a')).sub, 'anne');
  });

  test('un jeton sans signature, ou signé avec la clé publique, est '
      'refusé', () async {
    final corps = {'sub': 'anne', 'aud': 'client'};
    final hs = JWT(
      corps,
      header: {'kid': 'a'},
    ).sign(SecretKey(clePubliqueTest));
    String b64(Object o) =>
        base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
    final nul = '${b64({'alg': 'none', 'kid': 'a'})}.${b64(corps)}.';
    for (final jeton in [hs, nul, 'pas-un-jeton', '']) {
      await expectLater(verificateur.verifier(jeton), refuse);
    }
    expect(lectures, 0);
  });
}
