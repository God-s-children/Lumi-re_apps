// LUM-146 : les parcours du compte, avec la vraie base de l'appareil.
//
// Ils passent toujours contre une API en mémoire et, si API_ESSAI est donné
// (voir sync_bout_en_bout_test.dart), contre la vraie API et PostgreSQL.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:lumiere/data/data_layer.dart';
import 'package:lumiere/data/drift_stores.dart';
import 'package:lumiere/data/user_database.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/providers/bible.dart';
import 'package:lumiere/providers/couche_donnees.dart';
import 'package:lumiere/bible/plan_bible.dart';
import 'package:lumiere/sync/connexion_compte.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'faux_serveur.dart';

final _essai = Platform.environment['API_ESSAI'] ?? '';
var _numero = DateTime.now().microsecondsSinceEpoch % 0x100000000 * 1000;
final _lancement = '$_numero';

String _uuid() =>
    '00000000-0000-4000-9000-${(++_numero).toRadixString(16).padLeft(12, '0')}';

/// L'application sur un appareil : sa base, ses préférences, son réseau.
class _Appareil {
  _Appareil._(this._prefs, this._reseau, this._base, this._jeton) {
    ouvrir();
  }

  static Future<_Appareil> neuf(
    http.Client reseau,
    String base,
    Future<String> Function(String compte) jeton,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final appareil = _Appareil._(
      await SharedPreferences.getInstance(),
      reseau,
      base,
      jeton,
    );
    addTearDown(() async {
      appareil.app.dispose();
      await appareil._db.close();
    });
    return appareil;
  }

  final SharedPreferences _prefs;
  final http.Client _reseau;
  final String _base;
  final Future<String> Function(String compte) _jeton;
  final _db = UserDatabase(NativeDatabase.memory());
  late DataLayer donnees;
  late ProviderContainer app;

  /// Le compte choisi dans la fenêtre de Google ; `null` si on la ferme.
  String? choix;

  void ouvrir() {
    donnees = DataLayer(
      corpus: InMemoryCorpus.markSample(),
      events: DriftEventStore(_db),
      series: DriftSeriesStore(_db),
      eraseProgress: _db.eraseProgress,
      storage: 'mémoire',
      close: () async {},
    );
    app = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(_prefs),
        coucheDonneesProvider.overrideWith((ref) async => donnees),
        adresseApiProvider.overrideWithValue(_base),
        clientHttpProvider.overrideWithValue(_reseau),
        jetonGoogleProvider.overrideWithValue(
          () async => choix == null ? null : await _jeton(choix!),
        ),
      ],
    );
  }

  /// L'application est fermée, puis rouverte.
  void rouvrir() {
    app.dispose();
    ouvrir();
  }

  ConnexionCompte get connexion => app.read(connexionCompteProvider.notifier);
  SessionCompte get session => app.read(sessionCompteProvider);

  Future<IssueConnexion> connecter(String compte) {
    choix = compte;
    return connexion.connecter();
  }

  Future<void> synchroniser() => app.read(synchroniseurProvider).passer();

  Future<void> jouer(int nombre) async {
    for (var i = 0; i < nombre; i++) {
      await donnees.events.append(
        JournalEvent.answer(
          eventId: _uuid(),
          profileId: 'profil',
          deviceId: 'appareil',
          occurredAt: DateTime.utc(2026, 12, 1, 8, i),
          corpusVersion: '0.2.1',
          generatorVersion: '4',
          seriesId: 'serie',
          seriesKind: SeriesKind.discovery,
          bookId: 'Mark',
          level: 1,
          fingerprint: 'fp-$_numero',
          patternId: PatternId.fillBlankChoice,
          supportVerseIds: ['Mark.1.${i + 1}'],
          status: AnswerStatus.correct,
        ),
      );
    }
  }

  Future<List<String>> ids() async =>
      [for (final e in await donnees.events.all()) e.eventId]..sort();
}

