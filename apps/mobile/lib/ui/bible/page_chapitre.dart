import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../bible/plan_bible.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../providers/bible.dart';
import '../../video/videos_bible.dart';
import '../video/fenetre_video.dart';
import 'cadre_bible.dart';
import 'en_tete_courant.dart';

/// Une page de la Bible : un chapitre, tel quel dans la Segond 1910 du
/// corpus.
///
/// En haut, l'en-tête courant (le livre et le chapitre) ; au premier
/// chapitre d'un livre, sa page de titre ; puis le numéro du chapitre en
/// grande lettrine, et chaque verset à la ligne, son numéro en petit et
/// en couleur, comme dans les éditions imprimées de la Segond.
class PageChapitre extends ConsumerWidget {
  const PageChapitre({
    required this.lieu,
    required this.plan,
    this.onTable,
    this.onChapitres,
    this.onAller,
    this.primaire = false,
    super.key,
  });

  final Lieu lieu;
  final PlanBible plan;

  /// Vrai pour la page posée, que l'on lit : son défilement est celui de
  /// l'écran (`PrimaryScrollController`), si bien que les touches du
  /// clavier (page suivante, flèches sur le Web, espace) le font défiler
  /// sur toutes les plateformes. Faux pour une page qui tourne : une seule
  /// page à la fois peut tenir ce rôle.
  final bool primaire;

  /// Revient à la table des livres.
  final VoidCallback? onTable;

  /// Ouvre le choix du chapitre.
  final VoidCallback? onChapitres;

  /// Va au chapitre précédent ou suivant.
  final ValueChanged<Lieu>? onAller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final livre = plan.livre(lieu.idLivre)!;
    final versets = ref.watch(
      chapitreBibleProvider(lieu.idLivre, lieu.chapitre),
    );
    return FondPage(
      child: Column(
        children: [
          EnTeteCourant(
            titre: l10n.bibleReference(livre.nom, lieu.chapitre),
            onRetour: onTable ?? () {},
            tooltipRetour: l10n.bibleTableTitre,
            onTitre: onChapitres,
            tooltipTitre: l10n.bibleChoisirChapitre,
            action: IconButton(
              tooltip: l10n.videoVoir,
              icon: const Icon(Icons.smart_display_outlined),
              color: Palette.of(context).encre,
              onPressed: () => ouvrirVideo(
                context,
                videosDesLivres[lieu.idLivre]!,
                chapitre: lieu.chapitre,
              ),
            ),
          ),
          Expanded(
            child: switch (versets) {
              AsyncData(:final value) => _Texte(
                lieu: lieu,
                livre: livre,
                versets: value,
                precedent: plan.precedent(lieu),
                suivant: plan.suivant(lieu),
                plan: plan,
                onAller: onAller,
                primaire: primaire,
              ),
              // L'erreur remonte à l'écran d'erreur global (LUM-090).
              AsyncError(:final error, :final stackTrace) =>
                Error.throwWithStackTrace(error, stackTrace),
              _ => const SizedBox.expand(),
            },
          ),
        ],
      ),
    );
  }
}

class _Texte extends StatelessWidget {
  const _Texte({
    required this.lieu,
    required this.livre,
    required this.versets,
    required this.precedent,
    required this.suivant,
    required this.plan,
    required this.onAller,
    required this.primaire,
  });

  final Lieu lieu;
  final LivrePlan livre;
  final List<Verse> versets;
  final Lieu? precedent;
  final Lieu? suivant;
  final PlanBible plan;
  final ValueChanged<Lieu>? onAller;
  final bool primaire;

  @override
  Widget build(BuildContext context) {
    final titre = lieu.chapitre == 1;
    // Le titre, la lettrine (avec le premier verset), les autres versets,
    // puis la fin du chapitre.
    final debut = titre ? 2 : 1;
    final nombre = debut + math.max<int>(0, versets.length - 1) + 1;
    return LayoutBuilder(
      builder: (context, contraintes) {
        final marges = margesPage(contraintes.maxWidth);
        return ListView.builder(
          primary: primaire,
          padding: marges.copyWith(
            top: 20,
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
          ),
          itemCount: nombre,
          itemBuilder: (context, i) {
            if (titre && i == 0) return _PageDeTitre(livre.livre.longName);
            if (i == debut - 1) {
              return _Lettrine(
                chapitre: lieu.chapitre,
                premier: versets.firstOrNull,
              );
            }
            if (i == nombre - 1) {
              return _FinDeChapitre(
                precedent: precedent,
                suivant: suivant,
                plan: plan,
                onAller: onAller,
              );
            }
            return _Verset(versets[i - debut + 1]);
          },
        );
      },
    );
  }
}

