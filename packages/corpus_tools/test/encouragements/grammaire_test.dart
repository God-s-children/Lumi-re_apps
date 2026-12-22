// LUM-082 : énumération complète, combinaison non relue, limite de 200.
import 'package:corpus_tools/encouragements/grammars.dart';
import 'package:test/test.dart';

const _yaml = '''
- id: series_passed_g1
  trigger: series_passed
  conditions: { score_min: 0.7 }
  slots:
    opening: ["Bravo !", "Très bien !", "Belle série !"]
    observation:
      - "Vous avez obtenu {score}/{total}."
      - "{score} bonnes réponses sur {total}."
    invitation: ["Prêt pour la suite ?", "Continuez sur cette lancée."]
''';

void main() {
  test('les 12 combinaisons, et aucune ne manque quand elles sont relues', () {
    final vides = controlerGrammaires(yaml: _yaml, relues: '');
    expect(vides.problems, isEmpty);
    expect(vides.total, 12);
    expect(vides.manquantes, hasLength(12));
    expect(
      vides.manquantes.map((c) => c.texte),
      contains(
        'Belle série ! {score} bonnes réponses sur {total}. Prêt pour la suite ?',
      ),
    );

    final relues = expansionsARelire(vides.manquantes);
    final ok = controlerGrammaires(yaml: _yaml, relues: relues);
    expect(ok.problems, isEmpty);
    expect(ok.manquantes, isEmpty);
    expect(ok.total, 12);
  });

  test('une combinaison retirée du fichier relu est signalée', () {
    final toutes = controlerGrammaires(yaml: _yaml, relues: '');
    final lignes = expansionsARelire(toutes.manquantes)
        .split('\n')
        .where((l) => l.isNotEmpty)
        .toList();
    final sansUne = [...lignes.skip(1)].join('\n');
    final controle = controlerGrammaires(yaml: _yaml, relues: sansUne);
    expect(controle.problems, isEmpty);
    expect(controle.manquantes, hasLength(1));
    expect(controle.manquantes.single.texte, toutes.manquantes.first.texte);
  });

  test('un fragment ajouté sans relecture fait échouer le contrôle', () {
    final relues = expansionsARelire(
      controlerGrammaires(yaml: _yaml, relues: '').manquantes,
    );
    final avec = _yaml.replaceFirst('["Bravo !"', '["Bravo !", "Excellent !"');
    final controle = controlerGrammaires(yaml: avec, relues: relues);
    expect(controle.total, 16);
    expect(controle.manquantes, hasLength(4));
    expect(
      controle.manquantes.every((c) => c.texte.startsWith('Excellent !')),
      isTrue,
    );
  });

  test('plus de 200 combinaisons est refusé', () {
    final fragments = [for (var i = 0; i < 201; i++) '"Phrase $i."'].join(', ');
    final controle = controlerGrammaires(
      yaml:
          '''
- id: trop
  trigger: question_correct
  slots:
    opening: [$fragments]
''',
      relues: '',
    );
    expect(controle.problems, [contains('201 combinaisons, limite 200')]);
    expect(controle.total, 0);
    expect(controle.manquantes, isEmpty);
  });

  test('variable inconnue et empreinte fausse', () {
    final inconnu = controlerGrammaires(
      yaml: _yaml.replaceFirst('{score}', '{prenom}'),
      relues: '',
    );
    expect(
      inconnu.problems,
      contains(contains('variable inconnue : {prenom}')),
    );
    expect(inconnu.total, 0);

    final bonnes = controlerGrammaires(yaml: _yaml, relues: '');
    final ligne = expansionsARelire([bonnes.manquantes.first]).trimRight();
    final fausse = ligne.replaceFirst(
      bonnes.manquantes.first.empreinte,
      '0' * 64,
    );
    final controle = controlerGrammaires(yaml: _yaml, relues: fausse);
    expect(controle.problems, [contains('empreinte fausse')]);
  });
}