void _parcours(Future<_Appareil> Function() neuf) {
  test('première connexion avec des réponses, puis un appareil neuf', () async {
    final telephone = await neuf();
    await telephone.jouer(3);
    expect(await telephone.connecter('alice'), IssueConnexion.connecte);
    expect(telephone.session.connecte, isTrue);
    expect(telephone.session.indicateur, 'Synchronisé');
    expect(telephone.session.reponsesAjoutees, 3);

    final ordinateur = await neuf();
    await ordinateur.connecter('alice');
    expect(ordinateur.session.reponsesAjoutees, isNull);
    expect(await ordinateur.ids(), await telephone.ids());
    expect(await ordinateur.donnees.events.etat(), isNot(const UserState()));

    // Les réponses suivantes ne sont plus « ajoutées à la connexion ».
    await telephone.jouer(1);
    await telephone.synchroniser();
    expect(telephone.session.reponsesAjoutees, 3);
  });

  test(
    'un autre compte est refusé, même après déconnexion et redémarrage',
    () async {
      final appareil = await neuf();
      await appareil.jouer(2);
      await appareil.connecter('bruno');
      final avant = await appareil.ids();
      await appareil.connexion.deconnecter(garder: true);
      expect(appareil.session.connecte, isFalse);
      expect(await appareil.ids(), avant);
      appareil.rouvrir();

      expect(await appareil.connecter('chloe'), IssueConnexion.autreCompte);
      expect(appareil.session.connecte, isFalse);
      expect(appareil.session.autreCompte, isTrue);
      await appareil.connexion.abandonner();
      expect(appareil.session.autreCompte, isFalse);
      expect(await appareil.ids(), avant);

      // Rien n'est passé d'un compte à l'autre.
      final deChloe = await neuf();
      await deChloe.connecter('chloe');
      expect(await deChloe.ids(), isEmpty);

      // Le bon compte, lui, est accepté.
      expect(await appareil.connecter('bruno'), IssueConnexion.connecte);
      expect(await appareil.ids(), avant);
    },
  );

  test('un autre compte après effacement : seulement ses réponses', () async {
    final deFarid = await neuf();
    await deFarid.jouer(1);
    await deFarid.connecter('farid');

    final appareil = await neuf();
    await appareil.jouer(2);
    await appareil.connecter('emma');
    final aEmma = await appareil.ids();
    await appareil.connexion.deconnecter(garder: true);
    await appareil.connecter('farid');
    expect(
      await appareil.connexion.effacerPuisConnecter(),
      IssueConnexion.connecte,
    );
    expect(await appareil.ids(), await deFarid.ids());
    expect(appareil.session.autreCompte, isFalse);

    // Le compte d'Emma n'a rien perdu.
    final deEmma = await neuf();
    await deEmma.connecter('emma');
    expect(await deEmma.ids(), aEmma);
  });

  test('déconnexion en oubliant : tout part, tout revient', () async {
    final appareil = await neuf();
    await appareil.jouer(2);
    await appareil.connecter('gaelle');
    final avant = await appareil.ids();
    await appareil.app
        .read(derniereLectureProvider.notifier)
        .noter(const Lieu('Mark', 3));
    expect(await appareil.connexion.reponsesNonEnvoyees(), 0);
    await appareil.connexion.deconnecter(garder: false);
    expect(await appareil.ids(), isEmpty);
    expect(await appareil.donnees.events.etat(), const UserState());
    appareil.rouvrir();
    expect(appareil.session.proprietaire, isNull);
    expect(appareil.app.read(derniereLectureProvider), isNull);

    await appareil.connecter('gaelle');
    expect(await appareil.ids(), avant);
  });

  test('compte supprimé : la progression reste et part vers un nouveau '
      'compte', () async {
    final appareil = await neuf();
    await appareil.jouer(2);
    await appareil.connecter('hugo');
    expect(await appareil.connexion.supprimer(), isTrue);
    expect(appareil.session.connecte, isFalse);
    expect(await appareil.ids(), hasLength(2));

    expect(await appareil.connecter('ines'), IssueConnexion.connecte);
    expect(appareil.session.reponsesAjoutees, 2);
    final autre = await neuf();
    await autre.connecter('ines');
    expect(await autre.ids(), await appareil.ids());
  });
}

void main() {
  // Plusieurs appareils, donc plusieurs bases, dans un même test.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('avec une API en mémoire :', () {
    late FauxServeur serveur;
    setUp(() => serveur = FauxServeur());
    Future<_Appareil> neuf() => _Appareil.neuf(
      serveur.client,
      'https://api.exemple',
      (compte) async => compte,
    );

    _parcours(neuf);

    test(
      'fenêtre de Google fermée, puis réseau coupé : rien ne change',
      () async {
        final appareil = await neuf();
        await appareil.jouer(1);
        expect(await appareil.connexion.connecter(), IssueConnexion.annulee);
        serveur.enPanne = true;
        expect(await appareil.connecter('alice'), IssueConnexion.echec);
        expect(appareil.session.proprietaire, isNull);
        expect(await appareil.ids(), hasLength(1));
        expect(appareil.app.read(connexionCompteProvider), isFalse);
      },
    );

    test('abandonner ferme la session ouverte sur l\'autre compte', () async {
      final appareil = await neuf();
      await appareil.connecter('alice');
      await appareil.connexion.deconnecter(garder: true);
      await appareil.connecter('bruno');
      await appareil.connexion.abandonner();
      expect(serveur.sessionsFermees, ['r-alice', 'r-bruno']);
    });

    test('les réponses pas encore envoyées sont comptées', () async {
      final appareil = await neuf();
      await appareil.connecter('alice');
      await appareil.jouer(2);
      serveur.enPanne = true;
      expect(await appareil.connexion.reponsesNonEnvoyees(), 2);
      serveur.enPanne = false;
      expect(await appareil.connexion.reponsesNonEnvoyees(), 0);
    });

    test('effacer pendant une synchronisation : ce qui arrive ensuite n\'est '
        'pas écrit', () async {
      final autre = await neuf();
      await autre.jouer(3);
      await autre.connecter('alice');

      final appareil = await neuf();
      await appareil.jouer(1);
      serveur.retenue = Completer<void>();
      // La connexion attend la première synchronisation, retenue.
      final connexion = appareil.connecter('alice');
      while (serveur.comptes['id-alice']!.length < 4) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      await appareil.app.read(sessionCompteProvider.notifier).deconnecter();
      serveur.retenue!.complete();
      await connexion;
      expect(await appareil.ids(), hasLength(1));
      expect(appareil.session.synchronises, isEmpty);

      await appareil.connexion.deconnecter(garder: false);
      expect(await appareil.ids(), isEmpty);
    });

    test('suppression refusée par le serveur : toujours connecté', () async {
      final appareil = await neuf();
      await appareil.connecter('alice');
      serveur.enPanne = true;
      await expectLater(
        appareil.connexion.supprimer(),
        throwsA(isA<http.ClientException>()),
      );
      expect(appareil.session.connecte, isTrue);
    });
  });

  group(
    'contre la vraie API :',
    skip: _essai.isEmpty ? 'API_ESSAI absent : pas de serveur' : false,
    () => _parcours(
      () => _Appareil.neuf(IOClient(HttpClient()), _essai, (compte) async {
        final reponse = await http.get(
          Uri.parse('$_essai/essai/jeton?sub=$compte-$_lancement'),
        );
        return (jsonDecode(reponse.body) as Map)['idToken'] as String;
      }),
    ),
  );
}
