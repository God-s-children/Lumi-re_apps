// LUM-102 : le thème se choisit dans les paramètres (comme l'appareil,
// jour ou nuit) et se garde d'une ouverture à l'autre.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:lumiere/l10n/gen/app_localizations.dart';
import 'package:lumiere/providers/apparence.dart';
import 'package:lumiere/ui/screens/ecran_parametres.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Les paramètres, dans une application qui suit le thème choisi, comme
/// `LumiereApp`.
class _Appli extends ConsumerWidget {
  const _Appli();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    theme: themeClair,
    darkTheme: themeSombre,
    themeMode: ref.watch(choixThemeProvider),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: const EcranParametres(),
  );
}

Future<SharedPreferences> preferences(Map<String, Object> valeurs) async {
  SharedPreferences.setMockInitialValues(valeurs);
  return SharedPreferences.getInstance();
}

Future<void> monter(WidgetTester tester, SharedPreferences? prefs) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
      child: const _Appli(),
    ),
  );
  await tester.pumpAndSettle();
}

Brightness luminosite(WidgetTester tester) =>
    Theme.of(tester.element(find.text('Apparence'))).brightness;

void main() {
  testWidgets('par défaut, comme l\'appareil (ici, en clair)', (tester) async {
    await monter(tester, await preferences({}));
    expect(find.text('Comme l\'appareil'), findsOneWidget);
    expect(find.text('Jour'), findsOneWidget);
    expect(find.text('Nuit'), findsOneWidget);
    final groupe = tester.widget<RadioGroup<ThemeMode>>(
      find.byType(RadioGroup<ThemeMode>),
    );
    expect(groupe.groupValue, ThemeMode.system);
    expect(luminosite(tester), Brightness.light);
  });

  testWidgets('« Nuit » passe l\'application en sombre, et se garde', (
    tester,
  ) async {
    final prefs = await preferences({});
    await monter(tester, prefs);
    await tester.tap(find.text('Nuit'));
    await tester.pumpAndSettle();
    expect(luminosite(tester), Brightness.dark);
    expect(prefs.getString(ChoixTheme.cle), 'dark');
  });

  testWidgets('à la réouverture, le thème gardé s\'applique d\'emblée', (
    tester,
  ) async {
    await monter(tester, await preferences({ChoixTheme.cle: 'dark'}));
    expect(luminosite(tester), Brightness.dark);
    await tester.tap(find.text('Jour'));
    await tester.pumpAndSettle();
    expect(luminosite(tester), Brightness.light);
  });

  testWidgets('sans préférences disponibles, le choix marche quand même', (
    tester,
  ) async {
    await monter(tester, null);
    await tester.tap(find.text('Nuit'));
    await tester.pumpAndSettle();
    expect(luminosite(tester), Brightness.dark);
  });

  testWidgets('une valeur inconnue revient à « comme l\'appareil »', (
    tester,
  ) async {
    await monter(tester, await preferences({ChoixTheme.cle: 'violet'}));
    final groupe = tester.widget<RadioGroup<ThemeMode>>(
      find.byType(RadioGroup<ThemeMode>),
    );
    expect(groupe.groupValue, ThemeMode.system);
  });
}
