import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show Variable;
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

  final corpusDb = await _openCorpus(manifest, corpusName);
  final user = await WasmDatabase.open(
    databaseName: userDatabaseName,
    sqlite3Uri: _sqlite3,
    driftWorkerUri: _worker,
  );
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
    eraseProgress: userDb.eraseProgress,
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

/// Ouvre la base [corpusName] du navigateur, en la créant s'il le faut à
/// partir du corpus téléchargé et vérifié.
///
/// Le corpus est téléchargé **avant** l'ouverture : s'il est refusé, aucune
/// base n'est créée. Une fois la base ouverte, on vérifie qu'elle contient
/// bien le corpus du manifeste ; une base vide ou d'une autre version
/// (démarrage interrompu, stockage abîmé) est supprimée et refaite une
/// fois. Cette lecture force aussi Drift, qui n'ouvre une base qu'à sa
/// première requête, à le faire pendant l'écran de chargement.
Future<CorpusDatabase> _openCorpus(
  Map<String, dynamic> manifest,
  String corpusName, {
  bool secondTry = false,
}) async {
  // Sans `databaseName`, la sonde ne voit pas les bases d'IndexedDB : le
  // corpus serait retéléchargé à chaque démarrage.
  final probe = await WasmDatabase.probe(
    sqlite3Uri: _sqlite3,
    driftWorkerUri: _worker,
    databaseName: corpusName,
  );
  final exists = probe.existingDatabases.any((e) => e.$2 == corpusName);

  // Les anciennes versions du corpus ne servent plus.
  final old = <ExistingDatabase>{
    for (final e in probe.existingDatabases)
      if (e.$2 != corpusName && e.$2.startsWith('corpus-')) e,
    for (final name in await _indexedDbNames())
      if (name != corpusName && name.startsWith('corpus-'))
        (WebStorageApi.indexedDb, name),
  };
  for (final existing in old) {
    try {
      await probe.deleteDatabase(existing);
    } on Object {
      // Une ancienne version qui reste ne gêne pas la nouvelle.
    }
  }

  Uint8List? bytes = exists ? null : await _verifiedCorpus(manifest);
  final corpus = await WasmDatabase.open(
    databaseName: corpusName,
    sqlite3Uri: _sqlite3,
    driftWorkerUri: _worker,
    initializeDatabase: () async => bytes ??= await _verifiedCorpus(manifest),
  );
  final db = CorpusDatabase(corpus.resolvedExecutor);

  Object? problem;
  try {
    final rows = await db
        .customSelect(
          'SELECT value FROM meta WHERE key = ?',
          variables: [const Variable('corpus_version')],
        )
        .get();
    final version = rows.isEmpty ? null : rows.single.data['value'];
    if (version != '${manifest['corpus_version']}') {
      problem = CorpusIntegrityException(
        'la base du navigateur contient la version $version, '
        '${manifest['corpus_version']} attendue.',
      );
    }
  } on Object catch (e) {
    problem = e;
  }
  if (problem == null) return db;

  // La base n'est pas le corpus attendu : elle ne doit pas rester.
  await db.close();
  final after = await WasmDatabase.probe(
    sqlite3Uri: _sqlite3,
    driftWorkerUri: _worker,
  );
  // Dans chaque stockage, qu'il annonce cette base ou non : une base
  // laissée à moitié créée n'est pas toujours dans la liste.
  for (final storage in WebStorageApi.values) {
    try {
      await after.deleteDatabase((storage, corpusName));
    } on Object {
      // Ce stockage n'existe pas dans ce navigateur, ou n'a pas cette base.
    }
  }
  if (secondTry) {
    throw problem is CorpusIntegrityException
        ? problem
        : CorpusIntegrityException('la base du navigateur est illisible.');
  }
  return _openCorpus(manifest, corpusName, secondTry: true);
}

/// Les noms des bases IndexedDB de ce site ; vide si le navigateur ne sait
/// pas les lister.
Future<Set<String>> _indexedDbNames() async {
  try {
    final list = (await web.window.indexedDB.databases().toDart).toDart;
    return {for (final info in list) info.name};
  } on Object {
    return {};
  }
}

/// Le corpus téléchargé, décompressé ([corpusAsset] est en gzip), puis
/// **vérifié** contre l'empreinte SHA-256 de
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
    bytes = await _gunzip(await _download(url));
    await _check(bytes, manifest);
  } on CorpusIntegrityException {
    bytes = await _gunzip(
      await _download(
        Uri.parse(url)
            .replace(queryParameters: {'sha256': '${manifest['sha256'] ?? ''}'})
            .toString(),
      ),
    );
    await _check(bytes, manifest);
  }
  setUserVersion(bytes, CorpusDatabase.version);
  return bytes;
}

/// [checkCorpusBytes], avec l'empreinte calculée par le navigateur
/// (`crypto.subtle`), hors du fil de l'interface. En Dart, 25 Mo figeaient
/// l'écran plusieurs secondes sur un téléphone (LUM-112). `crypto.subtle`
/// n'existe qu'en HTTPS (ou en local) : sinon, le calcul se fait en Dart.
Future<void> _check(Uint8List bytes, Map<String, dynamic> manifest) async {
  String? actual;
  if (web.window.isSecureContext) {
    final digest = await web.window.crypto.subtle
        .digest('SHA-256'.toJS, bytes.toJS)
        .toDart;
    actual = [
      for (final b in (digest! as JSArrayBuffer).toDart.asUint8List())
        b.toRadixString(16).padLeft(2, '0'),
    ].join();
  }
  checkCorpusBytes(bytes, manifest, actualSha256: actual);
}

/// [bytes] décompressé par le navigateur (`DecompressionStream`, natif et
/// rapide), s'il est en gzip ; sinon tel quel : un serveur qui envoie le
/// fichier avec `Content-Encoding: gzip` le fait décompresser par le
/// navigateur avant qu'il nous arrive. Une archive abîmée donne une
/// [CorpusIntegrityException], comme un corpus altéré : il est redemandé.
Future<Uint8List> _gunzip(Uint8List bytes) async {
  if (!isGzip(bytes)) return bytes;
  try {
    final stream = web.DecompressionStream('gzip');
    final decompressed = web.Response(bytes.toJS).body!.pipeThrough(
      web.ReadableWritablePair(
        readable: stream.readable,
        writable: stream.writable,
      ),
    );
    final buffer = await web.Response(decompressed).arrayBuffer().toDart;
    return buffer.toDart.asUint8List();
  } on Object catch (e) {
    throw CorpusIntegrityException('archive gzip illisible ($e).');
  }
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
/// Renvoie `null` si le navigateur ne sait pas répondre, ou pas tout de suite.
Future<bool?> _requestPersistentStorage() async {
  try {
    final storage = web.window.navigator.storage;
    if ((await storage.persisted().toDart).toDart) return true;
    // Firefox pose la question à l'utilisateur et ne répond qu'après lui :
    // l'application resterait sur l'écran de chargement. La demande reste
    // ouverte, sa réponse sera lue au prochain démarrage.
    return await storage
        .persist()
        .toDart
        .then<bool?>((accepted) => accepted.toDart)
        .timeout(const Duration(milliseconds: 500), onTimeout: () => null);
  } on Object {
    return null;
  }
}
