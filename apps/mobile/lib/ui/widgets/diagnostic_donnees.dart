import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/couche_donnees.dart';

/// Vrai sur le Web, en mode debug ou dans une version compilée avec
/// `--dart-define=LUMIERE_DIAGNOSTIC=true` (pour tester une version Web
/// optimisée). Jamais dans l'application publiée.
const bool diagnosticActif =
    kIsWeb && (kDebugMode || bool.fromEnvironment('LUMIERE_DIAGNOSTIC'));

/// Diagnostic de la couche de données, dans les paramètres (LUM-092) :
/// stockage choisi par Drift (OPFS ou IndexedDB sur le Web), stockage
/// persistant, taille du journal.
///
/// Avec `?diagnostic=ajouter` dans l'adresse, un événement de test est
/// ajouté au journal à l'ouverture : on vérifie ainsi qu'il survit à un
/// rechargement de la page.
class DiagnosticDonnees extends ConsumerStatefulWidget {
  const DiagnosticDonnees({super.key});

  @override
  ConsumerState<DiagnosticDonnees> createState() => _DiagnosticDonneesState();
}

class _DiagnosticDonneesState extends ConsumerState<DiagnosticDonnees> {
  Future<int>? _taille;
  Future<(String, String)>? _corpus;

  /// La version du corpus et un verset lu dans la base : la preuve que le
  /// corpus se charge (critère de LUM-008).
  Future<(String, String)> _lireCorpus() async {
    final donnees = await ref.read(coucheDonneesProvider.future);
    final version = (await donnees.corpus.manifest()).corpusVersion;
    final livre = await donnees.corpus.book('Mark');
    final verset = await donnees.corpus.verse('Mark.4.39');
    return (
      version,
      livre == null || verset == null
          ? '?'
          : '${livre.shortName} ${verset.chapter}:${verset.number} '
                '« ${verset.text} »',
    );
  }

  Future<int> _mesurer(BuildContext context) async {
    // L'adresse est lue avant toute attente.
    final ajouter =
        GoRouterState.of(context).uri.queryParameters['diagnostic'] ==
        'ajouter';
    final donnees = await ref.read(coucheDonneesProvider.future);
    if (ajouter) {
      await donnees.events.append(
        JournalEvent.encouragementShown(
          eventId: newEventId(),
          profileId: 'diagnostic',
          deviceId: 'diagnostic',
          occurredAt: DateTime.now().toUtc(),
          corpusVersion: 'diagnostic',
          generatorVersion: 'diagnostic',
          messageId: 'diagnostic',
          trigger: EncouragementTrigger.questionCorrect,
        ),
      );
    }
    return (await donnees.events.all()).length;
  }

  @override
  Widget build(BuildContext context) {
    if (!diagnosticActif) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final donnees = ref.watch(coucheDonneesProvider).value;
    if (donnees == null) return const SizedBox.shrink();
    _taille ??= _mesurer(context);
    _corpus ??= _lireCorpus();
    final persistant = switch (donnees.persistentStorage) {
      true => l10n.oui,
      false => l10n.non,
      null => l10n.inconnu,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.diagnosticTitre,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(l10n.diagnosticStockage(donnees.storage)),
            Text(l10n.diagnosticPersistant(persistant)),
            FutureBuilder<(String, String)>(
              future: _corpus,
              builder: (context, c) => Text(
                c.hasData ? l10n.diagnosticCorpus(c.data!.$1, c.data!.$2) : '…',
              ),
            ),
            FutureBuilder<int>(
              future: _taille,
              builder: (context, n) =>
                  Text(l10n.diagnosticJournal(n.data ?? 0)),
            ),
          ],
        ),
      ),
    );
  }
}
