// LUM-110 : échantillon de questions et rapport de relecture.
import 'dart:io';

import 'package:corpus_tools/relecture/questions.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

class _Reader implements SqlReader {
  _Reader(this.db);

  final Database db;

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) async => [for (final row in db.select(sql, arguments)) Map.of(row)];
}

void main() {
  test('le CSV fait l’aller-retour, BOM et point-virgule compris', () {
    const ligne = (
      livre: 'Mark',
      patron: 'fillBlankChoice',
      niveau: '1',
      fingerprint: 'abc',
      verset: 'Mark.1.1',
      enonce: 'Complétez le verset.',
      passage: 'Au commencement ____.',
      choix: 'Dieu | Seigneur',
      bonneReponse: 'Dieu',
      classement: '',
      commentaire: '',
    );
    final csv = questionsEnCsv([ligne]);
    expect(csv.startsWith('\uFEFF'), isTrue);
    expect(lireQuestionsCsv(csv), [ligne]);
  });

  test('le rapport compte les classements par livre et par patron', () {
    final csv = questionsEnCsv([
      (
        livre: 'Mark',
        patron: 'who',
        niveau: '1',
        fingerprint: 'a',
        verset: 'Mark.1.1',
        enonce: 'Qui ?',
        passage: 'Texte',
        choix: 'Jésus | Pierre',
        bonneReponse: 'Jésus',
        classement: 'ok',
        commentaire: '',
      ),
      (
        livre: 'Mark',
        patron: 'who',
        niveau: '1',
        fingerprint: 'b',
        verset: 'Mark.1.2',
        enonce: 'Qui ?',
        passage: 'Texte',
        choix: 'Jésus | Pierre',
        bonneReponse: 'Pierre',
        classement: 'bloquante',
        commentaire: 'mauvais locuteur',
      ),
      (
        livre: 'Mark',
        patron: 'who',
        niveau: '2',
        fingerprint: 'c',
        verset: 'Mark.1.3',
        enonce: 'Qui ?',
        passage: 'Texte',
        choix: 'Jean | Pierre',
        bonneReponse: 'Jean',
        classement: '',
        commentaire: '',
      ),
    ]);
    final rapport = rapportQuestions(lireQuestionsCsv(csv));
    expect(rapport.lignes, hasLength(1));
    final ligne = rapport.lignes.single;
    expect(ligne.questions, 3);
    expect(ligne.relues, 2);
    expect(ligne.ok, 1);
    expect(ligne.bloquante, 1);
    expect(rapport.texte(), contains('Mark;who;3;2;1;0;1;0.500'));
  });

  test('un classement inconnu est refusé', () {
    final csv = questionsEnCsv([
      (
        livre: 'Jude',
        patron: 'chapter',
        niveau: '1',
        fingerprint: 'z',
        verset: 'Jude.1.1',
        enonce: 'Chapitre ?',
        passage: 'Texte',
        choix: '1 | 2',
        bonneReponse: '1',
        classement: 'faux',
        commentaire: '',
      ),
    ]);
    expect(
      () => rapportQuestions(lireQuestionsCsv(csv)),
      throwsFormatException,
    );
  });

  test(
    'le mini-corpus donne 10 questions de palier A, reproductibles',
    () async {
      final fixture = File(
        p.join('..', 'domain', 'test', 'fixtures', 'mini_corpus.sqlite'),
      );
      final db = sqlite3.open(fixture.path, mode: OpenMode.readOnly);
      addTearDown(db.close);
      final corpus = SqlCorpusRepository(_Reader(db), checksum: 'fixture');
      final a = await tirerQuestions(corpus, 'Mark', graine: 1);
      final b = await tirerQuestions(corpus, 'Mark', graine: 1);
      expect(a.palierB, isFalse);
      expect(a.questions, hasLength(questionsPalierA));
      expect(a.complet, isTrue);
      expect(
        [for (final q in a.questions) q.fingerprint],
        [for (final q in b.questions) q.fingerprint],
      );
      expect(
        a.questions.map((q) => q.fingerprint).toSet(),
        hasLength(questionsPalierA),
      );
    },
  );
}
