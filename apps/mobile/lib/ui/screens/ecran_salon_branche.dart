import 'dart:async';
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../data/livres_provisoires.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../partie/question_partie.dart';
import '../../providers/couche_donnees.dart';
import '../../sync/client_api.dart';
import '../../sync/client_salon.dart';
import '../../sync/session_compte.dart';
import '../partie/discussion.dart';
import 'ecran_partie.dart';
import 'ecran_salon.dart';

/// Salon branché sur la session et l'API (LUM-151).
class EcranJouerBranche extends ConsumerWidget {
  const EcranJouerBranche({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionCompteProvider);
    return EcranJouerEnsemble(
      connecte: session.connecte && apiBase.isNotEmpty,
      onCompte: () => context.go('/parametres/compte'),
      onCreer: () => context.go('/jouer/creer'),
      onRejoindre: () => context.go('/jouer/rejoindre'),
    );
  }
}

class EcranCreerBranche extends ConsumerStatefulWidget {
  const EcranCreerBranche({super.key});

  @override
  ConsumerState<EcranCreerBranche> createState() => _EcranCreerBrancheState();
}

class _EcranCreerBrancheState extends ConsumerState<EcranCreerBranche> {
  String? _erreur;
  var _occupe = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionCompteProvider);
    if (!session.connecte || apiBase.isEmpty) {
      return EcranJouerEnsemble(
        connecte: false,
        onCompte: () => context.go('/parametres/compte'),
        onCreer: () {},
        onRejoindre: () {},
      );
    }
    final l10n = AppLocalizations.of(context);
    return EcranCreerPartie(
      erreur: _erreur,
      occupe: _occupe,
      onCreer: (livre, niveau, places) async {
        if (_occupe) return;
        setState(() => _occupe = true);
        try {
          final salle = await _client().creer(
            livre: livre,
            niveau: niveau,
            places: places,
          );
          if (!context.mounted) return;
          context.go('/jouer/${salle['code']}');
        } on ErreurSalon catch (erreur) {
          if (!mounted) return;
          setState(() {
            _occupe = false;
            _erreur = erreur.code == 'livre_insuffisant'
                ? l10n.jouerLivreInsuffisant
                : l10n.jouerErreur;
          });
        } on Object {
          if (!mounted) return;
          setState(() {
            _occupe = false;
            _erreur = l10n.jouerErreur;
          });
        }
      },
    );
  }

  ClientSalon _client() => ClientSalon(
    session: () => ref.read(sessionCompteProvider),
    enregistrer: (suivante) =>
        ref.read(sessionCompteProvider.notifier).remplacer(suivante),
  );
}

class EcranRejoindreBranche extends ConsumerStatefulWidget {
  const EcranRejoindreBranche({super.key});

  @override
  ConsumerState<EcranRejoindreBranche> createState() =>
      _EcranRejoindreBrancheState();
}

class _EcranRejoindreBrancheState extends ConsumerState<EcranRejoindreBranche> {
  String? _erreur;
  var _occupe = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionCompteProvider);
    if (!session.connecte || apiBase.isEmpty) {
      return EcranJouerEnsemble(
        connecte: false,
        onCompte: () => context.go('/parametres/compte'),
        onCreer: () {},
        onRejoindre: () {},
      );
    }
    final l10n = AppLocalizations.of(context);
    return EcranRejoindrePartie(
      erreur: _erreur,
      occupe: _occupe,
      onRejoindre: (code) async {
        if (_occupe) return;
        setState(() => _occupe = true);
        try {
          final salle = await _client().rejoindre(code);
          if (!context.mounted) return;
          context.go('/jouer/${salle['code']}');
        } on ErreurSalon catch (erreur) {
          if (!mounted) return;
          setState(() {
            _occupe = false;
            _erreur = _message(l10n, erreur.code);
          });
        } on Object {
          if (!mounted) return;
          setState(() {
            _occupe = false;
            _erreur = l10n.jouerErreur;
          });
        }
      },
    );
  }

  ClientSalon _client() => ClientSalon(
    session: () => ref.read(sessionCompteProvider),
    enregistrer: (suivante) =>
        ref.read(sessionCompteProvider.notifier).remplacer(suivante),
  );

  String _message(AppLocalizations l10n, String code) => switch (code) {
    'code_inconnu' => l10n.jouerCodeInconnu,
    'salle_pleine' || 'en_cours' => l10n.jouerSallePleine,
    'expiree' => l10n.jouerSalleExpiree,
    'annulee' => l10n.jouerSalleAnnulee,
    _ => l10n.jouerErreur,
  };
}

