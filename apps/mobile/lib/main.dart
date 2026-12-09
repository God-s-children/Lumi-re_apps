import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'providers/erreur_globale.dart';

void main() {
  // Web : des adresses propres (/livre/Mark) plutôt que /#/livre/Mark.
  usePathUrlStrategy();
  final conteneur = ProviderContainer();
  installerGestionErreurs(conteneur);
  runApp(
    UncontrolledProviderScope(container: conteneur, child: const LumiereApp()),
  );
}
