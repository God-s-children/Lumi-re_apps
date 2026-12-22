import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'crash/rapports_plantage.dart';
import 'providers/apparence.dart';
import 'providers/erreur_globale.dart';

void main() => lancerAvecGarde(_demarrer);

Future<void> _demarrer() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Web : des adresses propres (/livre/Mark) plutôt que /#/livre/Mark.
  usePathUrlStrategy();
  enregistrerLicencesPolices();
  // Lues avant le premier écran : le thème de nuit s'affiche d'emblée,
  // sans passer par le jour.
  SharedPreferences? preferences;
  try {
    preferences = await SharedPreferences.getInstance();
  } on Object catch (e) {
    // Sans préférences, les choix restent en mémoire : rien d'autre ne
    // dépend d'elles.
    debugPrint('Préférences indisponibles : $e');
  }
  final conteneur = ProviderContainer(
    observers: [SurveillanceDonnees()],
    overrides: [
      preferencesProvider.overrideWithValue(preferences),
      mouvementContinuProvider.overrideWithValue(true),
    ],
  );
  installerGestionErreurs(conteneur);
  conteneur.read(rapportsPlantageProvider).demarrer();
  runApp(
    UncontrolledProviderScope(container: conteneur, child: const LumiereApp()),
  );
}

/// Les licences des polices (SIL OFL 1.1), avec celles des bibliothèques
/// (`showLicensePage`, LUM-102).
void enregistrerLicencesPolices() {
  LicenseRegistry.addLicense(() async* {
    for (final (police, fichier) in [
      ('Literata', 'OFL-Literata.txt'),
      ('Lumiere Sans (Andika)', 'OFL-LumiereSans.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        police,
      ], await rootBundle.loadString('assets/fonts/$fichier'));
    }
  });
}
