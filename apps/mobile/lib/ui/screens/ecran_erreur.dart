import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/erreur_globale.dart';
import '../../providers/onglet.dart';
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

/// Vrai si [erreur] vient d'un stockage devenu inutilisable : données du
/// site effacées pendant l'usage, base illisible (LUM-113). La base ne
/// revient pas toute seule : il faut recharger la page.
///
/// Reconnue à son texte : sur le Web, l'erreur arrive d'un worker, et Drift
/// ne garde pas toujours son type.
bool stockagePerdu(Object erreur) {
  final code = RegExp(r'SqliteException\((\d+)\)').firstMatch('$erreur');
  if (code == null) return false;
  // Le code principal de SQLite est dans l'octet de poids faible.
  return const {
    10, // SQLITE_IOERR
    11, // SQLITE_CORRUPT
    14, // SQLITE_CANTOPEN
    26, // SQLITE_NOTADB
  }.contains(int.parse(code.group(1)!) & 0xff);
}

/// Écran « Un problème est survenu », affiché à la place de la page courante
/// quand une erreur n'a pas été rattrapée (LUM-090).
class EcranErreur extends ConsumerWidget {
  const EcranErreur({required this.erreur, super.key});

  final Object erreur;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final port = ref.watch(portOngletProvider);
    final recharger = port.plusieursPossibles && stockagePerdu(erreur);
    return Scaffold(
      appBar: barreTitre(context, l10n.erreurTitre),
      body: LargeurLisible(
        builder: (context, marges) => ListView(
          padding: const EdgeInsets.all(16) + marges,
          children: [
            Text(recharger ? l10n.erreurStockageTexte : l10n.erreurTexte),
            const SizedBox(height: 16),
            // Le stockage perdu ne revient pas à l'accueil : il faut
            // recharger.
            if (recharger) ...[
              FilledButton(
                onPressed: port.recharger,
                child: Text(l10n.erreurRecharger),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _signaler(context),
                child: Text(l10n.erreurSignaler),
              ),
            ] else ...[
              FilledButton(
                onPressed: () => _signaler(context),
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
          ],
        ),
      ),
    );
  }

  Future<void> _signaler(BuildContext context) =>
      signaler(context, '${erreur.runtimeType} ($plateforme)');
}
