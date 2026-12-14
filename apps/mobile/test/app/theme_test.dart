// LUM-106 : la palette « pierre et lampe ». Chaque couple de couleurs
// utilisé pour lire garde un contraste suffisant (WCAG 2.2), le jour comme
// la nuit, et la nuit n'est jamais noire.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/app/theme.dart';
import 'package:material_ui/material_ui.dart';

double _canal(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double luminance(Color c) =>
    0.2126 * _canal(c.r) + 0.7152 * _canal(c.g) + 0.0722 * _canal(c.b);

double contraste(Color a, Color b) {
  final la = luminance(a);
  final lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (nom, p) in [('jour', Palette.jour), ('nuit', Palette.nuit)]) {
    group(nom, () {
      final couples = <String, (Color, Color, double)>{
        'texte sur le fond': (p.encre, p.fond, 7),
        'texte sur une carte': (p.encre, p.surface, 7),
        'texte secondaire sur le fond': (p.encreDouce, p.fond, 4.5),
        'texte secondaire sur une carte': (p.encreDouce, p.surface, 4.5),
        'texte du bouton principal': (p.surLampe, p.lampe, 4.5),
        'bouton désactivé': (p.encreDouce, p.surfaceBasse, 4.5),
        'lumière en texte sur le fond': (p.lampeTexte, p.fond, 4.5),
        'contour des champs': (p.contour, p.surface, 3),
        'barre remplie sur son rail': (p.lampeTexte, p.trait, 3),
        'bonne réponse': (p.oliveTexte, p.oliveFond, 7),
        'contour de la bonne réponse': (p.olive, p.surface, 3),
        'mauvaise réponse': (p.grenadeTexte, p.grenadeFond, 7),
        'contour de la mauvaise réponse': (p.grenade, p.surface, 3),
        'réponse choisie': (p.encre, p.lampeVoile, 7),
      };
      for (final MapEntry(key: quoi, value: (a, b, seuil)) in couples.entries) {
        test('$quoi : au moins $seuil:1', () {
          expect(contraste(a, b), greaterThanOrEqualTo(seuil));
        });
      }
    });
  }

  test('la nuit n\'est pas noire, ni le texte blanc pur', () {
    expect(luminance(Palette.nuit.fond), greaterThan(0.015));
    expect(luminance(Palette.nuit.surfaceBasse), greaterThan(0.01));
    expect(Palette.nuit.encre, isNot(const Color(0xFFFFFFFF)));
  });

  test('pas de couleur criarde : saturation modérée partout', () {
    for (final p in [Palette.jour, Palette.nuit]) {
      for (final c in [p.lampe, p.lampeTexte, p.olive, p.grenade, p.lueur]) {
        expect(HSVColor.fromColor(c).saturation, lessThan(0.8), reason: '$c');
      }
    }
  });

  test('les thèmes portent la palette et les polices', () {
    expect(themeClair.extension<Palette>(), Palette.jour);
    expect(themeSombre.extension<Palette>(), Palette.nuit);
    expect(themeClair.textTheme.bodyLarge?.fontFamily, policeInterface);
    expect(themeClair.textTheme.headlineSmall?.fontFamily, policeLecture);
  });
}
