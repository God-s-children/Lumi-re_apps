import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../bible/plan_bible.dart';
import '../data/livres_provisoires.dart';

import 'apparence.dart';
import '../ui/screens/ecran_a_propos.dart';
import '../ui/screens/ecran_accueil.dart';
import '../ui/screens/ecran_bible.dart';
import '../ui/screens/ecran_compte_branche.dart';
import '../ui/screens/ecran_intro.dart';
import '../ui/screens/ecran_introuvable.dart';
import '../ui/screens/ecran_lecture_bible.dart';
import '../ui/screens/ecran_livre.dart';
import '../ui/screens/ecran_livres.dart';
import '../ui/screens/ecran_salon_branche.dart';
import '../ui/screens/ecran_parametres.dart';
import '../ui/screens/ecran_serie.dart';
import '../ui/screens/ecran_supprimer_compte.dart';

part 'routeur.g.dart';

/// Les adresses de l'application (LUM-090, CLI-02).
///
/// Les routes sont imbriquées sous `/` : sur Android, le bouton « retour »
/// remonte d'un niveau (série → livre → accueil, lecture → table des
/// livres → accueil). Sur le Web, `context.go` met à jour l'adresse, et le
/// bouton « précédent » du navigateur suit l'historique.
///
/// Tant que [introAVoir] est vrai, l'accueil mène à l'introduction
/// (LUM-102). Les autres adresses s'ouvrent directement : un lien partagé,
/// ou la page de suppression du compte.
GoRouter creerRouteur({
  String adresseInitiale = '/',
  bool Function()? introAVoir,
}) => GoRouter(
  initialLocation: adresseInitiale,
  redirect: (context, state) =>
      state.matchedLocation == '/' && (introAVoir?.call() ?? false)
      ? '/intro'
      : null,
  errorBuilder: (context, state) => const EcranIntrouvable(),
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const EcranAccueil(),
      routes: [
        GoRoute(
          path: 'livres',
          builder: (context, state) => const EcranLivres(),
        ),
        GoRoute(
          path: 'jouer',
          builder: (context, state) => const EcranJouerBranche(),
          routes: [
            GoRoute(
              path: 'creer',
              builder: (context, state) => const EcranCreerBranche(),
            ),
            GoRoute(
              path: 'rejoindre',
              builder: (context, state) => const EcranRejoindreBranche(),
            ),
            GoRoute(
              path: ':code',
              builder: (context, state) =>
                  EcranAttenteBranche(code: state.pathParameters['code']!),
            ),
          ],
        ),
        GoRoute(
          path: 'livre/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final nom = nomsCourtsProvisoires[id];
            if (nom == null) return const EcranIntrouvable();
            return EcranLivre(idLivre: id, nomLivre: nom);
          },
          routes: [
            GoRoute(
              path: 'niveau/:n/serie',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                final nom = nomsCourtsProvisoires[id];
                final niveau = int.tryParse(state.pathParameters['n']!);
                if (nom == null || niveau == null || niveau < 1) {
                  return const EcranIntrouvable();
                }
                return EcranSerie(idLivre: id, nomLivre: nom, niveau: niveau);
              },
            ),
            GoRoute(
              path: 'revision',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                final nom = nomsCourtsProvisoires[id];
                if (nom == null) return const EcranIntrouvable();
                return EcranSerie.revision(idLivre: id, nomLivre: nom);
              },
            ),
          ],
        ),
        GoRoute(
          path: 'bible',
          // La table des livres apparaît en fondu : l'accueil s'est déjà
          // approché de la Bible ouverte.
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 350),
            transitionsBuilder: _fondu,
            child: const EcranBible(),
          ),
          routes: [
            GoRoute(
              path: ':livre/:chapitre',
              pageBuilder: (context, state) {
                final id = state.pathParameters['livre']!;
                final chapitre = int.tryParse(
                  state.pathParameters['chapitre']!,
                );
                if (!nomsCourtsProvisoires.containsKey(id) ||
                    chapitre == null ||
                    chapitre < 1) {
                  return MaterialPage(
                    key: state.pageKey,
                    child: const EcranIntrouvable(),
                  );
                }
                // Une seule page de lecture, quel que soit le chapitre (une
                // clé fixe) : changer d'adresse tourne ses pages au lieu
                // d'empiler un nouvel écran. Elle arrive sans transition,
                // le feuilletage en tient lieu, et repart en fondu.
                return CustomTransitionPage(
                  key: const ValueKey('bible-lecture'),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: const Duration(milliseconds: 300),
                  transitionsBuilder: _fondu,
                  child: EcranLectureBible(
                    lieu: Lieu(id, chapitre),
                    depart: switch (state.extra) {
                      final DepartTable d => d,
                      _ => null,
                    },
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: 'parametres',
          builder: (context, state) => const EcranParametres(),
          routes: [
            GoRoute(
              path: 'compte',
              builder: (context, state) => const EcranCompteBranche(),
            ),
            // La même page que `/a-propos` : d'ici, le retour ramène aux
            // paramètres.
            GoRoute(
              path: 'a-propos',
              builder: (context, state) => const EcranAPropos(),
            ),
          ],
        ),
        // Page publique demandée par Google Play : comment supprimer son
        // compte, même sans l'application (LUM-147).
        GoRoute(
          path: 'supprimer-compte',
          builder: (context, state) => const EcranSupprimerCompte(),
        ),
        GoRoute(
          path: 'a-propos',
          builder: (context, state) => const EcranAPropos(),
        ),
        GoRoute(path: 'intro', builder: (context, state) => const EcranIntro()),
      ],
    ),
  ],
);

Widget _fondu(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaire,
  Widget child,
) => FadeTransition(
  opacity: CurveTween(curve: Curves.easeOut).animate(animation),
  child: child,
);

/// Le routeur de l'application, gardé en vie pour toute sa durée.
@Riverpod(keepAlive: true)
GoRouter routeur(Ref ref) {
  final routeur = creerRouteur(introAVoir: () => !ref.read(introVueProvider));
  ref.onDispose(routeur.dispose);
  return routeur;
}