class EcranAttenteBranche extends ConsumerStatefulWidget {
  const EcranAttenteBranche({required this.code, super.key});

  final String code;

  @override
  ConsumerState<EcranAttenteBranche> createState() =>
      _EcranAttenteBrancheState();
}

class _EcranAttenteBrancheState extends ConsumerState<EcranAttenteBranche> {
  Map<String, Object?>? _salle;
  Map<String, Object?>? _jeu;
  Map<String, Verse> _versets = {};
  var _annulee = false;
  var _seul = false;
  var _envoyee = false;
  int? _indexEnvoye;
  String? _erreur;
  var _ferme = false;
  var _reprise = false;
  StreamSubscription<Object?>? _direct;
  WebSocketChannel? _canal;
  Timer? _presence;
  final _saisie = TextEditingController();
  final List<MessageSalon> _messages = [];
  Timer? _envoi;
  String? _erreurMessage;

  @override
  void initState() {
    super.initState();
    _ouvrir();
  }

  ClientSalon _client() => ClientSalon(
    session: () => ref.read(sessionCompteProvider),
    enregistrer: (suivante) =>
        ref.read(sessionCompteProvider.notifier).remplacer(suivante),
  );

  Future<void> _ouvrir() async {
    final client = _client();
    try {
      final salle = await client.lire(widget.code);
      if (!mounted || _ferme) return;
      final jeu = salle['jeu'];
      setState(() {
        _salle = salle;
        _annulee = salle['statut'] == 'annulee';
        _erreur = null;
        _reprise = false;
        if (jeu is Map) _appliquerJeu(Map<String, Object?>.from(jeu));
      });
      if (_annulee) return;
      await _chargerVersets();
      await _ecouter(client);
      _presence ??= Timer.periodic(const Duration(seconds: 20), (_) {
        _canal?.sink.add(jsonEncode({'type': 'vu'}));
      });
    } on ErreurSalon catch (erreur) {
      if (!mounted || _ferme) return;
      setState(() {
        _annulee = erreur.code == 'annulee';
        _erreur = _annulee ? null : erreur.message;
      });
    } on Object {
      if (!mounted || _ferme) return;
      setState(() => _erreur = AppLocalizations.of(context).jouerErreur);
    }
  }

  Future<void> _ecouter(ClientSalon client) async {
    await _direct?.cancel();
    final canal = client.direct(widget.code);
    _canal = canal;
    _direct = canal.stream.listen(
      (brut) {
        final message = jsonDecode('$brut');
        if (message is! Map || !mounted || _ferme) return;
        if (message['type'] == 'annulee') {
          setState(() => _annulee = true);
          return;
        }
        if (message['type'] == 'seul') {
          setState(() => _seul = true);
          return;
        }
        if (message['type'] == 'message') {
          _recevoir(message);
          return;
        }
        if (message['type'] == 'refus') {
          _finEnvoi(erreur: _refus('${message['erreur']}'));
          return;
        }
        if (message['type'] == 'question' ||
            message['type'] == 'cloture' ||
            message['type'] == 'bilan') {
          setState(() {
            _appliquerJeu(Map<String, Object?>.from(message));
            _erreur = null;
          });
          unawaited(_chargerVersets());
          return;
        }
        final salle = message['salle'];
        if (salle is Map) {
          setState(() {
            _salle = Map<String, Object?>.from(salle);
            _erreur = null;
          });
        }
      },
      onError: (_) => _coupure(),
      onDone: _coupure,
    );
  }

  void _coupure() {
    if (_ferme || _annulee || !mounted) return;
    setState(() => _erreur = AppLocalizations.of(context).jouerListeFigee);
    if (_reprise) return;
    _reprise = true;
    _ouvrir();
  }

