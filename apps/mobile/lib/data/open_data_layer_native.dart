import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'corpus_database.dart';
import 'corpus_installer.dart';
import 'data_layer.dart';
import 'drift_stores.dart';
import 'user_database.dart';

/// Ouvre la couche de données sur Android (LUM-091, CLI-03) :
/// 1. copie le corpus des assets dans le dossier de l'application si sa
///    version a changé, puis l'ouvre en lecture seule ;
/// 2. ouvre (ou crée) `user.sqlite`, qui ne dépend pas du corpus.
///
/// Les deux bases tournent dans un isolat d'arrière-plan
/// (`NativeDatabase.createInBackground`) : les requêtes ne bloquent pas
/// l'interface. [directory] et [bundle] servent aux tests.
Future<DataLayer> openDataLayer({
  Directory? directory,
  AssetBundle? bundle,
}) async {
  final folder = directory ?? await getApplicationSupportDirectory();
  final assets = bundle ?? rootBundle;
  final corpusFile = await installCorpus(
    folder,
    loadString: assets.loadString,
    loadBytes: assets.load,
  );
  final corpusDb = openCorpusDatabase(corpusFile);
  final userDb = UserDatabase(
    NativeDatabase.createInBackground(File(p.join(folder.path, 'user.sqlite'))),
  );
  final manifest = await assets.loadString(corpusManifestAsset);
  return DataLayer(
    corpus: SqlCorpusRepository(
      DriftSqlReader(corpusDb),
      checksum: _sha256(manifest),
    ),
    events: DriftEventStore(userDb),
    series: DriftSeriesStore(userDb),
    eraseProgress: userDb.eraseProgress,
    storage: 'SQLite natif',
    persistentStorage: true,
    close: () async {
      await corpusDb.close();
      await userDb.close();
    },
  );
}

String _sha256(String manifest) =>
    RegExp(r'"sha256"\s*:\s*"([0-9a-f]+)"').firstMatch(manifest)?.group(1) ??
    '';

/// Ouvre la copie locale du corpus **en lecture seule**, et seulement
/// ainsi : la connexion refuse toute écriture dès le départ
/// (`PRAGMA query_only`).
///
/// Le numéro de schéma de Drift est déjà dans le fichier, inscrit une fois
/// par [installCorpus] : Drift n'a rien à écrire à l'ouverture.
CorpusDatabase openCorpusDatabase(File corpusFile) => CorpusDatabase(
  NativeDatabase.createInBackground(
    corpusFile,
    setup: (db) => db.execute('PRAGMA query_only = ON'),
  ),
);
