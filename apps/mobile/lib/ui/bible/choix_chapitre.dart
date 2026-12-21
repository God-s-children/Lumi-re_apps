import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../bible/plan_bible.dart';
import '../../l10n/gen/app_localizations.dart';

/// Ouvre la grille des chapitres de [livre], le chapitre [courant] mis en
/// valeur ; rend le numéro choisi, ou `null` si la feuille est fermée sans
/// choix.
Future<int?> choisirChapitre(
  BuildContext context, {
  required LivrePlan livre,
  required int courant,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: Palette.of(context).surface,
  constraints: BoxConstraints(
    maxWidth: 640,
    maxHeight: MediaQuery.sizeOf(context).height * .8,
  ),
  builder: (context) => _GrilleChapitres(livre: livre, courant: courant),
);

class _GrilleChapitres extends StatelessWidget {
  const _GrilleChapitres({required this.livre, required this.courant});

  final LivrePlan livre;
  final int courant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    final echelle = MediaQuery.textScalerOf(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Semantics(
              header: true,
              child: Text(
                l10n.bibleChoisirChapitreDe(livre.nom),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          Flexible(
            child: GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: echelle.scale(64),
                mainAxisExtent: echelle.scale(52),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: livre.nombreChapitres,
              itemBuilder: (context, i) {
                final n = i + 1;
                final choisi = n == courant;
                return Semantics(
                  button: true,
                  selected: choisi,
                  label: l10n.bibleChapitre(n),
                  excludeSemantics: true,
                  onTap: () => Navigator.of(context).pop(n),
                  child: Material(
                    color: choisi ? palette.lampeVoile : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(rayonPierre),
                      ),
                      side: BorderSide(
                        color: choisi ? palette.lampe : palette.trait,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(n),
                      child: Center(
                        child: Text(
                          '$n',
                          style: TextStyle(
                            fontFamily: policeLecture,
                            fontSize: 18,
                            fontWeight: choisi
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: choisi ? palette.encre : palette.encreDouce,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