  /// Le texte reste dans le champ jusqu'à ce que le salon le renvoie : un
  /// message refusé ou perdu n'est pas à réécrire.
  void _envoyer() {
    final texte = nettoyerMessage(_saisie.text);
    final canal = _canal;
    if (texte.isEmpty || canal == null || _envoi != null) return;
    setState(() {
      _erreurMessage = null;
      _envoi = Timer(
        const Duration(seconds: 8),
        () =>
            _finEnvoi(erreur: AppLocalizations.of(context).discussionNonEnvoye),
      );
    });
    canal.sink.add(jsonEncode({'type': 'message', 'texte': texte}));
  }

  void _finEnvoi({String? erreur}) {
    _envoi?.cancel();
    _envoi = null;
    if (!mounted || _ferme) return;
    setState(() => _erreurMessage = erreur);
  }

  void _recevoir(Map<Object?, Object?> message) {
    final recu = (
      compteId: '${message['compteId']}',
      nom: '${message['nom']}',
      texte: '${message['texte']}',
    );
    setState(() {
      _messages.add(recu);
      if (_messages.length > 100) _messages.removeAt(0);
    });
    if (recu.compteId != ref.read(sessionCompteProvider).compteId) return;
    // Ce qui a été écrit pendant l'envoi reste dans le champ.
    if (nettoyerMessage(_saisie.text) == recu.texte) _saisie.clear();
    _finEnvoi();
  }

  String _refus(String erreur) {
    final l10n = AppLocalizations.of(context);
    return switch (erreur) {
      'question_en_cours' => l10n.discussionFermee,
      'debit' => l10n.discussionDebit,
      'trop_long' => l10n.discussionTropLong,
      _ => l10n.discussionNonEnvoye,
    };
  }

  /// `null` dans une partie ouverte à tous : on ne discute pas avec des
  /// inconnus (LUM-161). Le serveur le refuse aussi.
  Widget? _discussion(SessionCompte session) {
    final salle = _salle;
    final jeu = _jeu;
    if (salle == null || salle['libre'] == true) return null;
    return Discussion(
      messages: _messages,
      moi: session.compteId ?? '',
      saisie: _saisie,
      onEnvoyer: _envoyer,
      ouverte: jeu == null
          ? salle['statut'] == 'attente'
          : jeu['type'] != 'question',
      envoi: _envoi != null,
      erreur: _erreurMessage,
    );
  }

  void _appliquerJeu(Map<String, Object?> jeu) {
    final index = (jeu['index'] as num?)?.toInt();
    if (jeu['type'] == 'question' && index != _indexEnvoye) {
      _envoyee = false;
    }
    _jeu = jeu;
  }

  Future<void> _chargerVersets() async {
    final question = questionDuJeu(_jeu);
    if (question == null) return;
    try {
      final donnees = await ref.read(coucheDonneesProvider.future);
      final ids = {
        ...question.contextVerseIds,
        ?question.passageVerseId,
      }.toList();
      final versets = await donnees.corpus.verses(ids);
      if (!mounted || _ferme) return;
      setState(() {
        _versets = {for (final verset in versets) verset.id: verset};
      });
    } on Object {
      // La question reste jouable même si le verset local manque.
    }
  }