/// Le style des versets : Literata, un peu plus petit que le verset d'une
/// question, pour la lecture suivie. Complet (fusionné avec le style par
/// défaut) : la lettrine mesure le texte avec exactement ce style.
TextStyle _styleVerset(BuildContext context) => DefaultTextStyle.of(context)
    .style
    .merge(
      StylesLecture.of(context).verset.copyWith(fontSize: 19, height: 1.6),
    );

class _Verset extends StatelessWidget {
  const _Verset(this.verset);

  final Verse verset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        label: '${l10n.bibleVerset(verset.number)}, ${verset.text}',
        excludeSemantics: true,
        child: Text.rich(
          TextSpan(
            children: [
              // Le numéro en exposant : posé en haut de la ligne.
              WidgetSpan(
                alignment: PlaceholderAlignment.top,
                child: Padding(
                  padding: const EdgeInsets.only(right: 5, top: 2),
                  // Le texte qui l'entoure l'agrandit déjà avec lui.
                  child: Text(
                    '${verset.number}',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: policeInterface,
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: palette.lampeTexte,
                    ),
                  ),
                ),
              ),
              TextSpan(text: verset.text),
            ],
          ),
          style: _styleVerset(context),
        ),
      ),
    );
  }
}

/// La page de titre d'un livre, au début de son premier chapitre : son
/// nom long en capitales, entre deux fleurons.
class _PageDeTitre extends StatelessWidget {
  const _PageDeTitre(this.nom);

  final String nom;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 28),
      child: Column(
        children: [
          const Fleuron(largeur: 160),
          const SizedBox(height: 18),
          Semantics(
            header: true,
            child: Text(
              nom.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: policeLecture,
                fontSize: 26,
                height: 1.3,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.6,
                color: palette.encre,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Fleuron(largeur: 160),
        ],
      ),
    );
  }
}

/// Le numéro du chapitre en lettrine : un grand chiffre sur la hauteur de
/// deux lignes, que le premier verset contourne.
///
/// Le premier verset est mesuré à la largeur qui reste à côté du chiffre :
/// ses deux premières lignes s'y placent, la suite reprend toute la
/// largeur. Si le chiffre prendrait plus de la moitié de la colonne (un
/// texte très agrandi), il se met seul sur sa ligne.
class _Lettrine extends StatelessWidget {
  const _Lettrine({required this.chapitre, required this.premier});

