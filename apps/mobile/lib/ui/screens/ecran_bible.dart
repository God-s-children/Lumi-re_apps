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
class EcranBible extends ConsumerStatefulWidget {
  const EcranBible({super.key});

  @override
  ConsumerState<EcranBible> createState() => _EcranBibleState();
}

class _EcranBibleState extends ConsumerState<EcranBible> {
  final _defilement = ScrollController();

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  /// Ouvre [lieu] : la page de lecture feuillette depuis la table, à
  /// l'endroit où elle est.
  void _ouvrir(Lieu lieu) => context.go(
    lieu.adresse,
    extra: DepartTable(_defilement.hasClients ? _defilement.offset : 0),
  );

  void _retour() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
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
            controleur: _defilement,
            onLivre: (id) => _ouvrir(Lieu(id, 1)),
            onReprendre: reprendre == null ? null : () => _ouvrir(reprendre),
            onRetour: _retour,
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
