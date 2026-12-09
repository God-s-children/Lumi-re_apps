// LUM-013 : normaliser() (VAL-01).
//
// Ce fichier tourne aussi dans le navigateur :
//   dart test -p vm,chrome test/text/
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  /// Nom du cas : (texte, forme normalisée attendue).
  const cas = <String, (String, String)>{
    'exemple du ticket': ('L’Éternel dit à Moïse :', 'l eternel dit a moise'),
    'phrase simple': (
      'Au commencement, Dieu créa les cieux et la terre.',
      'au commencement dieu crea les cieux et la terre',
    ),
    'majuscules accentuées': ('À ÂME ÊTRE', 'a ame etre'),
    'circonflexes': ('ÉLOHÎM', 'elohim'),
    'tout en majuscules': ('L’ÉTERNEL DIT', 'l eternel dit'),
    'tréma': ('Noël naïf Saül', 'noel naif saul'),
    'u grave et circonflexe': ('où sûr', 'ou sur'),
    'cédille': ('Français', 'francais'),
    'y tréma': ('L’Haÿ', 'l hay'),
    'ligature œ': ('cœur', 'coeur'),
    'ligature Œ majuscule': ('ŒIL', 'oeil'),
    'ligature æ': ('Cæsar', 'caesar'),
    'ligature Æ majuscule': ('ÆON', 'aeon'),
    'apostrophe typographique': ('aujourd’hui', 'aujourd hui'),
    'apostrophe droite': ('l\'homme', 'l homme'),
    'espace insécable avant !': ('Silence\u00a0!', 'silence'),
    'espace fine insécable avant ?': ('tais-toi\u202f?', 'tais toi'),
    'guillemets français': ('« Je suis »', 'je suis'),
    'guillemets anglais': ('“Lumière”', 'lumiere'),
    'tiret cadratin': ('Dieu! — Pause.', 'dieu pause'),
    'tiret demi-cadratin': ('4–5', '4 5'),
    'trait d’union': ('Jésus-Christ', 'jesus christ'),
    'points de suspension': ('Oh!… que', 'oh que'),
    'parenthèses': ('(les Sidoniens)', 'les sidoniens'),
    'point-virgule et deux-points': ('a; b: c', 'a b c'),
    'chiffres gardés': ('Psaume 23:1', 'psaume 23 1'),
    'espaces multiples, tabulation, retour': ('a  \t b\nc', 'a b c'),
    'espaces en bord': ('  Dieu  ', 'dieu'),
    'chaîne vide': ('', ''),
    'ponctuation seule': ('!?…', ''),
  };

  group('normaliser', () {
    cas.forEach((nom, exemple) {
      test(nom, () => expect(normaliser(exemple.$1), exemple.$2));
    });

    test('forme décomposée et forme composée donnent le même résultat', () {
      expect(normaliser('e\u0301te\u0301'), normaliser('été'));
      expect(normaliser('e\u0301te\u0301'), 'ete');
    });

    test('appliquer deux fois ne change rien', () {
      for (final exemple in cas.values) {
        expect(normaliser(normaliser(exemple.$1)), normaliser(exemple.$1));
      }
    });
  });

  group('formeAffichee', () {
    test('compose en NFC', () {
      expect(formeAffichee('e\u0301te\u0301'), 'été');
    });

    test('garde apostrophe, espaces insécables et guillemets', () {
      const texte = '« L’Éternel\u00a0! »';
      expect(formeAffichee(texte), texte);
    });
  });
}
