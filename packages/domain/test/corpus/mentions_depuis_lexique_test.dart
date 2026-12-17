import 'package:domain/corpus/mentions_depuis_lexique.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test(
    'le lexique retrouve les noms, le plus long d’abord, pas les trop courts',
    () {
      final resultat = mentionsDepuisLexique(
        noms: const [
          ProperName(normalizedForm: 'on', canonicalForm: 'On', type: 'lieu'),
          ProperName(
            normalizedForm: 'pierre',
            canonicalForm: 'Pierre',
            type: 'personne',
          ),
          ProperName(
            normalizedForm: 'jesus',
            canonicalForm: 'Jésus',
            type: 'personne',
          ),
          ProperName(
            normalizedForm: 'mer morte',
            canonicalForm: 'Mer Morte',
            type: 'lieu',
          ),
          ProperName(normalizedForm: 'mer', canonicalForm: 'Mer', type: 'lieu'),
        ],
        versets: const [
          (id: 'Luke.1.1', text: 'Jésus parla à Pierre près de la Mer Morte.'),
        ],
      );

      expect(
        [for (final m in resultat.mentions) m.form],
        ['Jésus', 'Pierre', 'Mer Morte'],
      );
      expect(resultat.mentions.first.entityId, 'PERS:jesus');
      expect(resultat.entities.map((e) => e.id), [
        'AUTO:LIEU:mer-morte',
        'AUTO:PERS:pierre',
        'PERS:jesus',
      ]);
      final jesus = resultat.mentions.first;
      expect(
        'Jésus parla à Pierre près de la Mer Morte.'.substring(
          jesus.start,
          jesus.end + 1,
        ),
        'Jésus',
      );
    },
  );
}
