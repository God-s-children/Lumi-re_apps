import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere/preferences/preferences.dart';

void main() {
  test('l\'introduction ne s\'affiche qu\'au premier lancement', () {
    expect(
      redirectionIntro(charge: false, introVue: false, chemin: '/'),
      isNull,
    );
    expect(
      redirectionIntro(charge: true, introVue: false, chemin: '/'),
      '/intro',
    );
    expect(
      redirectionIntro(charge: true, introVue: false, chemin: '/livres'),
      '/intro',
    );
    expect(redirectionIntro(charge: true, introVue: true, chemin: '/'), isNull);
    expect(
      redirectionIntro(charge: true, introVue: false, chemin: '/intro'),
      isNull,
    );
  });
}
