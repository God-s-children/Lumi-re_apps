import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../data/livres_provisoires.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../partie/moteur_webrtc.dart';
import '../../partie/question_partie.dart';
import '../../partie/voix.dart';
import '../../providers/couche_donnees.dart';
import '../../sync/client_camarades.dart';
import '../../sync/client_salon.dart';
import '../../sync/session_compte.dart';
import '../../sync/synchroniseur.dart';
import '../question/vue_question.dart';
import '../camarades/camarades.dart';
import '../partie/discussion.dart';
import '../partie/temps_restant.dart';
import 'ecran_partie.dart';
import 'ecran_salon.dart';
import 'parties_ouvertes.dart';

/// Salon branché sur la session et l'API (LUM-151).
class EcranJouerBranche extends ConsumerWidget {
  const EcranJouerBranche({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionCompteProvider);
    return EcranJouerEnsemble(
      connecte: session.connecte && ref.watch(adresseApiProvider).isNotEmpty,
      onCompte: () => context.go('/parametres/compte'),
      onCreer: () => context.go('/jouer/creer'),
      onRejoindre: () => context.go('/jouer/rejoindre'),
      invitations: const InvitationsRecues(),
      ouvertes: PartiesOuvertes(
        charger: () => ref.read(clientSalonProvider).partiesOuvertes(),
        rejoindre: (code) async {
          final l10n = AppLocalizations.of(context);
          try {
            await ref.read(clientSalonProvider).rejoindre(code);
            if (context.mounted) context.go('/jouer/$code');
            return null;
          } on ErreurSalon catch (erreur) {
            return _messageSalon(l10n, erreur.code);
          } on Object {
            return l10n.jouerErreur;
          }
        },
      ),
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
    if (!session.connecte || ref.watch(adresseApiProvider).isEmpty) {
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
      onCreer: (livre, niveau, places, libre) async {
        if (_occupe) return;
        setState(() => _occupe = true);
        try {
          final salle = await _client().creer(
            livre: livre,
            niveau: niveau,
            places: places,
            libre: libre,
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

  ClientSalon _client() => ref.read(clientSalonProvider);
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
    if (!session.connecte || ref.watch(adresseApiProvider).isEmpty) {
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
            _erreur = _messageSalon(l10n, erreur.code);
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

  ClientSalon _client() => ref.read(clientSalonProvider);
}

String _messageSalon(AppLocalizations l10n, String code) => switch (code) {
  'code_inconnu' => l10n.jouerCodeInconnu,
  'salle_pleine' || 'en_cours' => l10n.jouerSallePleine,
  'expiree' => l10n.jouerSalleExpiree,
  'annulee' => l10n.jouerSalleAnnulee,
  'bloque' => l10n.camaradesImpossible,
  _ => l10n.jouerErreur,
};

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
  Timer? _reprise;
  var _essais = 0;
  StreamSubscription<Object?>? _direct;
  WebSocketChannel? _canal;
  Timer? _presence;
  final _saisie = TextEditingController();
  final List<MessageSalon> _messages = [];
  Timer? _envoi;
  String? _erreurMessage;
  late final VoixPartie _voix;
  late final AppLifecycleListener _veille;

  @override
  void initState() {
    super.initState();
    _voix = VoixPartie(
      moteur: ref.read(moteurVoixProvider),
      envoyer: (message) => _canal?.sink.add(jsonEncode(message)),
    );
    // L'application n'est plus devant : le micro se ferme.
    _veille = AppLifecycleListener(onInactive: _voix.relacher);
    // Un joueur bloqué pendant la partie : la voix ne passe pas par le
    // serveur, c'est donc ici qu'elle se coupe.
    ref.listenManual(camaradesProvider, (_, _) => _majVoix());
    _ouvrir();
  }

  /// La voix suit la salle et la question, quel que soit le message reçu.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _majVoix();
  }

  void _majVoix() {
    final moi = ref.read(sessionCompteProvider).compteId;
    final bloques = {
      for (final joueur
          in ref.read(camaradesProvider).value?.bloques ?? const [])
        joueur.compteId,
    };
    _voix.mettreAJour(
      ouverte: _discussionOuverte && !_annulee && !_seul,
      autres: {
        if (_salle case {
          'libre': != true,
          'presents': final List<Object?> presents,
        })
          for (final joueur in presents)
            if (joueur case {'compteId': final String id}
                when id != moi && !bloques.contains(id))
              id,
      },
    );
  }

  bool get _discussionOuverte {
    final jeu = _jeu;
    if (jeu == null) return _salle?['statut'] == 'attente';
    return jeu['type'] != 'question';
  }

  ClientSalon _client() => ref.read(clientSalonProvider);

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
        if (jeu is Map) _appliquerJeu(Map<String, Object?>.from(jeu));
      });
      if (_annulee) return;
      await _chargerVersets();
      // L'écran a pu être quitté entre-temps : un canal ouvert maintenant ne
      // serait jamais fermé, et le joueur resterait compté présent.
      if (!mounted || _ferme) return;
      await _ecouter(client);
      _presence ??= Timer.periodic(const Duration(seconds: 20), (_) {
        _canal?.sink.add(jsonEncode({'type': 'vu'}));
      });
    } on Object catch (erreur) {
      if (!mounted || _ferme) return;
      final salon = erreur is ErreurSalon ? erreur : null;
      // Seules ces réponses sont définitives. Une panne du serveur ou trop de
      // requêtes passent : on réessaie, comme pour une coupure.
      if (const {'annulee', 'code_inconnu', 'interdit'}.contains(salon?.code)) {
        setState(() {
          _annulee = salon!.code == 'annulee';
          _erreur = _annulee ? null : salon.message;
        });
        return;
      }
      _coupure();
      if (_salle != null) return;
      setState(
        () => _erreur =
            salon?.message ?? AppLocalizations.of(context).jouerErreur,
      );
    }
  }

  Future<void> _ecouter(ClientSalon client) async {
    unawaited(_direct?.cancel());
    final canal = client.direct(widget.code);
    _canal = canal;
    _direct = canal.stream.listen(
      (brut) {
        _essais = 0;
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
        if (const {
          'offre',
          'reponse',
          'voix_finie',
        }.contains(message['type'])) {
          _voix.recevoir(message);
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
    if (_ferme || _annulee || _finie || !mounted) return;
    // Pour les autres, ce joueur est parti : sa voix aussi.
    _voix.couper();
    setState(() => _erreur = AppLocalizations.of(context).jouerListeFigee);
    // Tant que le canal ne donne rien, on attend de plus en plus : des
    // reprises sans fin useraient les requêtes permises par le serveur.
    if (_reprise?.isActive ?? false) return;
    _reprise = Timer(Duration(seconds: 1 << math.min(_essais++, 5)), _ouvrir);
  }

  /// Le classement est arrivé : il n'y a plus rien à attendre du serveur.
  bool get _finie => _jeu?['type'] == 'bilan';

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

  /// `null` si le champ fermé dit déjà pourquoi : une erreur gardée
  /// reviendrait à la correction suivante, quand il est ouvert.
  String? _refus(String erreur) {
    final l10n = AppLocalizations.of(context);
    return switch (erreur) {
      'question_en_cours' => null,
      'debit' => l10n.discussionDebit,
      'trop_long' => l10n.discussionTropLong,
      _ => l10n.discussionNonEnvoye,
    };
  }

  /// `null` dans une partie ouverte à tous : on ne discute pas avec des
  /// inconnus (LUM-161). Le serveur le refuse aussi.
  Widget? _discussion(SessionCompte session) {
    final salle = _salle;
    if (salle == null || salle['libre'] == true) return null;
    return Discussion(
      messages: _messages,
      moi: session.compteId ?? '',
      saisie: _saisie,
      onEnvoyer: _envoyer,
      ouverte: _discussionOuverte,
      voix: _voix,
      envoi: _envoi != null,
      erreur: _erreurMessage,
    );
  }

  void _appliquerJeu(Map<String, Object?> jeu) {
    final index = (jeu['index'] as num?)?.toInt();
    if (jeu['type'] == 'question') {
      // Un message en retard : la correction de cette question est déjà là.
      if (_jeu case {'type': 'cloture', 'index': final num close}
          when close == index) {
        return;
      }
      final moi = ref.read(sessionCompteProvider).compteId;
      if (jeu case {'repondu': final List<Object?> repondu}
          when repondu.contains(moi)) {
        _envoyee = true;
        _indexEnvoye = index;
      } else if (index != _indexEnvoye) {
        _envoyee = false;
      }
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
    _veille.dispose();
    _voix.dispose();
    _presence?.cancel();
    _reprise?.cancel();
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
    if (!session.connecte || ref.watch(adresseApiProvider).isEmpty) {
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
      libre: salle?['libre'] == true,
      annulee: _annulee || salle?['statut'] == 'annulee',
      ouverte: ouverte,
      erreur: _erreur,
      suite: InviterCamarades(
        code: widget.code,
        presents: {
          for (final joueur in (salle?['presents'] as List? ?? const []))
            if (joueur is Map) '${joueur['compteId']}',
        },
      ),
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
      temps: switch (jeu) {
        {'type': 'question', 'resteMs': final num reste} => TempsRestant(
          key: ObjectKey(jeu),
          duree: Duration(milliseconds: reste.toInt()),
        ),
        _ => null,
      },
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
        final messages = ScaffoldMessenger.of(context);
        final l10n = AppLocalizations.of(context);
        final index = (jeu?['index'] as num?)?.toInt() ?? 0;
        try {
          final recu = await _client()
              .repondre(
                code: widget.code,
                index: index,
                reponse: Map<String, Object?>.from(reponse.toJson()),
              )
              .timeout(const Duration(seconds: 8));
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
        } on ErreurSalon catch (erreur) {
          messages.showSnackBar(
            SnackBar(
              content: Text(switch (erreur.code) {
                'close' => l10n.partieTropTard,
                'absent' => l10n.partieAbsent,
                _ => l10n.partieNonEnvoyee,
              }),
            ),
          );
          throw const ReponseNonEnvoyee();
        } on Object {
          // Le canal direct a déjà dit que la réponse est arrivée.
          if (_indexEnvoye == index) return;
          messages.showSnackBar(SnackBar(content: Text(l10n.partieNonEnvoyee)));
          throw const ReponseNonEnvoyee();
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
      suite: CamaradesDuBilan(
        joueurs: [
          if (jeu case {'bilan': {'lignes': final List<Object?> lignes}})
            for (final ligne in lignes)
              if (ligne
                  case {
                    'compteId': final String compteId,
                    'nom': final String nom,
                  }
                  when compteId != session.compteId)
                (compteId: compteId, nom: nom),
        ],
      ),
    );
  }
}
