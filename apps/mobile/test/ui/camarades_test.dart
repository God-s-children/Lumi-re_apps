// LUM-155 : camarades, blocage et invitations, contre une API en mémoire.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:lumiere/sync/synchroniseur.dart';
import 'package:lumiere/ui/camarades/camarades.dart';
import 'package:lumiere/ui/screens/ecran_partie.dart';
import 'package:lumiere/ui/screens/ecran_salon_branche.dart';
import 'package:material_ui/material_ui.dart';

class _Session extends SessionCompteNotifier {
  @override
  SessionCompte build() =>
      const SessionCompte(compteId: 'anne', accessToken: 'a');
}

Map<String, String> _joueur(String nom) => {
  'compteId': nom.toLowerCase(),
  'nom': nom,
};

void main() {
  late Map<String, List<Object?>> liens;
  late List<Object?> invitations;
  late List<String> appels;
  late bool panne;
  late String adresse;

  setUp(() {
    liens = {'camarades': [], 'recues': [], 'envoyees': [], 'bloques': []};
    invitations = [];
    appels = [];
    panne = false;
    adresse = '';
  });

  Future<http.Response> serveur(http.Request requete) async {
    if (panne) throw http.ClientException('réseau coupé');
    final chemin = requete.url.path;
    if (requete.method != 'GET') {
      appels.add(
        '${requete.method} $chemin'
        '${requete.body.isEmpty || requete.body == '{}' ? '' : ' ${requete.body}'}',
      );
    }
    if (chemin == '/v1/parties/KM23PQ/rejoindre') {
      return http.Response('{"erreur":"bloque","message":""}', 409);
    }
    return http.Response(
      jsonEncode(switch (chemin) {
        '/v1/invitations' => {'invitations': invitations},
        _ => liens,
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  Future<void> monter(WidgetTester tester, Widget contenu) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final routeur = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              contenu is EcranPartie || contenu is EcranRejoindreBranche
              ? contenu
              : Scaffold(body: SingleChildScrollView(child: contenu)),
        ),
        GoRoute(
          path: '/jouer/:code',
          builder: (_, etat) {
            adresse = etat.uri.path;
            return const SizedBox();
          },
        ),
      ],
    );
    addTearDown(routeur.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionCompteProvider.overrideWith(_Session.new),
          adresseApiProvider.overrideWithValue('https://api.exemple'),
          clientHttpProvider.overrideWithValue(MockClient(serveur)),
        ],
        child: MaterialApp.router(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: routeur,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    await tester.ensureVisible(find.text(texte).last);
    await tester.tap(find.text(texte).last);
    await tester.pumpAndSettle();
  }

  testWidgets('sous le classement, proposer puis « Demande envoyée »', (
    tester,
  ) async {
    await monter(
      tester,
      EcranPartie(
        phase: PhasePartie.bilan,
        nomLivre: 'Marc',
        bilan: const {'phrase': 'Gagnant : Anne', 'lignes': <Object?>[]},
        onQuitter: () {},
        onLivres: () {},
        suite: const CamaradesDuBilan(
          joueurs: [(compteId: 'paul', nom: 'Paul')],
        ),
      ),
    );
    liens['envoyees'] = [_joueur('Paul')];
    await toucher(tester, 'Devenir camarades');
    expect(appels, ['POST /v1/camarades {"compte":"paul"}']);
    expect(find.text('Demande envoyée'), findsOneWidget);
    expect(find.text('Devenir camarades'), findsNothing);
    expect(find.text('Retour aux livres'), findsOneWidget);
  });

  testWidgets('dans le compte, accepter, refuser, retirer et débloquer', (
    tester,
  ) async {
    liens = {
      'camarades': [_joueur('Marc')],
      'recues': [_joueur('Paul')],
      'envoyees': [_joueur('Ruth')],
      'bloques': [_joueur('Job')],
    };
    await monter(tester, const SectionCamarades());
    expect(find.text('Paul propose de devenir camarades'), findsOneWidget);
    expect(find.text('Demande envoyée'), findsOneWidget);
    expect(find.text('Compte bloqué'), findsOneWidget);

    await toucher(tester, 'Accepter');
    await toucher(tester, 'Refuser');
    await toucher(tester, 'Débloquer');
    // Retirer demande une confirmation, qu'on peut annuler.
    await toucher(tester, 'Retirer');
    await toucher(tester, 'Annuler');
    expect(appels, [
      'POST /v1/camarades {"compte":"paul"}',
      'POST /v1/camarades/paul/refuser',
      'DELETE /v1/blocages/job',
    ]);
    await toucher(tester, 'Retirer');
    await toucher(tester, 'Continuer');
    expect(appels.last, 'DELETE /v1/camarades/marc');
    expect(tester.takeException(), isNull);
  });

  testWidgets('entrer avec un code chez un joueur bloqué : pas « Réessayez »', (
    tester,
  ) async {
    await monter(tester, const EcranRejoindreBranche());
    await tester.enterText(find.byType(TextField), 'KM23PQ');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Ce n\'est pas possible avec ce joueur.'), findsOneWidget);
    expect(find.textContaining('Réessayez'), findsNothing);
  });

  testWidgets('bloquer demande une confirmation', (tester) async {
    liens['camarades'] = [_joueur('Marc')];
    await monter(tester, const SectionCamarades());
    await toucher(tester, 'Bloquer');
    expect(find.textContaining('Bloquer Marc ?'), findsOneWidget);
    expect(appels, isEmpty);
    await toucher(tester, 'Continuer');
    expect(appels, ['POST /v1/blocages {"compte":"marc"}']);
  });

  testWidgets('sans réseau, la liste le dit et se relit', (tester) async {
    panne = true;
    await monter(tester, const SectionCamarades());
    expect(find.textContaining('Vérifiez votre connexion'), findsOneWidget);
    panne = false;
    await toucher(tester, 'Réessayer');
    expect(find.textContaining('Personne pour l\'instant'), findsOneWidget);
  });

  testWidgets('dans l\'attente, inviter un camarade absent', (tester) async {
    liens['camarades'] = [_joueur('Marc'), _joueur('Paul')];
    await monter(
      tester,
      const InviterCamarades(code: 'AB23CD', presents: {'anne', 'paul'}),
    );
    expect(find.text('Paul'), findsNothing, reason: 'déjà dans la salle');
    await toucher(tester, 'Inviter');
    expect(appels, ['POST /v1/parties/AB23CD/inviter {"compte":"marc"}']);
    expect(find.text('Invitation envoyée'), findsOneWidget);
  });

  testWidgets('une invitation arrive seule et mène à la salle', (tester) async {
    await monter(tester, const InvitationsRecues());
    expect(find.text('Rejoindre'), findsNothing);
    invitations = [
      {'code': 'AB23CD', 'livre': 'Mark', 'niveau': 2, 'de': 'Paul'},
    ];
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text('Paul vous invite à jouer'), findsOneWidget);
    expect(find.text('Marc, niveau 2'), findsOneWidget);
    await toucher(tester, 'Rejoindre');
    expect(appels, ['POST /v1/parties/AB23CD/rejoindre']);
    expect(adresse, '/jouer/AB23CD');
  });
}
