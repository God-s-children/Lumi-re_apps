// LUM-104 : ce que montre le navigateur autour de l'application (onglet,
// écran d'accueil de l'iPhone, installation) porte le nom et l'icône de
// Lumière, pas ceux du modèle de Flutter.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Largeur et hauteur d'un fichier PNG, lues dans son en-tête.
(int, int) taillePng(String chemin) {
  final d = ByteData.sublistView(File(chemin).readAsBytesSync());
  return (d.getUint32(16), d.getUint32(20));
}

void main() {
  final page = File('web/index.html').readAsStringSync();
  final manifeste = jsonDecode(
    File('web/manifest.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('l\'onglet et la page sont en français, au nom de Lumière', () {
    expect(page, contains('<html lang="fr">'));
    expect(page, contains('<title>Lumière</title>'));
    expect(
      page,
      contains('name="apple-mobile-web-app-title" content="Lumière"'),
    );
    expect(page, isNot(contains('Flutter project')));
  });

  test('un texte s\'affiche avant Flutter, et lui laisse sa place '
      '(LUM-112)', () {
    final corps = page.substring(page.indexOf('<body>'));
    expect(corps, contains('id="attente"'));
    expect(corps, contains('Ouverture en cours…'));
    expect(corps, contains("addEventListener('flutter-first-frame'"));
    // Avant le script de Flutter : visible dès que la page arrive.
    expect(
      corps.indexOf('id="attente"'),
      lessThan(corps.indexOf('src="flutter_bootstrap.js"')),
    );
  });

  test('le manifeste aussi, et ses icônes ont la taille annoncée', () {
    expect(manifeste['name'], 'Lumière');
    expect(manifeste['short_name'], 'Lumière');
    expect(manifeste['description'], isNot(contains('Flutter')));
    for (final icone
        in (manifeste['icons'] as List).cast<Map<String, dynamic>>()) {
      final (l, h) = taillePng('web/${icone['src']}');
      expect('${l}x$h', icone['sizes'], reason: '${icone['src']}');
    }
  });

  test('l\'icône de l\'iPhone et celle de l\'onglet existent', () {
    expect(page, contains('href="icons/apple-touch-icon.png"'));
    expect(taillePng('web/icons/apple-touch-icon.png'), (180, 180));
    expect(page, contains('href="favicon.png"'));
    expect(taillePng('web/favicon.png'), (32, 32));
  });
}
