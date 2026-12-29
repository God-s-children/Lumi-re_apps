import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';

/// Le retour après une réponse (LUM-098, VAL-07) : le statut, la réponse
/// attendue, les mots manquants ou en trop, les versets entiers avec leur
/// référence, puis un encouragement court.
///
/// Le statut se lit **sans les couleurs** : une icône de forme différente
/// (coche ou croix) et un mot, annoncés ensemble aux lecteurs d'écran.
class CarteRetour extends StatelessWidget {
  const CarteRetour({
    required this.result,
    required this.verses,
    required this.reference,
    this.encouragement,
    this.explanation,
    this.answerShown = false,
    this.verdictKey,
    super.key,
  });

  final ValidationResult result;

  /// Les versets de la question, par identifiant.
  final Map<String, Verse> verses;

  /// La référence d'un verset (« Marc 4:39 »).
  final String Function(Verse) reference;

  /// Le message d'encouragement, s'il y en a un (banque relue).
  final String? encouragement;

  /// Explication de la banque préparée, montrée après la réponse.
  final String? explanation;

  /// Vrai quand l'écran montre déjà la bonne réponse telle quelle : la
  /// case verte d'un choix ou d'un vrai/faux, l'ordre remis par
  /// l'utilisateur. Après une réponse juste, « Réponse attendue » ne ferait
  /// alors que la répéter. Après une saisie, elle reste : une faute de
  /// frappe tolérée y montre la forme exacte.
  final bool answerShown;

  /// Repère le verdict, pour y placer le curseur du lecteur d'écran.
  final Key? verdictKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final juste = result.status == AnswerStatus.correct;
    final reussite = CouleursReponse.of(context);
    final couleur = juste ? reussite.texte : theme.colorScheme.onErrorContainer;
    final statut = juste ? l10n.questionJuste : l10n.questionFausse;
    return Card(
      // Chaque texte à part : fusionnés par la carte, ils se liraient avant
      // « Juste ! » ou « Ce n'est pas la bonne réponse. ».
      semanticContainer: false,
      // Vert pour une bonne réponse, comme la case de la bonne réponse : la
      // couleur de la marque est celle d'une réponse sélectionnée.
      color: juste ? reussite.fond : theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Annoncé dès qu'il apparaît sur le Web ; sur Android, le curseur y
            // est placé (`VueQuestion._lireDepuis`), et il serait lu deux fois.
            Semantics(
              key: verdictKey,
              container: true,
              liveRegion: kIsWeb,
              header: true,
              label: statut,
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    Icon(
                      juste ? Icons.check_circle : Icons.cancel,
                      color: couleur,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        statut,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: couleur,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (!juste || !answerShown)
              Text(l10n.questionReponseAttendue(result.expectedAnswer)),
            if (result.missingWords.isNotEmpty)
              Text(l10n.questionMotsManquants(result.missingWords.join(', '))),
            if (result.extraWords.isNotEmpty)
              Text(l10n.questionMotsEnTrop(result.extraWords.join(', '))),
            const SizedBox(height: 12),
            for (final id in result.referenceVerseIds)
              if (verses[id] case final v?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${reference(v)}  ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: v.text,
                          style: const TextStyle(
                            fontFamily: policeLecture,
                            fontSize: 17,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (explanation case final texte? when texte.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(texte),
            ],
            if (encouragement case final message?) ...[
              const SizedBox(height: 8),
              Text(
                message,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontFamily: policeLecture,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