  final int chapitre;
  final Verse? premier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    final style = _styleVerset(context);
    final echelle = MediaQuery.textScalerOf(context);
    final corps = echelle.scale(style.fontSize!);
    final interligne = corps * style.height!;
    // Le chiffre descend du haut des lettres de la première ligne jusqu'à
    // la ligne de base de la deuxième.
    final taille = (interligne + corps * .7) / .7;
    final styleChiffre = style.copyWith(
      fontSize: taille,
      height: 1,
      fontWeight: FontWeight.w500,
      color: palette.lampeTexte,
    );
    final texte = premier?.text ?? '';
    final semantique = [
      l10n.bibleChapitre(chapitre),
      if (premier != null) '${l10n.bibleVerset(1)}, $texte',
    ].join('. ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        label: semantique,
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, contraintes) {
            final largeur = contraintes.maxWidth;
            final chiffre = TextPainter(
              text: TextSpan(text: '$chapitre', style: styleChiffre),
              textDirection: TextDirection.ltr,
            )..layout();
            const ecart = 10.0;
            final reste = largeur - chiffre.width - ecart;
            final grand = Text(
              '$chapitre',
              style: styleChiffre,
              textScaler: TextScaler.noScaling,
            );
            if (reste < largeur / 2 ||
                texte.isEmpty ||
                _motLePlusLarge(texte, style, echelle) > reste) {
              chiffre.dispose();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  grand,
                  const SizedBox(height: 8),
                  if (texte.isNotEmpty) Text(texte, style: style),
                ],
              );
            }
            final mesure = TextPainter(
              text: TextSpan(text: texte, style: style),
              textDirection: TextDirection.ltr,
              textScaler: echelle,
            )..layout(maxWidth: reste);
            final lignes = mesure.computeLineMetrics();
            var aCote = texte;
            var dessous = '';
            if (lignes.length > 2) {
              final position = mesure.getPositionForOffset(
                Offset(0, lignes[1].baseline - lignes[1].ascent / 2),
              );
              final fin = mesure.getLineBoundary(position).end;
              aCote = texte.substring(0, fin).trimRight();
              dessous = texte.substring(fin).trimLeft();
            }
            // La ligne de base du chiffre sur celle de la deuxième ligne.
            final premiereBase = lignes.isEmpty
                ? interligne
                : lignes.first.baseline;
            final baseChiffre = chiffre.computeDistanceToActualBaseline(
              TextBaseline.alphabetic,
            );
            final hautChiffre = premiereBase + interligne - baseChiffre;
            final hauteurTexte = lignes.take(2).length * interligne;
            final basChiffre = premiereBase + interligne;
            final largeurChiffre = chiffre.width;
            chiffre.dispose();
            mesure.dispose();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    bottom: math.max(0, basChiffre - hauteurTexte + 4),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: largeurChiffre + ecart),
                        child: Text(aCote, style: style),
                      ),
                      Positioned(left: 0, top: hautChiffre, child: grand),
                    ],
                  ),
                ),
                if (dessous.isNotEmpty) Text(dessous, style: style),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// La largeur du mot le plus long de [texte] : s'il ne tient pas à côté de
/// la lettrine, il serait coupé en deux.
double _motLePlusLarge(String texte, TextStyle style, TextScaler echelle) {
  final mots = texte.split(RegExp(r'\s+'));
  final long = mots.reduce((a, b) => b.length > a.length ? b : a);
  final mesure = TextPainter(
    text: TextSpan(text: long, style: style),
    textDirection: TextDirection.ltr,
    textScaler: echelle,
  )..layout();
  final largeur = mesure.width;
  mesure.dispose();
  return largeur;
}

/// La fin du chapitre : un fleuron, puis le chapitre précédent et le
/// suivant.
class _FinDeChapitre extends StatelessWidget {
  const _FinDeChapitre({
    required this.precedent,
    required this.suivant,
    required this.plan,
    required this.onAller,
  });

  final Lieu? precedent;
  final Lieu? suivant;
  final PlanBible plan;
  final ValueChanged<Lieu>? onAller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String reference(Lieu l) =>
        l10n.bibleReference(plan.livre(l.idLivre)!.nom, l.chapitre);
    final precedent = this.precedent;
    final suivant = this.suivant;
    final boutonPrecedent = precedent == null
        ? null
        : Tooltip(
            message: l10n.bibleChapitrePrecedent(reference(precedent)),
            child: OutlinedButton.icon(
              onPressed: () => onAller?.call(precedent),
              icon: const Icon(Icons.chevron_left),
              label: Text(reference(precedent), textAlign: TextAlign.center),
            ),
          );
    final boutonSuivant = suivant == null
        ? null
        : Tooltip(
            message: l10n.bibleChapitreSuivant(reference(suivant)),
            child: FilledButton.icon(
              onPressed: () => onAller?.call(suivant),
              icon: const Icon(Icons.chevron_right),
              iconAlignment: IconAlignment.end,
              label: Text(reference(suivant), textAlign: TextAlign.center),
            ),
          );
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Fleuron(largeur: 80)),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, contraintes) {
              final etroit =
                  contraintes.maxWidth <
                  MediaQuery.textScalerOf(context).scale(440);
              if (etroit) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ?boutonSuivant,
                    if (boutonSuivant != null && boutonPrecedent != null)
                      const SizedBox(height: 12),
                    ?boutonPrecedent,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: boutonPrecedent,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: boutonSuivant,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
