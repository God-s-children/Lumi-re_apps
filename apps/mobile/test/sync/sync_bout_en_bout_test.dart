// LUM-145 : deux appareils d'un même compte, avec le code de l'application,
// contre la vraie API et une vraie base PostgreSQL.
//
// Il faut le serveur d'essai (`apps/server/test/serveur_essai.dart`), puis :
//   API_ESSAI=http://127.0.0.1:8099 flutter test test/sync/sync_bout_en_bout_test.dart
// Sans API_ESSAI, ces tests sont passés. La CI les lance avec ceux du serveur.
import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:lumiere/sync/client_api.dart';
import 'package:lumiere/sync/journal_a_envoyer.dart';
import 'package:lumiere/sync/service_sync.dart';
import 'package:lumiere/sync/session_compte.dart';

final _base = Platform.environment['API_ESSAI'] ?? '';

/// Change à chaque lancement : les comptes et les identifiants sont neufs,
/// même sur une base déjà remplie.
var _numero = DateTime.now().microsecondsSinceEpoch % 0x100000000 * 1000;
final _lancement = '$_numero';

String _uuid() =>
    '00000000-0000-4000-8000-${(++_numero).toRadixString(16).padLeft(12, '0')}';

/// Un appareil : son journal, sa session, et les mêmes étapes que
/// `PiloteSync.maintenant`.
class _Appareil {
  _Appareil(this.nom);

  final String nom;
  final journal = <JournalEvent>[];
  var session = const SessionCompte();
  final reseau = _Reseau();
  late EtatSync _etat;

  Future<void> connecter(String compte) async {
    final sub = '$compte-$_lancement';
    final google = await http.get(Uri.parse('$_base/essai/jeton?sub=$sub'));
    final reponse = await http.post(
      Uri.parse('$_base/v1/auth/google'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'idToken': (jsonDecode(google.body) as Map)['idToken'],
        'plateforme': 'android',
      }),
    );
    expect(reponse.statusCode, 200, reason: reponse.body);
    final jetons = jsonDecode(reponse.body) as Map<String, dynamic>;
    session = SessionCompte(
      compteId: sub,
      accessToken: jetons['accessToken'] as String,
      refreshToken: jetons['refreshToken'] as String,
    );
    rouvrir();
  }

  /// L'état des essais n'est pas gardé quand l'application se ferme.
  void rouvrir() => _etat = EtatSync(compteId: session.compteId);

  void jouer(int verset, {bool juste = true, String? id, DateTime? quand}) =>
      journal.add(
        JournalEvent.answer(
          eventId: id ?? _uuid(),
          profileId: 'profil-$nom',
          deviceId: nom,
          occurredAt: quand ?? DateTime.utc(2026, 12, 1, 8, verset),
          corpusVersion: '0.2.1',
          generatorVersion: '4',
          seriesId: 'serie-$nom',
          seriesKind: SeriesKind.discovery,
          bookId: 'Mark',
          level: 1,
          fingerprint: 'fp-$nom-$verset',
          patternId: PatternId.fillBlankChoice,
          supportVerseIds: ['Mark.1.$verset'],
          status: juste ? AnswerStatus.correct : AnswerStatus.incorrect,
        ),
      );

  ClientApi get client => ClientApi(
    session: () => session,
    enregistrer: (suivante) async => session = suivante,
    httpClient: reseau,
    base: _base,
  );

  Future<String> synchroniser() async {
    final aEnvoyer = JournalAEnvoyer(
      locaux: journal,
      synchronises: {...session.synchronises},
      refuses: {...session.refuses},
      dernierSeqRecu: session.dernierSeq,
    );
    final indicateur = await ServiceSync(
      client: client,
      journal: aEnvoyer,
      etat: _etat,
    ).synchroniser(reseau: true);
    journal.addAll(aEnvoyer.recus);
    session = session.copyWith(
      dernierSeq: aEnvoyer.seqAGarder,
      synchronises: aEnvoyer.synchronises,
      refuses: aEnvoyer.refuses,
      indicateur: indicateur,
    );
    return indicateur;
  }

  List<String> get ids => [for (final e in journal) e.eventId]..sort();

  /// Pourcentage, séries et révisions dues se calculent tous de là.
  UserState get progression => projectJournal(journal);
}

