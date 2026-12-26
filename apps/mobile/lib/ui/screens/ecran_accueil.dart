import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../accueil/scene_accueil.dart';
import '../widgets/acces_revision.dart';
import '../widgets/bandeau_reconnexion.dart';
import '../widgets/bandeau_stockage.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/message_retour.dart';

/// Écran d'accueil (route `/`) : la scène de la Bible ouverte au soleil
/// couchant, sur tout l'écran ; par-dessus, le nom de l'application et le
/// verset qui le lui donne (Psaumes 119:105), puis les actions.
///
/// - « Lire la Bible » : la caméra plonge dans la page de droite, puis la
///   lecture s'ouvre (`/bible`) sur le même papier. Au retour, elle en
///   ressort.
/// - « Faire un quiz » : le choix du livre (`/livres`). Des versets à revoir : la
///   révision passe devant ([AccesRevision]).
/// - Après une semaine sans jouer, un mot de bienvenue ([MessageRetour]).
/// - Les paramètres (le thème jour ou nuit) sont en haut à droite.
///
/// Le texte se pose sur les parties calmes de la photo (le ciel en haut, la
/// pierre ou le papier en bas), adoucies par un voile de la couleur du
/// fond : pas de cadre.
class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  /// Durée du plongeon dans la page.
  static const dureeVoyage = Duration(milliseconds: 1300);

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil>
    with SingleTickerProviderStateMixin {
  late final AnimationController _voyage = AnimationController(
    vsync: this,
    duration: EcranAccueil.dureeVoyage,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // De retour sur l'accueil après la lecture : on ressort de la page.
    final courante = ModalRoute.of(context)?.isCurrent ?? true;
    if (!courante && _voyage.status == AnimationStatus.forward) {
      // Une autre page s'est ouverte pendant le plongeon : il s'arrête là
      // (caché, il reprendrait au retour et ouvrirait la lecture).
      _voyage.stop();
      return;
    }
    if (courante && _voyage.value > 0 && !_voyage.isAnimating) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _voyage.value = 0;
      } else {
        _voyage.reverse();
      }
    }
  }

  /// Le plongeon est en cours (ou fini) : l'accueil ne répond plus.
  bool get _enVoyage =>
      _voyage.status == AnimationStatus.forward ||
      _voyage.status == AnimationStatus.completed;

  Future<void> _lireLaBible() async {
    if (_enVoyage) return;
    if (!MediaQuery.disableAnimationsOf(context)) {
      // Pendant qu'on ressort de la page, on y replonge d'où l'on est.
      await _voyage.forward().orCancel.catchError((_) {});
    }
    if (!mounted) return;
    // Pendant le plongeon, une autre adresse a pu s'ouvrir (le clavier, le
    // navigateur) : on ne la remplace pas. Au retour, on ressortira.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    context.go('/bible');
  }

  @override
  void dispose() {
    _voyage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = Palette.of(context);
    final taille = MediaQuery.sizeOf(context);
    final portrait = taille.width < taille.height;
    final large = taille.width >= 600;

    // Un halo de la couleur du fond autour des lettres : elles restent
    // nettes sur la photo, sans cadre.
    // Le premier, serré, garde les petites lettres (la référence) lisibles
    // même devant le soleil.
    final halo = [
      Shadow(color: palette.fond.withValues(alpha: 0.85), blurRadius: 5),
      Shadow(color: palette.fond.withValues(alpha: 0.9), blurRadius: 14),
      Shadow(color: palette.fond.withValues(alpha: 0.6), blurRadius: 28),
    ];

    final lire = FilledButton.icon(
      onPressed: _lireLaBible,
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(l10n.accueilLireBible),
    );
    final choisir = OutlinedButton.icon(
      onPressed: () => context.go('/livres'),
      icon: const Icon(Icons.lightbulb_outline),
      style: OutlinedButton.styleFrom(
        backgroundColor: palette.fond.withValues(alpha: 0.72),
      ),
      label: Text(l10n.accueilCommencer),
    );

    final enTete = Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.nomApplication,
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall?.copyWith(
              fontSize: large ? 64 : 48,
              height: 1.05,
              letterSpacing: -0.5,
              shadows: halo,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.accueilVerset,
          textAlign: TextAlign.center,
          style: StylesLecture.of(context).verset
              .copyWith(fontStyle: FontStyle.italic, shadows: halo),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.accueilVersetReference,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: palette.encre,
            shadows: halo,
          ),
        ),
      ],
    );

    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MessageRetour(),
        const BandeauReconnexion(),
        const AccesRevision(),
        if (large)
          Row(
            children: [
              Expanded(child: lire),
              const SizedBox(width: 16),
              Expanded(child: choisir),
            ],
          )
        else ...[
          lire,
          const SizedBox(height: 12),
          choisir,
        ],
        const SizedBox(height: 16),
        const BandeauStockage(),
      ],
    );

    return Scaffold(
      backgroundColor: palette.fond,
      body: SceneAccueil(
        voyage: _voyage,
        child: AnimatedBuilder(
          animation: _voyage,
          // Pendant le voyage, le texte s'efface : seule la page reste.
          // Les boutons ne répondent plus : un autre choix, pendant le
          // plongeon, serait aussitôt remplacé par la lecture.
          builder: (context, contenu) => IgnorePointer(
            ignoring: _enVoyage,
            child: Opacity(
              opacity: (1 - _voyage.value * 2.5).clamp(0.0, 1.0),
              child: contenu,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Les voiles : un peu de papier en haut, sous le titre, et en
              // bas, sous les boutons.
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: portrait
                          ? const [0, 0.3, 0.55, 0.72]
                          : const [0, 0.32, 0.62, 1],
                      colors: [
                        palette.fond.withValues(alpha: 0.7),
                        palette.fond.withValues(alpha: 0),
                        palette.fond.withValues(alpha: 0),
                        palette.fond.withValues(alpha: portrait ? 0.9 : 0.8),
                      ],
                    ),
                  ),
                ),
              ),
              LargeurLisible(
                builder: (context, marges) => LayoutBuilder(
                  builder: (context, contraintes) {
                    final hautBas = MediaQuery.paddingOf(context);
                    return SingleChildScrollView(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24) +
                          marges +
                          EdgeInsets.only(
                            top: hautBas.top + 56,
                            bottom: hautBas.bottom + 24,
                          ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              (contraintes.maxHeight - hautBas.vertical - 80)
                                  .clamp(0.0, double.infinity),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            enTete,
                            Padding(
                              padding: const EdgeInsets.only(top: 32),
                              child: actions,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Les paramètres : le thème jour ou nuit.
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4, right: 8),
                    child: IconButton(
                      tooltip: l10n.parametresTitre,
                      icon: const Icon(Icons.tune),
                      color: palette.encre,
                      onPressed: () => context.go('/parametres'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
