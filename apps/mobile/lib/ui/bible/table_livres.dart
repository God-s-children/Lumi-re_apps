import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../bible/plan_bible.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../video/videos_bible.dart';
import '../video/fenetre_video.dart';
import 'cadre_bible.dart';
import 'en_tete_courant.dart';

/// La table des livres, comme au début d'une Bible imprimée : le titre,
/// puis l'Ancien et le Nouveau Testament, chaque livre avec, au bout d'une
/// ligne de points, son nombre de chapitres.
///
/// Elle sert aussi de première feuille quand on ouvre un livre : la page
/// qui tourne est alors cette table, au même endroit ([controleur]).
class TableDesLivres extends StatelessWidget {
  const TableDesLivres({
    required this.plan,
    this.reprendre,
    this.controleur,
    this.onLivre,
    this.onReprendre,
    this.onRetour,
    super.key,
  });

  final PlanBible plan;

  /// Le dernier chapitre lu, à reprendre.
  final Lieu? reprendre;

  final ScrollController? controleur;
  final ValueChanged<String>? onLivre;
  final VoidCallback? onReprendre;
  final VoidCallback? onRetour;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    final reprendre = this.reprendre;
    final livreRepris = reprendre != null && plan.contient(reprendre)
        ? plan.livre(reprendre.idLivre)
        : null;
    List<LivrePlan> du(Testament t) => [
      for (final l in plan.livres)
        if (l.livre.testament == t) l,
    ];
    return FondPage(
      child: Column(
        children: [
          EnTeteCourant(
            titre: l10n.bibleTableTitre,
            onRetour: onRetour ?? () {},
            tooltipRetour: l10n.accueilTitre,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, contraintes) => ListView(
                controller: controleur,
                padding: margesPage(contraintes.maxWidth).copyWith(
                  top: 28,
                  bottom: 32 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Text(
                    l10n.bibleTitre.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: policeLecture,
                      fontSize: 30,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 3,
                      color: palette.encre,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.bibleVersion,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: policeLecture,
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: palette.encreDouce,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Center(child: Fleuron(largeur: 160)),
                  const SizedBox(height: 12),
                  _BoutonVideo(l10n.videoBible, videoBible),
                  const SizedBox(height: 12),
                  if (livreRepris != null) ...[
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: onReprendre,
                        icon: const Icon(Icons.bookmark_outline),
                        label: Text(
                          l10n.bibleReprendre(
                            livreRepris.nom,
                            reprendre!.chapitre,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                  for (final (testament, titre, titreVideo, videos) in [
                    (
                      Testament.oldTestament,
                      l10n.bibleAncienTestament,
                      l10n.videoAncienTestament,
                      videoAncienTestament,
                    ),
                    (
                      Testament.newTestament,
                      l10n.bibleNouveauTestament,
                      l10n.videoNouveauTestament,
                      videoNouveauTestament,
                    ),
                  ])
                    if (du(testament) case final livres when livres.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _TitreTestament(titre),
                            _BoutonVideo(titreVideo, videos),
                            _Colonnes(livres: livres, onLivre: onLivre),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoutonVideo extends StatelessWidget {
  const _BoutonVideo(this.titre, this.videos);

  final String titre;
  final List<VideoBible> videos;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton.icon(
      onPressed: () => ouvrirVideo(context, videos),
      icon: const Icon(Icons.smart_display_outlined),
      label: Text(titre, textAlign: TextAlign.center),
    ),
  );
}

class _TitreTestament extends StatelessWidget {
  const _TitreTestament(this.titre);

  final String titre;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    Widget filet() =>
        Expanded(child: Container(height: 1, color: palette.trait));
    return Semantics(
      header: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          filet(),
          Flexible(
            flex: 10,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                titre.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: policeLecture,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: palette.lampeTexte,
                ),
              ),
            ),
          ),
          filet(),
        ],
      ),
    );
  }
}

/// Les livres d'un Testament, sur deux colonnes quand la page est assez
/// large : la première se lit en entier avant la seconde, comme sur le
/// papier (et pour un lecteur d'écran).
class _Colonnes extends StatelessWidget {
  const _Colonnes({required this.livres, required this.onLivre});

  final List<LivrePlan> livres;
  final ValueChanged<String>? onLivre;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) {
      final deux =
          contraintes.maxWidth >= MediaQuery.textScalerOf(context).scale(500);
      // Chaque colonne est un groupe : sinon Tab et le lecteur d'écran vont
      // d'une colonne à l'autre, ligne par ligne.
      Widget colonne(Iterable<LivrePlan> l) => FocusTraversalGroup(
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final livre in l)
                _LigneLivre(livre: livre, onTap: () => onLivre?.call(livre.id)),
            ],
          ),
        ),
      );
      if (!deux) return colonne(livres);
      final moitie = (livres.length + 1) ~/ 2;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: colonne(livres.take(moitie))),
          const SizedBox(width: 28),
          Expanded(child: colonne(livres.skip(moitie))),
        ],
      );
    },
  );
}

class _LigneLivre extends StatelessWidget {
  const _LigneLivre({required this.livre, required this.onTap});

  final LivrePlan livre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    return Semantics(
      container: true,
      button: true,
      label: l10n.bibleLivreSemantique(livre.nom, livre.nombreChapitres),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        // Le contenu seul est caché : cacher le bouton entier tairait aussi
        // le focus du clavier.
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: LayoutBuilder(
                builder: (context, contraintes) {
                  final styleNom = DefaultTextStyle.of(context).style.merge(
                    TextStyle(
                      fontFamily: policeLecture,
                      fontSize: 18,
                      height: 1.3,
                      color: palette.encre,
                    ),
                  );
                  final nom = Text(livre.nom, style: styleNom);
                  final nombre = Text(
                    '${livre.nombreChapitres}',
                    style: TextStyle(
                      fontFamily: policeLecture,
                      fontSize: 16,
                      color: palette.encreDouce,
                      fontFeatures: const [FontFeature.oldstyleFigures()],
                    ),
                  );
                  // La ligne de points quand le nom tient sur une ligne ;
                  // sinon (un texte très agrandi), le nom passe à la ligne
                  // sans couper ses mots.
                  final echelle = MediaQuery.textScalerOf(context);
                  final mesure = TextPainter(
                    text: TextSpan(text: livre.nom, style: styleNom),
                    textDirection: TextDirection.ltr,
                    textScaler: echelle,
                  )..layout();
                  final tient =
                      mesure.width + echelle.scale(56) <= contraintes.maxWidth;
                  mesure.dispose();
                  return Row(
                    children: [
                      if (tient) ...[
                        nom,
                        const Expanded(child: _Points()),
                      ] else ...[
                        Expanded(child: nom),
                        const SizedBox(width: 12),
                      ],
                      nombre,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La ligne de points qui mène du nom du livre à son nombre de chapitres.
class _Points extends StatelessWidget {
  const _Points();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: SizedBox(
      height: 10,
      child: CustomPaint(painter: _PeintrePoints(Palette.of(context).contour)),
    ),
  );
}

class _PeintrePoints extends CustomPainter {
  _PeintrePoints(this.couleur);

  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final pinceau = Paint()..color = couleur.withValues(alpha: .55);
    for (var x = size.width - 2; x > 1; x -= 6) {
      canvas.drawCircle(Offset(x, size.height - 2), .9, pinceau);
    }
  }

  @override
  bool shouldRepaint(_PeintrePoints ancien) => ancien.couleur != couleur;
}
