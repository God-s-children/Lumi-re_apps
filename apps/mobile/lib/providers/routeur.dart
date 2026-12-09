import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/livres_provisoires.dart';

import '../ui/screens/ecran_a_propos.dart';
import '../ui/screens/ecran_accueil.dart';
import '../ui/screens/ecran_intro.dart';
import '../ui/screens/ecran_introuvable.dart';
import '../ui/screens/ecran_livre.dart';
import '../ui/screens/ecran_livres.dart';
import '../ui/screens/ecran_parametres.dart';
import '../ui/screens/ecran_revision.dart';
import '../ui/screens/ecran_serie.dart';

part 'routeur.g.dart';

/// Les adresses de l'application (LUM-090, CLI-02).
///
/// Les routes sont imbriquées sous `/` : sur Android, le bouton « retour »
/// remonte d'un niveau (série → livre → accueil). Sur le Web, `context.go`
/// met à jour l'adresse, et le bouton « précédent » du navigateur suit
/// l'historique.
GoRouter creerRouteur({String adresseInitiale = '/'}) => GoRouter(
  initialLocation: adresseInitiale,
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
                return EcranRevision(idLivre: id, nomLivre: nom);
              },
            ),
          ],
        ),
        GoRoute(
          path: 'parametres',
          builder: (context, state) => const EcranParametres(),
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

/// Le routeur de l'application, gardé en vie pour toute sa durée.
@Riverpod(keepAlive: true)
GoRouter routeur(Ref ref) {
  final routeur = creerRouteur();
  ref.onDispose(routeur.dispose);
  return routeur;
}
