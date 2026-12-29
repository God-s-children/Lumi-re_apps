import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/livre.dart';
import '../../video/videos_bible.dart';
import '../livre/vue_livre.dart';
import '../video/fenetre_video.dart';
import '../widgets/titre_barre.dart';

/// Écran d'un livre (route `/livre/:id`, LUM-096) : les niveaux et leur
/// état, la révision. Le retour mène à la liste des livres, même quand on
/// est arrivé ici depuis l'accueil ou par un lien.
class EcranLivre extends ConsumerWidget {
  const EcranLivre({required this.idLivre, required this.nomLivre, super.key});

  /// Code OSIS du livre, par exemple `Mark`.
  final String idLivre;

  /// Nom court affiché, par exemple « Marc ».
  final String nomLivre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final etat = ref.watch(etatDuLivreProvider(idLivre));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (parti, _) {
        if (!parti) context.go('/livres');
      },
      child: Scaffold(
        appBar: barreTitre(
          context,
          nomLivre,
          placeActions: 48,
          actions: [
            IconButton(
              tooltip: l10n.videoVoir,
              icon: const Icon(Icons.smart_display_outlined),
              onPressed: () => ouvrirVideo(context, videosDesLivres[idLivre]!),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: switch (etat) {
            AsyncData(:final value) => VueLivre(
              etat: value,
              onSerie: (niveau) =>
                  context.go('/livre/$idLivre/niveau/$niveau/serie'),
              onRevision: () => context.go('/livre/$idLivre/revision'),
            ),
            // L'erreur remonte à l'écran d'erreur global (LUM-090).
            AsyncError(:final error, :final stackTrace) =>
              Error.throwWithStackTrace(error, stackTrace),
            _ => Center(child: Text(l10n.livreChargement)),
          },
        ),
      ),
    );
  }
}
