// LUM-038 : règles de pré-annotation propres à la Genèse.
import 'dart:io';

import 'package:corpus_tools/annotation/annotations.dart';
import 'package:corpus_tools/annotation/palier_a.dart';
import 'package:corpus_tools/annotation/preannotation.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final racine = trouverRacine(Directory.current);
  final versets = textesVersets(p.join(racine.path, 'data'), livre: 'Gen');
  final lexiques = p.join(racine.path, 'data', 'lexiques');
  final formesLexique = {
    ...LexiqueNomsPropres.lire(File(p.join(lexiques, 'noms_propres.yaml')))
        .formes,
    ...File(p.join(lexiques, 'titres_divins.txt'))
        .readAsLinesSync()
        .where((l) => l.trim().isNotEmpty),
  };
  final motsVides = lireLexique(File(p.join(lexiques, 'mots_vides.txt')));
  final dossier = Directory(p.join(racine.path, 'data', 'annotations', 'Gen'));
  final resultat = preannoter(
    versets: versets,
    entites: lireFormesEntites(File(p.join(dossier.path, 'entites.yaml'))),
    formesLexique: formesLexique,
    regles: lireRegles(
      File(p.join(racine.path, 'data', 'regles', 'regles_preannotation.yaml')),
      livre: 'Gen',
    ),
    motsVides: motsVides,
  );

  Proposition mention(String verset, String forme, [int occurrence = 1]) =>
      resultat.propositions.firstWhere(
        (m) =>
            m.verset == verset &&
            m.forme == forme &&
            m.occurrence == occurrence,
      );

  test('toutes les formes de la Genèse ont une entité', () {
    expect(resultat.sansEntite, isEmpty);
    expect(resultat.propositions.length, greaterThan(2000));
  });

  test('Abram et Abraham pointent vers la même entité', () {
    expect(mention('Gen.12.1', 'Abram').entite, 'PERS:abraham');
    expect(mention('Gen.17.5', 'Abraham').entite, 'PERS:abraham');
  });

  test('Saraï et Sara pointent vers la même entité', () {
    expect(mention('Gen.17.15', 'Saraï').entite, 'PERS:sara');
    expect(mention('Gen.17.15', 'Sara').entite, 'PERS:sara');
  });

  test('les deux Lémec pointent vers deux entités distinctes', () {
    // La Segond 1910 écrit Lémec, là où le ticket parle des deux Lamech.
    final cain = mention('Gen.4.18', 'Lémec');
    final seth = mention('Gen.5.25', 'Lémec');
    expect(cain.entite, 'PERS:lemec-cain');
    expect(seth.entite, 'PERS:lemec-seth');
    expect(cain.entite, isNot(seth.entite));
  });

  test('les Hénoc de Genèse 4 et 5 sont distincts', () {
    expect(mention('Gen.4.17', 'Hénoc').entite, 'PERS:henoc-cain');
    expect(mention('Gen.5.24', 'Hénoc').entite, 'PERS:henoc-jered');
  });

  test('Jacob et Israël désignent le patriarche, le peuple reste à part', () {
    expect(mention('Gen.32.28', 'Israël').entite, 'PERS:jacob');
    expect(mention('Gen.49.16', 'Israël').entite, 'PEUPLE:israel');
  });

  test('Éphraïm, Sichem et Canaan distinguent la personne et le lieu', () {
    expect(mention('Gen.41.52', 'Éphraïm').entite, 'PERS:ephraim');
    expect(mention('Gen.33.19', 'Sichem').entite, 'PERS:sichem');
    expect(mention('Gen.12.6', 'Sichem').entite, 'LIEU:sichem');
    expect(mention('Gen.9.18', 'Canaan').entite, 'PERS:canaan');
    expect(mention('Gen.12.5', 'Canaan').entite, 'LIEU:canaan');
  });

  test('l’apostrophe reste un tiret dans l’identifiant', () {
    expect(mention('Gen.11.26', 'Nachor').entite, 'PERS:nachor-frere-d-abram');
    expect(mention('Gen.36.2', 'Ada').entite, 'PERS:ada-femme-d-esau');
    expect(mention('Gen.26.34', 'Basmath').entite, 'PERS:basmath-fille-d-elon');
    expect(
      mention('Gen.36.3', 'Basmath').entite,
      'PERS:basmath-fille-d-ismael',
    );
    expect(mention('Gen.25.15', 'Hadad').entite, 'PERS:hadad-fils-d-ismael');
    expect(mention('Gen.36.35', 'Hadad').entite, 'PERS:hadad-roi-d-edom');
    expect(mention('Gen.36.33', 'Jobab').entite, 'PERS:jobab-roi-d-edom');
    expect(mention('Gen.10.23', 'Uts').entite, 'PERS:uts-fils-d-aram');
  });

  test('Sidon et Séir distinguent la personne et le lieu', () {
    expect(mention('Gen.10.15', 'Sidon').entite, 'PERS:sidon');
    expect(mention('Gen.10.19', 'Sidon').entite, 'LIEU:sidon');
    expect(mention('Gen.49.13', 'Sidon').entite, 'LIEU:sidon');
    expect(mention('Gen.36.20', 'Séir').entite, 'PERS:seir');
    expect(mention('Gen.36.21', 'Séir').entite, 'PERS:seir');
    expect(mention('Gen.36.8', 'Séir').entite, 'LIEU:seir');
    expect(mention('Gen.14.6', 'Séir').entite, 'LIEU:seir');
  });

  test('Dan, Cusch et Béla ne gardent pas une seule entité', () {
    expect(mention('Gen.14.14', 'Dan').entite, 'LIEU:dan');
    expect(mention('Gen.30.6', 'Dan').entite, 'PERS:dan');
    expect(mention('Gen.2.13', 'Cusch').entite, 'LIEU:cusch');
    expect(mention('Gen.10.6', 'Cusch').entite, 'PERS:cusch');
    expect(mention('Gen.14.2', 'Béla').entite, 'LIEU:bela');
    expect(mention('Gen.36.32', 'Béla').entite, 'PERS:bela-fils-de-beor');
    expect(mention('Gen.46.21', 'Béla').entite, 'PERS:bela-fils-de-benjamin');
  });

  test('« On » n’est la ville que dans « prêtre d’On »', () {
    final villes = [
      for (final m in resultat.propositions)
        if (m.forme == 'On') m.verset,
    ];
    expect(villes, ['Gen.41.45', 'Gen.41.50', 'Gen.46.20']);
  });

  test('« Fils de Ruben » en tête de liste n’est pas un titre', () {
    expect(resultat.propositions.where((m) => m.forme == 'Fils'), isEmpty);
  });

  test('homonymes trouvés à la première relecture', () {
    const attendus = {
      ('Gen.36.12', 'Thimna'): 'PERS:thimna',
      ('Gen.38.12', 'Thimna'): 'LIEU:thimna',
      ('Gen.10.22', 'Élam'): 'PERS:elam',
      ('Gen.14.1', 'Élam'): 'LIEU:elam',
      ('Gen.11.16', 'Héber'): 'PERS:heber',
      ('Gen.46.17', 'Héber'): 'PERS:heber-fils-de-beria',
      ('Gen.23.8', 'Tsochar'): 'PERS:tsochar',
      ('Gen.46.10', 'Tsochar'): 'PERS:tsochar-fils-de-simeon',
      ('Gen.36.2', 'Élon'): 'PERS:elon',
      ('Gen.46.14', 'Élon'): 'PERS:elon-fils-de-zabulon',
      ('Gen.10.11', 'Rehoboth'): 'LIEU:rehoboth-hir',
      ('Gen.26.22', 'Rehoboth'): 'LIEU:rehoboth',
      ('Gen.36.37', 'Rehoboth'): 'LIEU:rehoboth-du-fleuve',
      ('Gen.36.11', 'Théman'): 'PERS:theman',
      ('Gen.36.12', 'Amalek'): 'PERS:amalek',
      ('Gen.25.30', 'Édom'): 'PERS:esau',
      ('Gen.36.8', 'Édom'): 'PERS:esau',
      ('Gen.36.16', 'Édom'): 'LIEU:edom',
      ('Gen.14.5', 'Rephaïm'): 'PEUPLE:rephaim',
      ('Gen.48.20', 'Israël'): 'PEUPLE:israel',
      ('Gen.10.8', 'Nimrod'): 'PERS:nimrod',
      ('Gen.10.4', 'Tarsis'): 'PERS:tarsis',
      ('Gen.10.4', 'Kittim'): 'PEUPLE:kittim',
      ('Gen.25.2', 'Madian'): 'PERS:madian',
      ('Gen.36.35', 'Madian'): 'PEUPLE:madianite',
      ('Gen.39.1', 'Égyptien'): 'PEUPLE:egyptiens',
      ('Gen.46.12', 'Zarach'): 'PERS:zerach-fils-de-juda',
      ('Gen.41.45', 'Tsaphnath-Paenéach'): 'PERS:joseph',
      ('Gen.35.18', 'Ben-Oni'): 'PERS:benjamin',
      ('Gen.14.13', 'Hébreu'): 'PEUPLE:hebreux',
      ('Gen.25.4', 'Épha'): 'PERS:epha',
      ('Gen.47.27', 'Israël'): 'PEUPLE:israel',
      ('Gen.49.24', 'Israël'): 'PERS:jacob',
      ('Gen.12.15', 'Pharaon'): 'PERS:pharaon-d-abram',
      ('Gen.12.20', 'Pharaon'): 'PERS:pharaon-d-abram',
      ('Gen.41.1', 'Pharaon'): 'PERS:pharaon',
      ('Gen.36.9', 'Édom'): 'PEUPLE:edom',
      ('Gen.36.14', 'Koré'): 'PERS:kore',
      ('Gen.36.16', 'Koré'): 'PERS:kore-chef-d-eliphaz',
      ('Gen.36.25', 'Dischon'): 'PERS:dischon-fils-d-ana',
      ('Gen.36.26', 'Dischon'): 'PERS:dischon',
      ('Gen.36.40', 'Thimna'): 'PERS:thimna-chef',
      ('Gen.36.41', 'Oholibama'): 'PERS:oholibama-chef',
      ('Gen.36.25', 'Oholibama'): 'PERS:oholibama',
      ('Gen.10.11', 'Hir'): 'LIEU:rehoboth-hir',
      ('Gen.19.18', 'Seigneur'): 'PERS:dieu',
    };
    attendus.forEach((cle, entite) {
      final m = mention(cle.$1, cle.$2);
      expect(m.entite, entite, reason: '$cle');
      expect(m.aVerifier, isFalse, reason: '$cle');
    });
  });

  test(
    'la sortie passe le contrôle des annotations, livre encore en cours',
    () {
      expect(
        verifierAnnotationsLivre(dossier, versets).map((e) => '$e'),
        isEmpty,
      );
      final livre = File(p.join(dossier.path, 'livre.yaml')).readAsStringSync();
      expect(livre, contains('statut: en_cours'));
    },
  );
}
