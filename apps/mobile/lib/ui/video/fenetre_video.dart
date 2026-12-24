import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../video/videos_bible.dart';
import 'lecteur_video.dart';

/// Ouvre la fenêtre des [videos] d'un livre ou d'un Testament. Celle qui
/// raconte [chapitre] est choisie d'avance.
Future<void> ouvrirVideo(
  BuildContext context,
  List<VideoBible> videos, {
  int chapitre = 1,
}) => showDialog<void>(
  context: context,
  builder: (context) => _FenetreVideo(videos, chapitre),
);

class _FenetreVideo extends StatefulWidget {
  const _FenetreVideo(this.videos, this.chapitre);

  final List<VideoBible> videos;
  final int chapitre;

  @override
  State<_FenetreVideo> createState() => _FenetreVideoState();
}

class _FenetreVideoState extends State<_FenetreVideo> {
  late VideoBible _video = widget.videos.firstWhere(
    (v) => v.raconte(widget.chapitre),
    orElse: () => widget.videos.first,
  );

  /// Rien n'est demandé à YouTube avant que la personne lance la vidéo.
  Widget? _lecteur;
  var _echec = false;

  Future<void> _regarder() async {
    final lecteur = lecteurVideo(_video.id, _video.titre);
    if (lecteur != null) {
      setState(() => _lecteur = lecteur);
      return;
    }
    await _ouvrir(
      'https://www.youtube.com/watch?v=${_video.id}',
      LaunchMode.inAppBrowserView,
    );
  }

  Future<void> _ouvrir(String adresse, LaunchMode mode) async {
    var ouvert = false;
    try {
      ouvert = await launchUrl(Uri.parse(adresse), mode: mode);
    } on Object {
      // Aucun navigateur sur l'appareil : le message le dit.
    }
    if (mounted) setState(() => _echec = !ouvert);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textes = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(_video.titre, style: textes.titleLarge),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.videoFermer,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              if (widget.videos.length > 1)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in widget.videos)
                      ChoiceChip(
                        label: Text(
                          l10n.videoChapitres(v.premier!, v.dernier!),
                        ),
                        selected: v == _video,
                        backgroundColor: palette.surface,
                        selectedColor: palette.lampeVoile,
                        side: BorderSide(color: palette.contour),
                        onSelected: (_) => setState(() {
                          _video = v;
                          _lecteur = null;
                          _echec = false;
                        }),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(rayonPierre),
                  ),
                  child: ColoredBox(
                    color: palette.lampeVoile,
                    child: _lecteur == null
                        ? Center(
                            child: FilledButton.icon(
                              onPressed: _regarder,
                              icon: const Icon(Icons.play_arrow),
                              label: Text(l10n.videoRegarder),
                            ),
                          )
                        // Une clé par vidéo : changer de chapitres recrée le
                        // cadre au lieu de garder l'ancien film.
                        : KeyedSubtree(
                            key: ValueKey(_video.id),
                            child: _lecteur!,
                          ),
                  ),
                ),
              ),
              if (_echec) ...[
                const SizedBox(height: 12),
                Semantics(liveRegion: true, child: Text(l10n.videoEchec)),
              ],
              const SizedBox(height: 12),
              Text(l10n.videoAuteur),
              TextButton(
                // Le lien s'aligne sur le texte.
                style: const ButtonStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
                onPressed: () => _ouvrir(
                  'https://www.bibleproject.com',
                  LaunchMode.externalApplication,
                ),
                child: const Text('www.bibleproject.com'),
              ),
              Text(l10n.videoYoutube, style: textes.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
