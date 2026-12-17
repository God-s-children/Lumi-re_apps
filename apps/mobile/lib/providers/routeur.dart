import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/livres_provisoires.dart';
import '../preferences/preferences.dart';

import '../ui/screens/ecran_a_propos.dart';
import '../ui/screens/ecran_accueil.dart';
import '../ui/screens/ecran_intro.dart';
import '../ui/screens/ecran_introuvable.dart';
import '../ui/screens/ecran_livre.dart';
import '../ui/screens/ecran_livres.dart';
import '../ui/screens/ecran_compte_branche.dart';
import '../ui/screens/ecran_parametres.dart';
import '../ui/screens/ecran_partie.dart';
import '../ui/screens/ecran_serie.dart';
import '../ui/screens/ecran_supprimer_compte.dart';

part 'routeur.g.dart';

/// Les adresses de l'application (LUM-090, CLI-02).
///
/// Les routes sont imbriquées sous `/` : sur Android, le bouton « retour »
/// remonte d'un niveau (série → livre → accueil). Sur le Web, `context.go`
/// met à jour l'adresse, et le bouton « précédent » du navigateur suit
/// l'historique.
GoRouter creerRouteur({
  String adresseInitiale = '/',
  Listenable? rafraichir,
  String? Function(String chemin)? redirection,
}) => GoRouter(
  initialLocation: adresseInitiale,
  refreshListenable: rafraichir,
  redirect: redirection == null
      ? null
      : (context, state) => redirection(state.uri.path),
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
          path: 'partie',
          builder: (context, state) => const EcranPartie(),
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
          path: 'parametres',
          builder: (context, state) => const EcranParametres(),
          routes: [
            GoRoute(
              path: 'compte',
              builder: (context, state) => const EcranCompteBranche(),
            ),
          ],
        ),
        GoRoute(
          path: 'confidentialite',
          builder: (context, state) => const EcranAPropos(),
        ),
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

/// Le routeur de l'application, gardé en vie pour toute sa durée.
@Riverpod(keepAlive: true)
GoRouter routeur(Ref ref) {
  final signal = ValueNotifier(0);
  ref.onDispose(signal.dispose);
  ref.listen(preferencesProvider, (_, _) => signal.value++);
  final routeur = creerRouteur(
    rafraichir: signal,
    redirection: (chemin) {
      final prefs = ref.read(preferencesProvider);
      return redirectionIntro(
        charge: prefs != null,
        introVue: prefs?.introVue ?? false,
        chemin: chemin,
      );
    },
  );
  ref.onDispose(routeur.dispose);
  return routeur;
}
