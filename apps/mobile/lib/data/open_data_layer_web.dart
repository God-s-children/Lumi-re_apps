import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:domain/domain.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

import 'corpus_assets.dart';
import 'corpus_database.dart';
import 'data_layer.dart';
import 'drift_stores.dart';
import 'user_database.dart';

/// SQLite compilé en WebAssembly (même version que le paquet `sqlite3`) et
/// le worker de Drift, dans `web/` (LUM-092).
final Uri _sqlite3 = Uri.parse('sqlite3.wasm');
final Uri _worker = Uri.parse('drift_worker.js');

/// Nom de la base de l'utilisateur dans le navigateur.
const String userDatabaseName = 'lumiere-utilisateur';

/// Clé du stockage local : le bandeau « stockage non persistant » a été vu.
const String _storageWarningKey = 'lumiere.bandeau_stockage_vu';

/// Ouvre la couche de données sur le Web (LUM-092, CLI-03, section 5.2) :
/// 1. le corpus est une base `corpus-<version>` du navigateur. Elle n'est
///    téléchargée qu'une fois, à sa première ouverture, avec une barre de
///    progression ; une nouvelle version est une nouvelle base, et les
///    anciennes sont supprimées ;
/// 2. la base de l'utilisateur, `lumiere-utilisateur`, ne dépend pas du
///    corpus ;
/// 3. Drift choisit le meilleur stockage disponible (OPFS si la page a les
///    en-têtes COOP et COEP, sinon IndexedDB) ;
/// 4. on demande au navigateur un stockage persistant.
Future<DataLayer> openDataLayer() async {
  final manifest = jsonDecode(
    await rootBundle.loadString(corpusManifestAsset),
  ) as Map<String, dynamic>;
  final corpusName =
      'corpus-${safeCorpusVersion('${manifest['corpus_version']}')}';

  // Les anciennes versions du corpus ne servent plus.
  final probe = await WasmDatabase.probe(
    sqlite3Uri: _sqlite3,
    driftWorkerUri: _worker,
  );
  for (final existing in probe.existingDatabases) {
    final (_, name) = existing;
    if (name.startsWith('corpus-') && name != corpusName) {
      await probe.deleteDatabase(existing);
    }
  }

  final corpus = await WasmDatabase.open(
    databaseName: corpusName,
    sqlite3Uri: _sqlite3,
    driftWorkerUri: _worker,
    initializeDatabase: () => _verifiedCorpus(manifest),
  );
  final user = await WasmDatabase.open(
    databaseName: userDatabaseName,
    sqlite3Uri: _sqlite3,
    driftWorkerUri: _worker,
  );
  final corpusDb = CorpusDatabase(corpus.resolvedExecutor);
  final userDb = UserDatabase(user.resolvedExecutor);

  final persistent = await _requestPersistentStorage();
  final alreadySeen =
      web.window.localStorage.getItem(_storageWarningKey) != null;

  return DataLayer(
    corpus: SqlCorpusRepository(
      DriftSqlReader(corpusDb),
      checksum: '${manifest['sha256'] ?? ''}',
    ),
    events: DriftEventStore(userDb),
    series: DriftSeriesStore(userDb),
    storage: user.chosenImplementation.name,
    persistentStorage: persistent,
    showStorageWarning: persistent == false && !alreadySeen,
    markStorageWarningSeen: () =>
        web.window.localStorage.setItem(_storageWarningKey, '1'),
    close: () async {
      await corpusDb.close();
      await userDb.close();
    },
  );
}

/// Le corpus téléchargé, **vérifié** contre l'empreinte SHA-256 de
/// [manifest] avant d'être remis à SQLite ([checkCorpusBytes]), puis marqué
/// du numéro de schéma de Drift.
///
/// Si le fichier reçu n'est pas le bon (réponse tronquée, cache périmé), il
/// est redemandé une fois à une adresse que le cache ne connaît pas. Au
/// second échec, l'erreur remonte : la base n'est pas créée, et le prochain
/// démarrage réessaiera.
Future<Uint8List> _verifiedCorpus(Map<String, dynamic> manifest) async {
  final url = ui_web.assetManager.getAssetUrl(corpusAsset);
  Uint8List bytes;
  try {
    bytes = await _download(url);
    checkCorpusBytes(bytes, manifest);
  } on CorpusIntegrityException {
    bytes = await _download(
      Uri.parse(url)
          .replace(queryParameters: {'sha256': '${manifest['sha256'] ?? ''}'})
          .toString(),
    );
    checkCorpusBytes(bytes, manifest);
  }
  return withUserVersion(bytes, CorpusDatabase.version);
}

/// Télécharge [url] en suivant la progression dans
/// [corpusDownloadProgress] (de 0 à 1), puis la remet à `null`.
Future<Uint8List> _download(String url) {
  final done = Completer<Uint8List>();
  final request = web.XMLHttpRequest()
    ..open('GET', url)
    ..responseType = 'arraybuffer';
  corpusDownloadProgress.value = 0;
  request.onprogress = (web.ProgressEvent e) {
    if (e.lengthComputable && e.total > 0) {
      corpusDownloadProgress.value = e.loaded / e.total;
    }
  }.toJS;
  request.onload = (web.Event _) {
    corpusDownloadProgress.value = null;
    final status = request.status;
    if (status >= 200 && status < 300) {
      done.complete((request.response! as JSArrayBuffer).toDart.asUint8List());
    } else {
      done.completeError(StateError('corpus : HTTP $status'));
    }
  }.toJS;
  request.onerror = (web.Event _) {
    corpusDownloadProgress.value = null;
    done.completeError(StateError('corpus : téléchargement impossible'));
  }.toJS;
  request.send();
  return done.future;
}

/// Demande un stockage persistant (`navigator.storage.persist()`) : sans
/// lui, le navigateur peut effacer les données quand l'espace manque.
/// Renvoie `null` si le navigateur ne sait pas répondre.
Future<bool?> _requestPersistentStorage() async {
  try {
    final storage = web.window.navigator.storage;
    if ((await storage.persisted().toDart).toDart) return true;
    return (await storage.persist().toDart).toDart;
  } on Object {
    return null;
  }
}
