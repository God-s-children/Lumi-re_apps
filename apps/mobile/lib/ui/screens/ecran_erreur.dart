import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/erreur_globale.dart';
import '../../providers/routeur.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/titre_barre.dart';

/// Destinataire du courriel « Signaler ».
///
/// Vide tant que l'adresse de contact n'est pas choisie (nom de domaine,
/// LUM-108) : l'application de courriel s'ouvre alors sans destinataire.
const String adresseSignalement = '';

/// Lien `mailto:` prérempli (Q1). Le corps ne contient que le type de
/// l'erreur et la plateforme, jamais de donnée personnelle.
Uri lienSignalement({required String sujet, required String corps}) => Uri(
  scheme: 'mailto',
  path: adresseSignalement,
  // Uri(queryParameters: …) coderait les espaces en « + », que certaines
  // applications de courriel affichent tels quels.
  query:
      'subject=${Uri.encodeComponent(sujet)}'
      '&body=${Uri.encodeComponent(corps)}',
);

/// La plateforme, pour les informations techniques d'un signalement.
String get plateforme => kIsWeb ? 'web' : defaultTargetPlatform.name;

/// Ouvre un courriel de signalement, avec [details] sous le message ; le
/// dit si aucune application de courriel ne répond.
Future<void> signaler(BuildContext context, String details) async {
  final l10n = AppLocalizations.of(context);
  final messager = ScaffoldMessenger.maybeOf(context);
  final ouvert = await launchUrl(
    lienSignalement(
      sujet: l10n.erreurCourrielSujet,
      corps: l10n.erreurCourrielCorps(details),
    ),
  );
  if (!ouvert) {
    messager?.showSnackBar(
      SnackBar(content: Text(l10n.erreurCourrielImpossible)),
    );
  }
}

/// Écran « Un problème est survenu », affiché à la place de la page courante
/// quand une erreur n'a pas été rattrapée (LUM-090).
class EcranErreur extends ConsumerWidget {
  const EcranErreur({required this.erreur, super.key});

  final Object erreur;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: TitreBarre(l10n.erreurTitre)),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: const EdgeInsets.all(16) + marges,
          children: [
            Text(l10n.erreurTexte),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  signaler(context, '${erreur.runtimeType} ($plateforme)'),
              child: Text(l10n.erreurSignaler),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                ref.read(erreurGlobaleProvider.notifier).effacer();
                ref.read(routeurProvider).go('/');
              },
              child: Text(l10n.retourAccueil),
            ),
          ],
        ),
      ),
    );
  }
}
