import 'package:domain/domain.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../preferences/preferences.dart';
import '../../sync/session_compte.dart';
import '../../providers/couche_donnees.dart';
import '../../providers/livre.dart';
import '../../sauvegarde/partage.dart';
import '../../sauvegarde/sauvegarde.dart';
import '../../series/session_serie.dart';
import '../screens/ecran_erreur.dart';
import '../widgets/diagnostic_donnees.dart';
import '../widgets/outils_de_test.dart';

/// Paramètres (LUM-102) : texte, thème, sauvegarde, réinitialisation,
/// signalement et rapports de plantage.
class EcranParametres extends ConsumerStatefulWidget {
  const EcranParametres({super.key});

  @override
  ConsumerState<EcranParametres> createState() => _EcranParametresState();
}

class _EcranParametresState extends ConsumerState<EcranParametres> {
  var _confirmation = const ResetConfirmation.none();
  String? _livre;

  Future<void> _exporter() async {
    final l10n = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    try {
      final donnees = await ref.read(coucheDonneesProvider.future);
      final evenements = await donnees.events.all();
      final octets = exporterSauvegarde(evenements);
      await partagerSauvegarde(octets, nomFichierSauvegarde(DateTime.now()));
    } on Object {
      messager.showSnackBar(
        SnackBar(content: Text(l10n.parametresSauvegardeRefusee)),
      );
    }
  }

  Future<void> _importer() async {
    final l10n = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    final octets = await choisirSauvegarde();
    if (octets == null) return;
    try {
      final donnees = await ref.read(coucheDonneesProvider.future);
      final resultat = await importerSauvegarde(octets, donnees.events);
      ref
        ..invalidate(etatDuLivreProvider)
        ..invalidate(catalogueProvider)
        ..invalidate(revisionsProposeesProvider);
      messager.showSnackBar(
        SnackBar(content: Text(l10n.parametresImportee(resultat.ajoutes))),
      );
    } on SauvegardeRefusee {
      messager.showSnackBar(
        SnackBar(content: Text(l10n.parametresSauvegardeRefusee)),
      );
    }
  }

  Future<void> _reinitialiser(List<Book> livres) async {
    final id = _livre;
    if (id == null) return;
    final suivante = _confirmation.confirm(id);
    if (!suivante.isConfirmed) {
      setState(() => _confirmation = suivante);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final donnees = await ref.read(coucheDonneesProvider.future);
    final manifeste = await donnees.corpus.manifest();
    await donnees.events.append(
      bookReset(id, (
        eventId: newEventId(),
        profileId: profilLocal,
        deviceId: appareilLocal,
        occurredAt: DateTime.now().toUtc(),
        corpusVersion: manifeste.corpusVersion,
        generatorVersion: generatorVersion,
      )),
    );
    ref
      ..invalidate(etatDuLivreProvider)
      ..invalidate(catalogueProvider)
      ..invalidate(revisionsProposeesProvider);
    if (!mounted) return;
    final nom = livres.where((l) => l.id == id).single.shortName;
    setState(() => _confirmation = const ResetConfirmation.none());
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.parametresReinitialise(nom))));
  }

  Future<void> _signaler() async {
    final l10n = AppLocalizations.of(context);
    final ouvert = await launchUrl(
      lienSignalement(
        sujet: l10n.erreurCourrielSujet,
        corps: l10n.erreurCourrielCorps('paramètres'),
      ),
    );
    if (!ouvert && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.erreurCourrielImpossible)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(preferencesProvider) ?? Preferences.defaut;
    final livres = ref.watch(coucheDonneesProvider).value?.corpus;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parametresTitre)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.parametresTaille,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<double>(
            segments: [
              for (final v in const [1.0, 1.5, 2.0])
                ButtonSegment(
                  value: v,
                  label: Text(l10n.parametresTailleValeur((v * 100).round())),
                ),
            ],
            selected: {prefs.echelleTexte},
            onSelectionChanged: (v) =>
                ref.read(preferencesProvider.notifier).echelleTexte(v.single),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.parametresTheme,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.parametresThemeSysteme),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.parametresThemeClair),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(l10n.parametresThemeSombre),
              ),
            ],
            selected: {prefs.theme},
            onSelectionChanged: (v) =>
                ref.read(preferencesProvider.notifier).theme(v.single),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.go('/parametres/compte'),
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
            ),
            child: Text(l10n.compteTitre),
          ),
          const SizedBox(height: 8),
          Text(ref.watch(sessionCompteProvider).indicateur),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.parametresRapports),
            value: prefs.rapports,
            onChanged: (v) =>
                ref.read(preferencesProvider.notifier).rapports(v),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.parametresSauvegarde,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _exporter,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
            ),
            child: Text(l10n.parametresExporter),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _importer,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
            ),
            child: Text(l10n.parametresImporter),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.parametresReinitialiser,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (livres != null)
            FutureBuilder(
              future: livres.books(),
              builder: (context, instantane) {
                final liste = instantane.data ?? const <Book>[];
                if (liste.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButton<String>(
                      isExpanded: true,
                      hint: Text(l10n.parametresReinitialiserChoix),
                      value: _livre,
                      items: [
                        for (final livre in liste)
                          DropdownMenuItem(
                            value: livre.id,
                            child: Text(livre.shortName),
                          ),
                      ],
                      onChanged: (id) => setState(() {
                        _livre = id;
                        _confirmation = const ResetConfirmation.none();
                      }),
                    ),
                    const SizedBox(height: 8),
                    if (_confirmation.step >= 1)
                      Text(l10n.parametresReinitialiser2),
                    FilledButton.tonal(
                      onPressed: _livre == null
                          ? null
                          : () => _reinitialiser(liste),
                      style: const ButtonStyle(
                        minimumSize: WidgetStatePropertyAll(
                          Size.fromHeight(48),
                        ),
                      ),
                      child: Text(
                        _confirmation.step >= 1
                            ? l10n.parametresReinitialiser2
                            : l10n.parametresReinitialiser1,
                      ),
                    ),
                  ],
                );
              },
            ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _signaler,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
            ),
            child: Text(l10n.erreurSignaler),
          ),
          const SizedBox(height: 24),
          const DiagnosticDonnees(),
          const OutilsDeTest(),
        ],
      ),
    );
  }
}
