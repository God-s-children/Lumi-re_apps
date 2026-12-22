// LUM-028 : échantillons de relecture du palier A.
import 'dart:io';

import 'package:corpus_tools/annotation/echantillon.dart';
import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final mille = [for (var i = 0; i < 1000; i++) i];

  group('tirage', () {
    test('même graine, même échantillon', () {
      expect(tirerEchantillon(mille, 50, 7), tirerEchantillon(mille, 50, 7));
    });

    test('graines différentes, échantillons différents', () {
      expect(
        tirerEchantillon(mille, 50, 7),
        isNot(tirerEchantillon(mille, 50, 8)),
      );
    });

    test(
      'valeurs figées : le tirage ne change pas d’une version à l’autre',
      () {
        // Calculées une fois pour toutes. Si ce test casse, les échantillons
        // déjà relus (LUM-029) ne seraient plus reproductibles.
        expect(tirerEchantillon([for (var i = 0; i < 10; i++) i], 3, 42), [
          0,
          7,
          9,
        ]);
        expect(tirerEchantillon([for (var i = 0; i < 100; i++) i], 5, 2026), [
          13,
          21,
          42,
          86,
          87,
        ]);
        expect(tirerEchantillon([for (var i = 0; i < 10; i++) i], 3, -1), [
          5,
          7,
          9,
        ]);
      },
    );

    test('n éléments distincts, dans l’ordre d’origine', () {
      final e = tirerEchantillon(mille, 50, 3);
      expect(e, hasLength(50));
      expect(e.toSet(), hasLength(50));
      expect(e, [...e]..sort());
    });

    test('tous les éléments si n dépasse la taille, aucun si n = 0', () {
      expect(tirerEchantillon([1, 2, 3], 50, 1), [1, 2, 3]);
      expect(tirerEchantillon(mille, 0, 1), isEmpty);
      expect(() => tirerEchantillon(mille, -1, 1), throwsArgumentError);
    });
  });

  group('CSV', () {
    final lignes = <LigneRelecture>[
      (
        id: 'Mark.4.39',
        texte: 'Il se réveilla ; « Silence ! » dit-il.',
        eligible: true,
        motif: null,
        masquables: ['réveilla', 'Silence'],
      ),
      (
        id: 'Gen.5.6',
        texte: 'Seth engendra "Énosch".',
        eligible: false,
        motif: MotifExclusion.genealogie,
        masquables: const [],
      ),
    ];
    final csv = echantillonEnCsv(lignes);

    test('UTF-8 avec BOM, en-tête attendu, séparateur ;', () {
      expect(csv.startsWith('﻿'), isTrue);
      expect(
        csv.substring(1).split('\n').first,
        'id;texte;éligible;motif;mots masquables;ok ?;commentaire',
      );
    });

    test('une ligne par verset, champs protégés', () {
      final l = csv.trimRight().split('\n');
      expect(l, hasLength(3));
      expect(
        l[1],
        'Mark.4.39;"Il se réveilla ; « Silence ! » dit-il.";oui;;'
        'réveilla, Silence;;',
      );
      expect(l[2], 'Gen.5.6;"Seth engendra ""Énosch"".";non;genealogie;;;');
    });
  });

  group('Marc', () {
    final racine = trouverRacine(Directory.current);
    final data = p.join(racine.path, 'data');
    final lexiques = LexiquesPalierA.lire(data);
    final marc = textesVersets(data, livre: 'Mark');
    final statuts = statutsEligibilite(data, marc, lexiques);
    final calcul = lexiques.masquables(marc);

    test('50 lignes, reproductibles', () {
      final a = lignesRelecture(
        tirerEchantillon(marc, 50, 2026),
        statuts,
        calcul,
      );
      final b = lignesRelecture(
        tirerEchantillon(marc, 50, 2026),
        statuts,
        calcul,
      );
      expect(a, hasLength(50));
      expect(echantillonEnCsv(a), echantillonEnCsv(b));
      expect(echantillonEnCsv(a).trimRight().split('\n'), hasLength(51));
    });

    test('éligible : des mots masquables ; non éligible : un motif', () {
      for (final l in lignesRelecture(marc, statuts, calcul)) {
        if (l.eligible) {
          expect(l.masquables, isNotEmpty, reason: l.id);
          expect(l.motif, isNull, reason: l.id);
        } else {
          expect(l.masquables, isEmpty, reason: l.id);
          expect(l.motif, isNotNull, reason: l.id);
        }
      }
    });
  });

  group('rapport', () {
    test('le CSV relu fait l’aller-retour, BOM compris', () {
      final relu = echantillonEnCsv(const [
        (
          id: 'Mark.4.39',
          texte: 'Il se réveilla ; « Silence ! » dit-il.',
          eligible: true,
          motif: null,
          masquables: ['réveilla', 'Silence'],
        ),
      ]).replaceFirst(';;\n', ';oui;\n');
      final lignes = lireEchantillonCsv(relu);
      expect(lignes, hasLength(1));
      expect(lignes.single.id, 'Mark.4.39');
      expect(lignes.single.ok, 'oui');
    });

    test('le taux compte les non parmi les lignes relues', () {
      final rapport = rapportEchantillonLivre('Mark', const [
        (
          id: 'Mark.1.1',
          texte: 'a',
          eligible: 'oui',
          motif: '',
          masquables: 'a',
          ok: 'oui',
          commentaire: '',
        ),
        (
          id: 'Mark.1.2',
          texte: 'b',
          eligible: 'oui',
          motif: '',
          masquables: 'b',
          ok: 'non',
          commentaire: 'liste',
        ),
        (
          id: 'Mark.1.3',
          texte: 'c',
          eligible: 'non',
          motif: 'trop_court',
          masquables: '',
          ok: '',
          commentaire: '',
        ),
      ]);
      expect(rapport.versets, 3);
      expect(rapport.relus, 2);
      expect(rapport.oui, 1);
      expect(rapport.non, 1);
      expect(rapport.tauxErreur, 0.5);
      expect(rapport.auDessusDuSeuil, isFalse);
    });

    test('un livre entièrement relu au-dessus de 5 % dépasse le seuil', () {
      final lignes = [
        for (var i = 0; i < 20; i++)
          (
            id: 'Mark.1.$i',
            texte: 't',
            eligible: 'oui',
            motif: '',
            masquables: 't',
            ok: i == 0 || i == 1 ? 'non' : 'oui',
            commentaire: '',
          ),
      ];
      final rapport = rapportEchantillonLivre('Mark', lignes);
      expect(rapport.tauxErreur, 0.1);
      expect(rapport.auDessusDuSeuil, isTrue);
    });

    test('un avis inconnu est refusé', () {
      expect(
        () => rapportEchantillonLivre('Mark', const [
          (
            id: 'Mark.1.1',
            texte: 'a',
            eligible: 'oui',
            motif: '',
            masquables: 'a',
            ok: 'peut-être',
            commentaire: '',
          ),
        ]),
        throwsFormatException,
      );
    });
  });
}
