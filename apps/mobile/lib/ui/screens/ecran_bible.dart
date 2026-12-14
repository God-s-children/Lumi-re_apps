import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../bible/plan_bible.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../providers/bible.dart';
import '../bible/cadre_bible.dart';
import '../bible/table_livres.dart';
import 'ecran_lecture_bible.dart';

/// La Bible ouverte à sa table des livres (route `/bible`).
///
/// La table est au tout début du volume : la tranche dorée est presque
/// entière à droite. Toucher un livre ouvre son premier chapitre en
/// feuilletant jusqu'à lui (voir [EcranLectureBible]).
///
/// La table défile avec le `PrimaryScrollController` de l'écran : les
/// touches du clavier (page suivante, flèches sur le Web) la font défiler
/// sur toutes les plateformes, ordinateur compris.
class EcranBible extends ConsumerWidget {
  const EcranBible({super.key});

  /// Ouvre [lieu] : la page de lecture feuillette depuis la table, à
  /// l'endroit où elle est.
  void _ouvrir(BuildContext context, Lieu lieu) {
    final defilement = PrimaryScrollController.maybeOf(context);
    context.go(
      lieu.adresse,
      extra: DepartTable(
        defilement != null && defilement.positions.length == 1
            ? defilement.offset
            : 0,
      ),
    );
  }

  void _retour(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plan = ref.watch(planBibleProvider);
    final reprendre = ref.watch(derniereLectureProvider);
    return Scaffold(
      backgroundColor: Palette.of(context).surfaceBasse,
      body: CadreBible(
        position: const AlwaysStoppedAnimation(0),
        child: switch (plan) {
          AsyncData(:final value) => TableDesLivres(
            plan: value,
            reprendre: reprendre,
            controleur: PrimaryScrollController.maybeOf(context),
            onLivre: (id) => _ouvrir(context, Lieu(id, 1)),
            onReprendre: reprendre == null
                ? null
                : () => _ouvrir(context, reprendre),
            onRetour: () => _retour(context),
          ),
          // L'erreur remonte à l'écran d'erreur global (LUM-090).
          AsyncError(:final error, :final stackTrace) =>
            Error.throwWithStackTrace(error, stackTrace),
          _ => FondPage(child: Center(child: Text(l10n.bibleChargement))),
        },
      ),
    );
  }
}
