import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
      onCreer: (livre, niveau, places) async {
        try {
          final salle = await _client().creer(
            livre: livre,
            niveau: niveau,
            places: places,
          );
          if (!context.mounted) return;
          context.go('/jouer/${salle['code']}');
        } on ErreurSalon catch (erreur) {
          setState(() {
            _erreur = erreur.code == 'livre_insuffisant'
                ? l10n.jouerLivreInsuffisant
                : l10n.jouerErreur;
          });
        } on Object {
          setState(() => _erreur = l10n.jouerErreur);
        }
      },
    );
  }

  ClientSalon _client() =>
      ClientSalon(session: () => ref.read(sessionCompteProvider));
}

class EcranRejoindreBranche extends ConsumerStatefulWidget {
  const EcranRejoindreBranche({super.key});

  @override
  ConsumerState<EcranRejoindreBranche> createState() =>
      _EcranRejoindreBrancheState();
}

class _EcranRejoindreBrancheState extends ConsumerState<EcranRejoindreBranche> {
  String? _erreur;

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
      onRejoindre: (code) async {
        try {
          final salle = await ClientSalon(
            session: () => ref.read(sessionCompteProvider),
          ).rejoindre(code);
          if (!context.mounted) return;
          context.go('/jouer/${salle['code']}');
        } on ErreurSalon catch (erreur) {
          setState(() => _erreur = _message(l10n, erreur.code));
        } on Object {
          setState(() => _erreur = l10n.jouerErreur);
        }
      },
    );
  }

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
  StreamSubscription<Object?>? _direct;

  @override
  void initState() {
    super.initState();
    _ouvrir();
  }

  Future<void> _ouvrir() async {
    final client = ClientSalon(session: () => ref.read(sessionCompteProvider));
    try {
      final salle = await client.lire(widget.code);
      if (!mounted) return;
      setState(() {
        _salle = salle;
        _annulee = salle['statut'] == 'annulee';
      });
      final canal = client.direct(widget.code);
      _direct = canal.stream.listen((brut) {
        final message = jsonDecode('$brut');
        if (message is! Map || !mounted) return;
        if (message['type'] == 'annulee') {
          setState(() => _annulee = true);
          return;
        }
        final salle = message['salle'];
        if (salle is Map) {
          setState(() => _salle = Map<String, Object?>.from(salle));
        }
      });
    } on Object {
      if (mounted) setState(() => _annulee = true);
    }
  }

  @override
  void dispose() {
    _direct?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salle = _salle;
    final session = ref.watch(sessionCompteProvider);
    if (!session.connecte || apiBase.isEmpty) {
      return EcranJouerEnsemble(
        connecte: false,
        onCompte: () => context.go('/parametres/compte'),
        onCreer: () {},
        onRejoindre: () {},
      );
    }
    if (salle == null && !_annulee) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final presents = [
      for (final joueur in (salle?['presents'] as List? ?? const []))
        if (joueur is Map) '${joueur['nom']}',
    ];
    return EcranAttentePartie(
      code: '${salle?['code'] ?? widget.code}',
      presents: presents,
      attendus: (salle?['attendus'] as int?) ?? 0,
      hote: salle?['hoteId'] == session.compteId,
      annulee: _annulee || salle?['statut'] == 'annulee',
      onCopier: () => copierCode('${salle?['code'] ?? widget.code}'),
      onAnnuler: () async {
        await ClientSalon(session: () => ref.read(sessionCompteProvider))
            .quitter(widget.code);
        if (context.mounted) context.go('/jouer');
      },
      onCommencer: () async {
        final presents = (salle?['presents'] as List?)?.length ?? 0;
        final maj = await ClientSalon(
          session: () => ref.read(sessionCompteProvider),
        ).places(widget.code, presents);
        if (mounted) setState(() => _salle = maj);
      },
    );
  }
}
