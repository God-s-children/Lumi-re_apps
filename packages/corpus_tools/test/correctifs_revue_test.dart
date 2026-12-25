// Tests pour les correctifs de la revue Djo145 (#142, #144, #145).
import 'dart:io';

import 'package:corpus_tools/annotation/masquables.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final racine = trouverRacine(Directory.current);
  final data = p.join(racine.path, 'data');
  final lexiques = LexiquesPalierA.lire(data);
  final versets = textesVersets(data);
  final statuts = statutsEligibilite(data, versets, lexiques);

  final parLivre = <String, List<(String, String)>>{};
  for (final (id, texte) in versets) {
    parLivre.putIfAbsent(id.split('.').first, () => []).add((id, texte));
  }

  CalculMasquables calcul(String livre) =>
      lexiques.masquables(parLivre[livre]!);

  String texte(String id) => parLivre[id.substring(0, id.indexOf('.'))]!
      .firstWhere((v) => v.$1 == id)
      .$2;

  group('Correctif #142 : entrées a_verifier exclues', () {
    test('les formes a_verifier ne sont pas utilisées', () {
      final lexique = lexiques.nomsPropres;
      final aVerifier = lexique.aVerifier;
      final formes = lexique.formes.toSet();

      for (final nom in aVerifier) {
        for (final forme in nom.formes) {
          expect(
            formes,
            isNot(contains(forme)),
            reason: '$forme (a_verifier) ne doit pas être dans formes',
          );
        }
      }
    });

    test('Heureux et Pause ne sont plus des noms propres', () {
      final ps3 = calcul('Ps').pour(texte('Ps.3.3'));
      final mt5 = calcul('Matt').pour(texte('Matt.5.3'));
      final pause = ps3.where((m) => m.forme == 'Pause');
      final heureux = mt5.where((m) => m.forme == 'Heureux');
      for (final m in pause) {
        expect(
          m.categorie,
          isNot(equals(CategorieMot.nomPropre)),
          reason: 'Pause (a_verifier) ne doit pas être nom_propre',
        );
      }
      for (final m in heureux) {
        expect(
          m.categorie,
          isNot(equals(CategorieMot.nomPropre)),
          reason: 'Heureux (a_verifier) ne doit pas être nom_propre',
        );
      }
    });

    test('a_verifier n\'entrent pas dans le ratio d\'éligibilité', () {
      expect(lexiques.formesNomsPropres, isNot(contains('Pause')));
      expect(lexiques.formesNomsPropres, isNot(contains('Heureux')));
      expect(statuts['Ps.3.3']?.eligible, isTrue);
      expect(statuts['Matt.5.3']?.eligible, isTrue);
    });
  });

  group('Correctif #142 : Fils en début de phrase', () {
    test('Fils en début de phrase (Ez 2:1) n\'est pas un titre divin', () {
      final ezek = calcul('Ezek');
      final mots = ezek.pour(texte('Ezek.2.1'));
      final fils = mots.where((m) => m.forme == 'Fils');

      if (fils.isNotEmpty) {
        expect(
          fils.first.categorie,
          isNot(equals(CategorieMot.titreDivin)),
          reason: 'Fils en début de phrase ne doit pas être titre_divin',
        );
      }
    });

    test('Esprit en début de phrase (Mc 9:25) n\'est pas un titre divin', () {
      final marc = calcul('Mark');
      final mots = marc.pour(texte('Mark.9.25'));
      final esprit = mots.where((m) => m.forme == 'Esprit');

      if (esprit.isNotEmpty) {
        expect(
          esprit.first.categorie,
          isNot(equals(CategorieMot.titreDivin)),
          reason:
              'Esprit (démon) en début de phrase ne doit pas être titre_divin',
        );
      }
    });

    test('Fils hors début de phrase (Mc 1:11) est un titre divin', () {
      final marc = calcul('Mark');
      final mots = marc.pour(texte('Mark.1.11'));
      final fils = mots.where((m) => m.forme == 'Fils');

      if (fils.isNotEmpty) {
        expect(
          fils.first.categorie,
          equals(CategorieMot.titreDivin),
          reason: 'Fils hors début de phrase doit être titre_divin',
        );
      }
    });
  });

  group('Correctif #144 : motifs d\'éligibilité trop larges', () {
    final versetsEligibles = {
      'Mark.10.35': 'Les fils de Zébédée',
      'Mark.14.41': 'le Fils de l\'homme est livré',
      'Mark.15.33': 'sixième heure... neuvième heure',
      'Gen.2.2': 'au septième jour',
      'Gen.4.1': 'Adam, Ève, Caïn',
      'John.21.17': 'pour la troisième fois',
      'Rom.11.1': 'postérité d\'Abraham',
    };

    versetsEligibles.forEach((id, description) {
      test('$id ($description) est éligible', () {
        expect(statuts[id]?.eligible, isTrue, reason: '$id doit être éligible');
      });
    });
  });

  group('Correctif #142 : Aï / On avant les mots vides', () {
    test('Aï est un nom propre malgré ai mot vide', () {
      final gen = calcul('Gen');
      final mots = gen.pour(texte('Gen.12.8'));
      final ai = mots.where((m) => m.forme == 'Aï');
      expect(ai, isNotEmpty);
      expect(ai.first.categorie, CategorieMot.nomPropre);
    });

    test('On en tête de phrase (pronom) n\'est jamais masquable', () {
      final marc = calcul('Mark');
      final mots = marc.pour(texte('Mark.2.1'));
      expect(mots.map((m) => m.forme), isNot(contains('On')));
    });

    test('On en tête de vers (pronom), après une virgule, un point-virgule '
        'ou sans ponctuation, n\'est jamais masquable', () {
      for (final id in ['Ps.90.6', 'Isa.33.8', 'Ezek.23.42']) {
        final mots = calcul(id.split('.').first).pour(texte(id));
        expect(mots.map((m) => m.forme), isNot(contains('On')), reason: id);
      }
    });

    test('dans toute la Bible, On n\'est masquable qu\'après « d’ »', () {
      final villes = <String>[];
      for (final livre in {
        for (final (id, _) in versets) id.split('.').first,
      }) {
        final gen = calcul(livre);
        for (final (id, t) in versets) {
          if (id.split('.').first != livre || !t.contains('On')) continue;
          if (gen.pour(t).any((m) => m.forme == 'On')) villes.add(id);
        }
      }
      expect(villes, ['Gen.41.45', 'Gen.41.50', 'Gen.46.20', 'Ezek.30.17']);
    });

    test('d\'On (ville) est un nom propre malgré on mot vide', () {
      final gen = calcul('Gen');
      final on = gen.pour(texte('Gen.46.20')).where((m) => m.forme == 'On');
      expect(on, isNotEmpty);
      expect(on.first.categorie, CategorieMot.nomPropre);
    });

    test('ai et on minuscules restent des mots vides', () {
      final marc = calcul('Mark');
      final mots = marc.pour('Je l\'ai dit et on l\'écoute à Capernaüm.');
      expect(mots.map((m) => m.forme), isNot(contains('ai')));
      expect(mots.map((m) => m.forme), isNot(contains('on')));
    });
  });

  group('Correctif #145 : mots coupés et composés de mots vides', () {
    test('aujourd\'hui n\'est pas masquable', () {
      final marc = calcul('Mark');
      final mots = marc.pour('Jésus dit aujourd\'hui à Pierre la vérité.');

      expect(mots.map((m) => m.forme), isNot(contains('aujourd')));
      expect(mots.map((m) => m.forme), isNot(contains('hui')));
    });

    test('quelqu\'un n\'est pas masquable', () {
      final marc = calcul('Mark');
      final mots = marc.pour(texte('Mark.4.23'));

      expect(mots.map((m) => m.forme), isNot(contains('quelqu')));
    });

    test('est-ce n\'est pas masquable', () {
      final marc = calcul('Mark');
      final mots = marc.pour('Est-ce lui qui vient?');

      expect(mots.map((m) => m.forme), isNot(contains('est-ce')));
    });

    test('lui-même n\'est pas masquable', () {
      final marc = calcul('Mark');
      final mots = marc.pour('Il le dit lui-même à Pierre.');

      expect(mots.map((m) => m.forme), isNot(contains('lui-même')));
    });

    test('a-t-il n\'est pas masquable', () {
      final marc = calcul('Mark');
      final mots = marc.pour('A-t-il dit la vérité?');

      expect(mots.map((m) => m.forme), isNot(contains('a-t-il')));
    });
  });
}
