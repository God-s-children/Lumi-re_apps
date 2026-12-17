import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/partie/session_partie.dart';
import 'package:lumiere/ui/screens/ecran_partie.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('le choix des places est 2, 3 ou 4', (tester) async {
    var places = 2;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChoixPlaces(
            places: places,
            onChoisir: (valeur) => places = valeur,
          ),
        ),
      ),
    );
    await tester.tap(find.text('4'));
    expect(places, 4);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('la discussion est fermée pendant la question', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FilDiscussion(
            etat: EtatPartie(discussionOuverte: false),
            onEnvoyer: _ignorer,
          ),
        ),
      ),
    );
    expect(
      find.text('La discussion reprend après la correction.'),
      findsOneWidget,
    );
    final bouton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Envoyer'),
    );
    expect(bouton.onPressed, isNull);
  });
}

void _ignorer(String texte) {}
