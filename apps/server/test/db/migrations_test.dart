@Tags(['db'])
library;

import 'dart:io';

import 'package:serveur/db/migrer.dart';
import 'package:test/test.dart';

import '../support.dart';

void main() {
  test('les migrations s\'appliquent une fois, puis plus rien', () async {
    final connexion = await ouvrirPostgres();
    addTearDown(connexion.close);
    // Les autres tests du serveur migrent la même base : on repart d'une
    // base vide pour ne pas dépendre de l'ordre des fichiers de test.
    await connexion.execute('DROP SCHEMA public CASCADE');
    await connexion.execute('CREATE SCHEMA public');
    final dossier = Directory('migrations');
    // Compté, et non écrit : deux branches qui ajoutent chacune une migration
    // se rejoignent sans conflit.
    final nombre = dossier
        .listSync()
        .where((f) => f.path.endsWith('.sql'))
        .length;
    final premiere = await migrer(connexion, dossier);
    expect(premiere, nombre);
    final seconde = await migrer(connexion, dossier);
    expect(seconde, 0);
    final compte = await connexion.execute(
      'SELECT COUNT(*) AS n FROM schema_migrations',
    );
    expect(compte.first.toColumnMap()['n'], nombre);
    final tables = await connexion.execute(
      "SELECT tablename FROM pg_tables WHERE schemaname = 'public'",
    );
    final noms = tables.map((l) => l.toColumnMap()['tablename']).toSet();
    expect(
      noms,
      containsAll([
        'users',
        'devices',
        'refresh_tokens',
        'events',
        'salles',
        'salle_joueurs',
        'partie_questions',
        'salle_reponses',
        'liens',
        'blocages',
        'invitations',
      ]),
    );
  });
}
