// LUM-060 : normalisation et découpage de la saisie — 40 cas (majuscules,
// accents absents ou en trop, apostrophes droites et courbes, espaces
// multiples, ponctuation), négations gardées.
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  // Saisie → mots qui comptent (formes normalisées).
  const cas = <String, List<String>>{
    // Majuscules
    'Jésus': ['jesus'],
    'JÉSUS': ['jesus'],
    'jésus': ['jesus'],
    'JeSuS': ['jesus'],
    'MOÏSE': ['moise'],
    // Accents absents ou en trop
    'Jesus': ['jesus'],
    'Moise': ['moise'],
    'Moïse': ['moise'],
    'Mòïsé': ['moise'],
    'desert': ['desert'],
    'désert': ['desert'],
    'déssért': ['dessert'],
    'Ésaïe': ['esaie'],
    'Esaie': ['esaie'],
    // Apostrophes droites et courbes
    "l'Éternel": ['eternel'],
    'l’Éternel': ['eternel'],
    'L’ÉTERNEL,': ['eternel'],
    "d'Israël": ['israel'],
    'd’Israël': ['israel'],
    "aujourd'hui": ['aujourd', 'hui'],
    // Espaces multiples, espaces en trop, espaces insécables
    '  grand   calme  ': ['grand', 'calme'],
    'grand\tcalme': ['grand', 'calme'],
    'grand calme': ['grand', 'calme'],
    '\ngrand calme\n': ['grand', 'calme'],
    // Ponctuation
    'calme.': ['calme'],
    'calme !': ['calme'],
    '« calme »': ['calme'],
    'Silence! Tais-toi!': ['silence', 'tais'], // « toi » : mot vide
    'vent, mer': ['vent', 'mer'],
    '(vent)': ['vent'],
    // Mots vides retirés
    'le vent': ['vent'],
    'la mer et le vent': ['mer', 'vent'],
    'il y eut un grand calme': ['grand', 'calme'],
    'de la foi': ['foi'],
    // Négations gardées, même entourées de mots vides
    'ne … point': ['ne', 'point'],
    'il ne mourut point': ['ne', 'mourut', 'point'],
    "n'avez-vous point de foi": ['n', 'point', 'foi'],
    'pas de foi': ['pas', 'foi'],
    'jamais': ['jamais'],
    'ni or ni argent': ['ni', 'or', 'ni', 'argent'],
  };

  test('40 cas', () => expect(cas, hasLength(40)));

  for (final MapEntry(key: saisie, value: attendu) in cas.entries) {
    test('« ${saisie.replaceAll('\n', r'\n').replaceAll('\t', r'\t')} »', () {
      expect(TypedInput(saisie).meaningfulForms, attendu);
    });
  }

  test('critère : « L’ÉTERNEL, » et « leternel »', () {
    expect(TypedInput('L’ÉTERNEL,').meaningfulForms, ['eternel']);
    // Une seule forme, à une faute de `eternel` (distance : LUM-061).
    expect(TypedInput('leternel').meaningfulForms, ['leternel']);
  });

  test('la saisie d\'origine est conservée pour le retour', () {
    final s = TypedInput('  L’Éternel, ');
    expect(s.original, '  L’Éternel, ');
    expect(s.words.map((w) => w.display), ['L', 'Éternel']);
  });

  test('négations repérées', () {
    expect(TypedInput('il ne mourut point').negations, {'ne', 'point'});
    expect(TypedInput('il mourut').negations, isEmpty);
  });

  test('saisie vide', () {
    expect(TypedInput('').words, isEmpty);
    expect(TypedInput(' … ').words, isEmpty);
  });
}