/// Le vrai réseau, qu'on peut couper juste après que le serveur a répondu.
class _Reseau extends http.BaseClient {
  final _vrai = IOClient();
  var perdreLaReponse = false;
  final envois = <String>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest requete) async {
    envois.add('${requete.method} ${requete.url.path}');
    final reponse = await _vrai.send(requete);
    if (perdreLaReponse) {
      perdreLaReponse = false;
      await reponse.stream.drain<void>();
      throw http.ClientException('réseau coupé');
    }
    return reponse;
  }
}

void main() {
  group(
    'contre la vraie API',
    skip: _base.isEmpty ? 'API_ESSAI absent : pas de serveur' : false,
    () {
      test('ce qui est joué hors ligne sur deux appareils se retrouve sur les '
          'deux, avec la même progression', () async {
        final telephone = _Appareil('telephone')
          ..jouer(1)
          ..jouer(2, juste: false)
          ..jouer(3);
        final ordinateur = _Appareil('ordinateur')
          ..jouer(4)
          ..jouer(2);
        await telephone.connecter('alice');
        await ordinateur.connecter('alice');

        expect(await telephone.synchroniser(), 'Synchronisé');
        expect(await ordinateur.synchroniser(), 'Synchronisé');
        expect(await telephone.synchroniser(), 'Synchronisé');

        expect(telephone.ids, hasLength(5));
        expect(telephone.ids, ordinateur.ids);
        expect(telephone.progression, ordinateur.progression);
        expect(telephone.progression.books['Mark'], isNotNull);
      });

      test('une réponse du serveur perdue en route : ni perte ni '
          'doublon', () async {
        final telephone = _Appareil('telephone')
          ..jouer(1)
          ..jouer(2);
        final ordinateur = _Appareil('ordinateur');
        await telephone.connecter('bruno');
        await ordinateur.connecter('bruno');

        telephone.reseau.perdreLaReponse = true;
        expect(await telephone.synchroniser(), 'En attente de connexion');
        expect(telephone.session.synchronises, isEmpty);

        telephone.rouvrir();
        expect(await telephone.synchroniser(), 'Synchronisé');
        await ordinateur.synchroniser();
        expect(telephone.ids, hasLength(2));
        expect(ordinateur.ids, telephone.ids);
      });

      test('jeton expiré : la synchronisation et l\'écran Compte le '
          'rafraîchissent ensemble, la session reste ouverte', () async {
        final telephone = _Appareil('telephone')..jouer(1);
        await telephone.connecter('chloe');
        telephone.session = telephone.session.copyWith(accessToken: 'expire');

        final (indicateur, export) = await (
          telephone.synchroniser(),
          telephone.client.exporterCompte(),
        ).wait;
        expect(indicateur, 'Synchronisé');
        expect(export, isNotNull);
        expect(
          telephone.reseau.envois.where((e) => e.endsWith('rafraichir')),
          hasLength(1),
        );
        // Une session révoquée ne se rafraîchirait plus.
        expect(await telephone.client.rafraichir(), isTrue);
      });

      test('une date trop en avance et un identifiant invalide ne bloquent '
          'pas le reste', () async {
        final telephone = _Appareil('telephone')
          ..jouer(1)
          ..jouer(2, quand: DateTime.now().toUtc().add(const Duration(days: 9)))
          ..jouer(3, id: 'reponse-importee')
          ..jouer(4);
        final ordinateur = _Appareil('ordinateur');
        await telephone.connecter('david');
        await ordinateur.connecter('david');

        expect(await telephone.synchroniser(), 'Synchronisé');
        await ordinateur.synchroniser();
        expect(ordinateur.journal, hasLength(2));
        expect(telephone.journal, hasLength(4), reason: 'rien n\'est effacé');
      });

      test('deux comptes ne se mélangent pas', () async {
        final emma = _Appareil('telephone')..jouer(1);
        final farid = _Appareil('ordinateur')..jouer(2);
        await emma.connecter('emma');
        await farid.connecter('farid');
        await emma.synchroniser();
        await farid.synchroniser();
        await emma.synchroniser();
        expect(emma.ids, hasLength(1));
        expect(farid.ids, hasLength(1));
      });
    },
  );
}
