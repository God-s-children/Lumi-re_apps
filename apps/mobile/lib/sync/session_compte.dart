import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Session locale du compte (LUM-146). Vide tant que personne n'est connecté :
/// l'application reste utilisable.
class SessionCompte {
  const SessionCompte({
    this.compteId,
    this.accessToken = '',
    this.refreshToken = '',
    this.dernierSeq = 0,
    this.synchronises = const {},
    this.indicateur = 'Non connecté',
    this.autreCompte = false,
    this.reponsesAjoutees,
  });

  final String? compteId;
  final String accessToken;
  final String refreshToken;
  final int dernierSeq;
  final Set<String> synchronises;
  final String indicateur;
  final bool autreCompte;
  final int? reponsesAjoutees;

  bool get connecte => compteId != null && accessToken.isNotEmpty;

  static const deconnecte = SessionCompte();

  SessionCompte copyWith({
    String? compteId,
    String? accessToken,
    String? refreshToken,
    int? dernierSeq,
    Set<String>? synchronises,
    String? indicateur,
    bool? autreCompte,
    int? reponsesAjoutees,
    bool oubliCompte = false,
    bool oubliFusion = false,
  }) => SessionCompte(
    compteId: oubliCompte ? null : compteId ?? this.compteId,
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    dernierSeq: dernierSeq ?? this.dernierSeq,
    synchronises: synchronises ?? this.synchronises,
    indicateur: indicateur ?? this.indicateur,
    autreCompte: autreCompte ?? this.autreCompte,
    reponsesAjoutees: oubliFusion
        ? null
        : reponsesAjoutees ?? this.reponsesAjoutees,
  );
}

class SessionCompteNotifier extends Notifier<SessionCompte> {
  static const _compte = 'sync_compte';
  static const _access = 'sync_access';
  static const _refresh = 'sync_refresh';
  static const _seq = 'sync_seq';
  static const _ids = 'sync_ids';
  static const _indicateur = 'sync_indicateur';

  SharedPreferences? _prefs;

  @override
  SessionCompte build() {
    _charger();
    return SessionCompte.deconnecte;
  }

  Future<void> _charger() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      _prefs = prefs;
      state = SessionCompte(
        compteId: prefs.getString(_compte),
        accessToken: prefs.getString(_access) ?? '',
        refreshToken: prefs.getString(_refresh) ?? '',
        dernierSeq: prefs.getInt(_seq) ?? 0,
        synchronises: {...?prefs.getStringList(_ids)},
        indicateur: prefs.getString(_indicateur) ?? 'Non connecté',
      );
    } on Object {
      state = SessionCompte.deconnecte;
    }
  }

  Future<void> remplacer(SessionCompte suivante) async {
    state = suivante;
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      _prefs = prefs;
      if (suivante.compteId == null) {
        await prefs.remove(_compte);
      } else {
        await prefs.setString(_compte, suivante.compteId!);
      }
      await prefs.setString(_access, suivante.accessToken);
      await prefs.setString(_refresh, suivante.refreshToken);
      await prefs.setInt(_seq, suivante.dernierSeq);
      await prefs.setStringList(_ids, suivante.synchronises.toList());
      await prefs.setString(_indicateur, suivante.indicateur);
    } on Object {
      // Les tests n'ont pas le canal des préférences : l'état en mémoire suffit.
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
    ),
  );
}

final sessionCompteProvider =
    NotifierProvider<SessionCompteNotifier, SessionCompte>(
      SessionCompteNotifier.new,
    );
