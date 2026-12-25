import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/apparence.dart';

/// Session locale du compte (LUM-146). Vide tant que personne n'est connecté :
/// l'application reste utilisable.
class SessionCompte {
  const SessionCompte({
    this.compteId,
    this.proprietaire,
    this.accessToken = '',
    this.refreshToken = '',
    this.dernierSeq = 0,
    this.base,
    this.synchronises = const {},
    this.refuses = const {},
    this.indicateur = 'Non connecté',
    this.autreCompte = false,
    this.reponsesAjoutees,
    this.fusionEnCours = false,
  });

  final String? compteId;

  /// Le dernier compte avec lequel cet appareil s'est synchronisé, gardé après
  /// la déconnexion : sa progression ne doit pas partir vers un autre compte.
  final String? proprietaire;
  final String accessToken;
  final String refreshToken;
  final int dernierSeq;

  /// La base du serveur à laquelle [dernierSeq] et [synchronises] se
  /// rapportent (LUM-165).
  final String? base;
  final Set<String> synchronises;

  /// Événements refusés par le serveur (409) : gardés en local, hors file d'envoi.
  final Set<String> refuses;
  final String indicateur;
  final bool autreCompte;
  final int? reponsesAjoutees;

  /// Vrai de la connexion à la première synchronisation complète : les
  /// réponses envoyées sont comptées dans [reponsesAjoutees].
  final bool fusionEnCours;

  bool get connecte => compteId != null && accessToken.isNotEmpty;

  /// Le serveur a fermé la session, sans que le joueur l'ait demandé : rien ne
  /// part plus avant une reconnexion (LUM-166).
  bool get aReconnecter => compteId != null && accessToken.isEmpty;

  static const deconnecte = SessionCompte();

  SessionCompte copyWith({
    String? compteId,
    String? proprietaire,
    String? accessToken,
    String? refreshToken,
    int? dernierSeq,
    String? base,
    Set<String>? synchronises,
    Set<String>? refuses,
    String? indicateur,
    bool? autreCompte,
    int? reponsesAjoutees,
    bool? fusionEnCours,
    bool oubliCompte = false,
    bool oubliFusion = false,
  }) => SessionCompte(
    compteId: oubliCompte ? null : compteId ?? this.compteId,
    proprietaire: proprietaire ?? this.proprietaire,
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    dernierSeq: dernierSeq ?? this.dernierSeq,
    base: base ?? this.base,
    synchronises: synchronises ?? this.synchronises,
    refuses: refuses ?? this.refuses,
    indicateur: indicateur ?? this.indicateur,
    autreCompte: autreCompte ?? this.autreCompte,
    reponsesAjoutees: oubliFusion
        ? null
        : reponsesAjoutees ?? this.reponsesAjoutees,
    fusionEnCours: fusionEnCours ?? this.fusionEnCours,
  );
}

class SessionCompteNotifier extends Notifier<SessionCompte> {
  static const _compte = 'sync_compte';
  static const _proprietaire = 'sync_proprietaire';
  static const _access = 'sync_access';
  static const _refresh = 'sync_refresh';
  static const _seq = 'sync_seq';
  static const _base = 'sync_base';
  static const _ids = 'sync_ids';
  static const _refuses = 'sync_refuses';
  static const _indicateur = 'sync_indicateur';

  /// Les préférences lues au démarrage dans `main` (`null` dans les tests :
  /// la session reste alors en mémoire), comme le thème.
  SharedPreferences? get _prefs => ref.read(preferencesProvider);

  @override
  SessionCompte build() {
    final prefs = _prefs;
    if (prefs == null) return SessionCompte.deconnecte;
    return SessionCompte(
      compteId: prefs.getString(_compte),
      proprietaire: prefs.getString(_proprietaire) ?? prefs.getString(_compte),
      accessToken: prefs.getString(_access) ?? '',
      refreshToken: prefs.getString(_refresh) ?? '',
      dernierSeq: prefs.getInt(_seq) ?? 0,
      base: prefs.getString(_base),
      synchronises: {...?prefs.getStringList(_ids)},
      refuses: {...?prefs.getStringList(_refuses)},
      indicateur: prefs.getString(_indicateur) ?? 'Non connecté',
    );
  }

  Future<void> remplacer(SessionCompte suivante) async {
    state = suivante;
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      for (final (cle, valeur) in [
        (_compte, suivante.compteId),
        (_proprietaire, suivante.proprietaire),
        (_base, suivante.base),
      ]) {
        if (valeur == null) {
          await prefs.remove(cle);
        } else {
          await prefs.setString(cle, valeur);
        }
      }
      await prefs.setString(_access, suivante.accessToken);
      await prefs.setString(_refresh, suivante.refreshToken);
      await prefs.setInt(_seq, suivante.dernierSeq);
      await prefs.setStringList(_ids, suivante.synchronises.toList());
      await prefs.setStringList(_refuses, suivante.refuses.toList());
      await prefs.setString(_indicateur, suivante.indicateur);
    } on Object {
      // Préférences indisponibles : l'état en mémoire suffit.
    }
  }

  Future<void> deconnecter() => remplacer(
    state.copyWith(
      oubliCompte: true,
      accessToken: '',
      refreshToken: '',
      indicateur: 'Non connecté',
      autreCompte: false,
      oubliFusion: true,
      fusionEnCours: false,
      refuses: {},
    ),
  );
}

final sessionCompteProvider =
    NotifierProvider<SessionCompteNotifier, SessionCompte>(
      SessionCompteNotifier.new,
    );
