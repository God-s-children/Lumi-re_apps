import 'package:domain/config/parametres.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../providers/apparence.dart';
import '../widgets/largeur_lisible.dart';

/// Introduction en trois pages (route `/intro`, LUM-102) : le principe, la
/// révision, l'absence de compte. Le routeur ne l'ouvre qu'au premier
/// lancement ([IntroVue]).
class EcranIntro extends ConsumerStatefulWidget {
  const EcranIntro({super.key});

  @override
  ConsumerState<EcranIntro> createState() => _EcranIntroState();
}

class _EcranIntroState extends ConsumerState<EcranIntro> {
  static const _nombre = 3;

  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _aller(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _terminer() {
    ref.read(introVueProvider.notifier).marquer();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    final derniere = _index == _nombre - 1;
    return PopScope(
      // Le retour d'Android remonte d'une page ; depuis la première, il
      // passe l'introduction.
      canPop: false,
      onPopInvokedWithResult: (parti, _) {
        // Déjà partie : « Passer » ou « Commencer » ont ouvert l'accueil.
        if (parti) return;
        _index == 0 ? _terminer() : _aller(_index - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: LargeurLisible(
            largeurMax: 560,
            builder: (context, marges) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0) + marges,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    // La place reste prise à la dernière page : le texte ne
                    // saute pas.
                    child: Visibility(
                      visible: !derniere,
                      maintainState: true,
                      maintainAnimation: true,
                      maintainSize: true,
                      child: TextButton(
                        onPressed: _terminer,
                        child: Text(l10n.introPasser),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _index = i),
                    children: [
                      _Page(
                        marges: marges,
                        titre: l10n.introPrincipeTitre,
                        texte: l10n.introPrincipe,
                        illustration: const _VersetATrou(),
                      ),
                      _Page(
                        marges: marges,
                        titre: l10n.introRevisionTitre,
                        texte: l10n.introRevision,
                        illustration: const _Delais(),
                      ),
                      _Page(
                        marges: marges,
                        titre: l10n.introCompteTitre,
                        texte: l10n.introCompte,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24) + marges,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        container: true,
                        liveRegion: true,
                        label: l10n.introEtape(_index + 1, _nombre),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _nombre; i++)
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i == _index
                                      ? palette.lampeTexte
                                      : null,
                                  border: Border.all(
                                    color: i == _index
                                        ? palette.lampeTexte
                                        : palette.contour,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: derniere
                            ? _terminer
                            : () => _aller(_index + 1),
                        child: Text(
                          derniere ? l10n.introCommencer : l10n.introSuivant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Une page : l'illustration, le titre, puis le texte, au milieu de la
/// hauteur ; elle défile quand le texte est agrandi.
class _Page extends StatelessWidget {
  const _Page({
    required this.marges,
    required this.titre,
    required this.texte,
    this.illustration,
  });

  final EdgeInsets marges;
  final String titre;
  final String texte;
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, contraintes) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24) + marges,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: contraintes.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (illustration case final image?) ...[
                image,
                const SizedBox(height: 40),
              ],
              Semantics(
                header: true,
                child: Text(titre, style: textes.headlineMedium),
              ),
              const SizedBox(height: 12),
              Text(texte, style: textes.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le verset de l'accueil, comme une réponse trouvée : « lampe » est posé
/// dans la lumière.
class _VersetATrou extends StatelessWidget {
  const _VersetATrou();

  static const _mot = 'lampe';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    final verset = l10n.accueilVerset;
    final debut = verset.indexOf(_mot);
    final style = StylesLecture.of(context).verset;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: verset.substring(0, debut)),
              TextSpan(
                text: _mot,
                style: TextStyle(
                  backgroundColor: palette.lampeVoile,
                  color: palette.lampeTexte,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(text: verset.substring(debut + _mot.length)),
            ],
          ),
          style: style,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.accueilVersetReference,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: palette.encreDouce),
        ),
      ],
    );
  }
}

/// Les délais de révision, ceux du moteur : 1, 3, 7, 14 et 30 jours.
class _Delais extends StatelessWidget {
  const _Delais();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    final textes = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            for (final jours in leitnerIntervalsDays)
              Text(
                '$jours',
                style: textes.displaySmall?.copyWith(color: palette.lampeTexte),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.introRevisionDelais,
          style: textes.bodyMedium?.copyWith(color: palette.encreDouce),
        ),
      ],
    );
  }
}