  @override
  void dispose() {
    _ferme = true;
    _presence?.cancel();
    _envoi?.cancel();
    _saisie.dispose();
    _direct?.cancel();
    _canal?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salle = _salle;
    final session = ref.watch(sessionCompteProvider);
    final l10n = AppLocalizations.of(context);
    if (!session.connecte || apiBase.isEmpty) {
      return EcranJouerEnsemble(
        connecte: false,
        onCompte: () => context.go('/parametres/compte'),
        onCreer: () {},
        onRejoindre: () {},
      );
    }
    if (salle == null && !_annulee && _erreur == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final jeu = _jeu;
    final enPartie =
        _seul ||
        (_annulee && jeu != null) ||
        salle?['statut'] == 'enCours' ||
        salle?['statut'] == 'terminee' ||
        jeu != null;
    if (enPartie) {
      return _partie(context, session, jeu);
    }
    final presents = [
      for (final joueur in (salle?['presents'] as List? ?? const []))
        if (joueur is Map) '${joueur['nom']}',
    ];
    final ouverte = salle?['statut'] == 'attente';
    return EcranAttentePartie(
      code: '${salle?['code'] ?? widget.code}',
      presents: presents,
      attendus: (salle?['attendus'] as int?) ?? 0,
      hote: salle?['hoteId'] == session.compteId,
      annulee: _annulee || salle?['statut'] == 'annulee',
      ouverte: ouverte,
      erreur: _erreur,
      discussion: _discussion(session),
      onCopier: () => copierCode('${salle?['code'] ?? widget.code}'),
      onAnnuler: () async {
        try {
          await _client().quitter(widget.code);
          if (context.mounted) context.go('/jouer');
        } on ErreurSalon catch (erreur) {
          if (!mounted) return;
          setState(() => _erreur = erreur.message);
        } on Object {
          if (!mounted) return;
          setState(() => _erreur = l10n.jouerErreur);
        }
      },
      onCommencer: () async {
        try {
          final presents = (salle?['presents'] as List?)?.length ?? 0;
          final maj = await _client().places(widget.code, presents);
          if (!mounted) return;
          setState(() => _salle = maj);
          if (maj['statut'] == 'enCours') await _ouvrir();
        } on ErreurSalon catch (erreur) {
          if (!mounted) return;
          setState(() => _erreur = erreur.message);
        } on Object {
          if (!mounted) return;
          setState(() => _erreur = l10n.jouerErreur);
        }
      },
    );
  }

  Widget _partie(
    BuildContext context,
    SessionCompte session,
    Map<String, Object?>? jeu,
  ) {
    final salle = _salle;
    final phase = _annulee
        ? PhasePartie.annulee
        : _seul
        ? PhasePartie.seul
        : phaseDepuisJeu(jeu, envoyee: _envoyee);
    final correction = jeu?['correction'];
    final versetsCorrection = correction is Map
        ? versetsDeCorrection((correction['versets'] as List?) ?? const [])
        : const <String, Verse>{};
    final references = correction is Map
        ? [
            for (final id in (correction['references'] as List? ?? const []))
              '$id',
          ]
        : const <String>[];
    final resultats = [
      for (final ligne in (jeu?['resultats'] as List? ?? const []))
        if (ligne is Map) Map<String, Object?>.from(ligne),
    ];
    final moi = resultats
        .where((ligne) => ligne['compteId'] == session.compteId)
        .firstOrNull;
    final scoresJeu = jeu?['jeu'];
    final scores = [
      for (final ligne
          in ((scoresJeu is Map ? scoresJeu['scores'] : null) as List? ??
              const []))
        if (ligne is Map) Map<String, Object?>.from(ligne),
    ];
    final livre = '${salle?['livre'] ?? 'Mark'}';
    return EcranPartie(
      phase: phase,
      discussion: _discussion(session),
      nomLivre: nomsCourtsProvisoires[livre] ?? livre,
      question: questionDuJeu(jeu),
      position: ((jeu?['index'] as num?)?.toInt() ?? 0) + 1,
      versets: _versets,
      scores: scores,
      juste: moi?['juste'] == true,
      reponseAttendue: correction is Map
          ? '${correction['reponseAttendue'] ?? ''}'
          : null,
      versetsCorrection: versetsCorrection,
      references: references,
      resultats: resultats,
      bilan: jeu?['bilan'] is Map
          ? Map<String, Object?>.from(jeu!['bilan'] as Map)
          : null,
      onValider: (reponse) async {
        final index = (jeu?['index'] as num?)?.toInt() ?? 0;
        try {
          final recu = await _client().repondre(
            code: widget.code,
            index: index,
            reponse: Map<String, Object?>.from(reponse.toJson()),
          );
          if (!mounted) return;
          setState(() {
            _envoyee = true;
            _indexEnvoye = index;
            final suivant = recu['jeu'];
            if (suivant is Map) {
              _appliquerJeu(Map<String, Object?>.from(suivant));
            }
          });
          await _chargerVersets();
        } on ErreurSalon {
          rethrow;
        }
      },
      onQuitter: () async {
        try {
          await _client().quitter(widget.code);
        } on Object {
          // On quitte l'écran même si le serveur a déjà clos la salle.
        }
        if (context.mounted) context.go('/jouer');
      },
      onLivres: () => context.go('/livres'),
    );
  }
}
