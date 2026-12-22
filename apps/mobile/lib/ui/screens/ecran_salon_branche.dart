import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../sync/client_api.dart';
import '../../sync/client_salon.dart';
import '../../sync/session_compte.dart';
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
  var _annulee = false;
  String? _erreur;
  var _ferme = false;
  var _reprise = false;
  StreamSubscription<Object?>? _direct;
  WebSocketChannel? _canal;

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
      setState(() {
        _salle = salle;
        _annulee = salle['statut'] == 'annulee';
        _erreur = null;
      });
      if (_annulee) return;
      await _ecouter(client);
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

  @override
  void dispose() {
    _ferme = true;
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
          if (mounted) setState(() => _salle = maj);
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
}
