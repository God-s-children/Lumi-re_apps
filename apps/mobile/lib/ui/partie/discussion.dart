import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../partie/voix.dart';
import '../widgets/largeur_lisible.dart';
import 'bouton_parler.dart';

/// Un message reçu du salon. Il ne vit que dans l'écran ouvert.
typedef MessageSalon = ({String compteId, String nom, String texte});

/// La discussion d'une salle (LUM-153), toujours en bas de l'écran : les
/// derniers messages, puis le champ. Pendant une question, le champ est
/// fermé et dit pourquoi.
class Discussion extends StatelessWidget {
  const Discussion({
    required this.messages,
    required this.moi,
    required this.saisie,
    required this.onEnvoyer,
    this.ouverte = true,
    this.envoi = false,
    this.erreur,
    this.voix,
    super.key,
  });

  final List<MessageSalon> messages;

  /// Le compte de la personne : ses messages portent « Vous ».
  final String moi;

  /// Tenu par l'écran : un texte commencé survit au changement de phase.
  final TextEditingController saisie;
  final VoidCallback onEnvoyer;
  final bool ouverte;

  /// Un message attend sa confirmation.
  final bool envoi;
  final String? erreur;

  /// `null` : pas de voix dans cette salle.
  final VoixPartie? voix;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([voix]),
    builder: (context, _) => _contenu(context),
  );

  Widget _contenu(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final couleurs = Theme.of(context).colorScheme;
    // Pendant une question, la place revient à la question.
    final echelle = MediaQuery.textScalerOf(context);
    final hauteur = echelle.scale(ouverte ? 150 : 56);
    final lignes = [
      for (final m in messages)
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: l10n.discussionAuteur(
                  m.compteId == moi ? l10n.discussionVous : m.nom,
                ),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: m.texte),
            ],
          ),
        ),
      if (erreur != null && ouverte)
        Text(erreur!, style: TextStyle(color: couleurs.error)),
      if (ouverte && voix?.etat == EtatVoix.indisponible)
        Text(l10n.voixIndisponible),
    ];
    return Material(
      color: couleurs.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: LargeurLisible(
          builder: (context, marges) => Padding(
            padding: marges.add(const EdgeInsets.fromLTRB(16, 8, 16, 8)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lignes.isNotEmpty)
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: hauteur),
                      child: ListView.builder(
                        reverse: true,
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: lignes.length,
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          // Le plus récent, en bas, est lu dès son arrivée.
                          child: Semantics(
                            liveRegion: i == 0,
                            child: lignes[lignes.length - 1 - i],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (ouverte)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: saisie,
                          maxLength: longueurMaxMessage,
                          // Sans compteur : il prendrait une ligne de plus.
                          buildCounter: (
                            _, {
                            required currentLength,
                            required isFocused,
                            required maxLength,
                          }) => null,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.send,
                          // Le clavier reste ouvert pour le message suivant.
                          onEditingComplete: onEnvoyer,
                          decoration: InputDecoration(
                            hintText: l10n.discussionChamp,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Texte agrandi : la place va au champ.
                      if (echelle.scale(1) > 1.3)
                        IconButton.filled(
                          tooltip: l10n.discussionEnvoyer,
                          onPressed: envoi ? null : onEnvoyer,
                          icon: const Icon(Icons.send),
                        )
                      else
                        FilledButton(
                          onPressed: envoi ? null : onEnvoyer,
                          child: Text(l10n.discussionEnvoyer),
                        ),
                    ],
                  )
                else
                  Row(
                    children: [
                      if (voix != null)
                        IconButton(
                          tooltip: l10n.voixParler,
                          onPressed: null,
                          icon: const Icon(Icons.mic_off_outlined),
                        ),
                      Expanded(
                        child: TextField(
                          enabled: false,
                          decoration: InputDecoration(
                            hintText: l10n.discussionFermee,
                            hintMaxLines: 3,
                            hintStyle: TextStyle(
                              color: couleurs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (voix case final voix?
                    when ouverte &&
                        !voix.seul &&
                        voix.etat != EtatVoix.indisponible)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: BoutonParler(voix: voix),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [contenu], avec la [discussion] posée dessous. Elle ne prend jamais plus
/// de la moitié de la hauteur, sauf si le clavier ne laisse presque rien.
///
/// La structure reste la même sans [discussion] : sinon [contenu] serait
/// recréé quand le clavier la cache, et la réponse en cours perdue.
Widget avecDiscussion(Widget contenu, Widget? discussion) => LayoutBuilder(
  builder: (context, place) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: contenu),
      ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: math.min(
            place.maxHeight,
            math.max(
              place.maxHeight / 2,
              MediaQuery.textScalerOf(context).scale(90) + 32,
            ),
          ),
        ),
        child: discussion ?? const SizedBox.shrink(),
      ),
    ],
  ),
);
