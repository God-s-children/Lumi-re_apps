import 'dart:async';

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../livre/etat_livre.dart';
import '../../providers/calcul.dart';
import '../../providers/couche_donnees.dart';
import '../../providers/jeu.dart';
import '../../providers/livre.dart';
import '../../providers/outils_test.dart';
import '../../series/session_serie.dart';
import '../../sync/pilote_sync.dart';
import '../bilan/vue_bilan.dart';
import '../question/vue_question.dart';
import '../widgets/indicateur_calcul.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/raccourcis_clavier.dart';
import '../widgets/titre_barre.dart';

/// Série de questions d'un niveau (route `/livre/:id/niveau/:n/serie`,
/// LUM-097), avec le retour après chaque question et le bilan de fin
/// (LUM-098).
class EcranSerie extends ConsumerStatefulWidget {
  const EcranSerie({
    required this.idLivre,
    required this.nomLivre,
    required int this.niveau,
    super.key,
  });

  /// La série de révision du livre (route `/livre/:id/revision`, LUM-099) :
  /// le même écran, sur les versets arrivés à échéance.
  const EcranSerie.revision({
    required this.idLivre,
    required this.nomLivre,
    super.key,
  }) : niveau = null;

  final String idLivre;

  /// Nom court affiché, par exemple « Marc ».
  final String nomLivre;

  /// Le niveau de la série de découverte ; `null` pour une révision.
  final int? niveau;

  @override
  ConsumerState<EcranSerie> createState() => _EcranSerieState();
}

class _EcranSerieState extends ConsumerState<EcranSerie> {
  /// `null` tant que la série se prépare.
  Future<SessionSerie?>? _ouverture;
  SessionSerie? _session;

  /// Révision qui n'a pas pu s'ouvrir alors que des versets sont dus : le
  /// générateur n'a pas de question nouvelle à poser sur eux (GEN-09).
  bool _revisionSansQuestion = false;

  /// Niveau encore verrouillé, demandé par son adresse.
  bool _verrouille = false;

  /// Vrai pendant le passage à la question suivante : un second appui,
  /// facile au clavier, en sauterait une. (Une réponse envoyée deux fois est
  /// arrêtée plus tôt, par [VueQuestion].)
  bool _enPassage = false;

  @override
  void initState() {
    super.initState();
    _ouverture = _ouvrir();
  }

  Future<SessionSerie?> _ouvrir() async {
    final donnees = await ref.read(coucheDonneesProvider.future);
    final generateur = ref.read(generateurProvider);
    final validateur = await ref.read(validateurProvider.future);
    final encouragements = await ref.read(encouragementsProvider.future);
    final executeur = ref.read(executeurProvider);
    final horloge = ref.read(horlogeProvider);
    final niveau = widget.niveau;
    final session = niveau == null
        ? await SessionSerie.ouvrirRevision(
            donnees: donnees,
            generateur: generateur,
            validateur: validateur,
            encouragements: encouragements,
            executeur: executeur,
            maintenant: horloge,
            idLivre: widget.idLivre,
          )
        : await SessionSerie.ouvrir(
            donnees: donnees,
            generateur: generateur,
            validateur: validateur,
            encouragements: encouragements,
            executeur: executeur,
            maintenant: horloge,
            idLivre: widget.idLivre,
            niveau: niveau,
          );
    // Pas de révision : parce qu'il n'y a pas assez de versets dus, ou parce
    // qu'il n'y a plus de question nouvelle ? Le message doit dire vrai.
    // Et pas de découverte : niveau épuisé, ou encore verrouillé ?
    final livre = session == null
        ? await chargerEtatLivre(donnees, widget.idLivre, maintenant: horloge())
        : null;
    final sansQuestion =
        livre != null && niveau == null && livre.revisionProposee;
    final verrouille =
        livre != null &&
        livre.niveaux.any(
          (n) => n.niveau == niveau && n.etat == LevelState.locked,
        );
    // La barre du haut (bouton « Abandonner ») dépend aussi de la session.
    if (mounted) {
      setState(() {
        _session = session;
        _revisionSansQuestion = sansQuestion;
        _verrouille = verrouille;
      });
      _journalChange();
    }
    return session;
  }

  /// Le journal vient de changer (série commencée, réponse, fin, abandon) :
  /// l'écran livre, resté dessous, relira son état (LUM-096), et le
  /// catalogue ses pourcentages (LUM-095).
  void _journalChange() {
    // La synchronisation attend pendant une question et part à la fin de la
    // série (LUM-145).
    final enQuestion = _session != null && !_session!.finie;
    ref.read(questionEnCoursProvider.notifier).definir(enQuestion);
    if (_session?.finie ?? false) {
      ref.read(demandeSyncProvider.notifier).maintenant();
    }
    ref
      ..invalidate(etatDuLivreProvider(widget.idLivre))
      ..invalidate(revisionsProposeesProvider)
      ..invalidate(catalogueProvider);
  }

  Future<void> _valider(UserAnswer reponse) async {
    await _session!.valider(reponse);
    if (mounted) {
      setState(() {});
      _journalChange();
    }
  }

  Future<void> _suivante() async {
    if (_enPassage) return;
    _enPassage = true;
    try {
      await _session!.suivante();
    } finally {
      _enPassage = false;
    }
    if (mounted) {
      setState(() {});
      _journalChange();
    }
  }

  /// Échap (LUM-104) : quitte la série, après confirmation si elle est en
  /// cours, ou revient au livre si elle est finie.
  bool _touche(KeyDownEvent touche) {
    if (touche.logicalKey != LogicalKeyboardKey.escape) return false;
    final session = _session;
    if (session != null && !session.finie) {
      unawaited(_abandonner());
    } else {
      context.go('/livre/${widget.idLivre}');
    }
    return true;
  }

  Future<void> _abandonner() async {
    final l10n = AppLocalizations.of(context);
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.questionAbandonnerTitre),
        content: Text(l10n.questionAbandonnerTexte),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.questionContinuer),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.questionAbandonnerConfirmer),
          ),
        ],
      ),
    );
    if (confirme != true) return;
    await _session!.abandonner();
    if (!mounted) return;
    _journalChange();
    context.go('/livre/${widget.idLivre}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = _session;
    final enJeu = session != null && !session.finie;
    final croix = MediaQuery.textScalerOf(context).scale(16) > 20;
    return RaccourcisClavier(
      onTouche: _touche,
      child: Scaffold(
        appBar: barreTitre(
          context,
          widget.niveau == null
              ? l10n.revisionTitre(widget.nomLivre)
              : l10n.serieTitre(widget.nomLivre, widget.niveau!),
          placeActions: !enJeu
              ? 0
              : croix
              ? 48
              : 140,
          bottom: const IndicateurCalcul(),
          actions: [
            // Texte agrandi : une croix, pour laisser sa place au titre.
            if (enJeu && croix)
              IconButton(
                onPressed: _abandonner,
                tooltip: l10n.questionAbandonner,
                icon: const Icon(Icons.close),
              )
            else if (enJeu)
              TextButton(
                onPressed: _abandonner,
                child: Text(l10n.questionAbandonner),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: FutureBuilder<SessionSerie?>(
            future: _ouverture,
            builder: (context, etat) {
              if (etat.hasError) throw etat.error!;
              if (etat.connectionState != ConnectionState.done) {
                return Center(child: Text(l10n.serieChargement));
              }
              final s = etat.data;
              if (s == null) {
                return _fin(
                  _verrouille
                      ? l10n.serieVerrouillee(passedSeriesToUnlockNextLevel)
                      : widget.niveau != null
                      ? l10n.serieEpuisee
                      : _revisionSansQuestion
                      ? l10n.revisionSansQuestion
                      : l10n.revisionIndisponible(reviewMinDueItems),
                );
              }
              if (s.bilan case final bilan?) {
                return VueBilan(
                  report: bilan,
                  bookName: widget.nomLivre,
                  messages: s.encouragementsBilan,
                  onBack: () => context.go('/livre/${widget.idLivre}'),
                );
              }
              if (s.finie || s.toutesRepondues) {
                return _fin(
                  l10n.serieTerminee(s.justes, s.serie.questions.length),
                );
              }
              return VueQuestion(
                question: s.question,
                position: s.index + 1,
                total: s.serie.questions.length,
                verses: s.versets,
                bookName: widget.nomLivre,
                result: s.resultat,
                encouragement: s.encouragement?.text,
                isLast: s.derniere,
                onValidate: _valider,
                onNext: _suivante,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fin(String texte) => Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: largeurContenuMax),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            texte,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/livre/${widget.idLivre}'),
            child: Text(AppLocalizations.of(context).serieRetourLivre),
          ),
        ],
      ),
    ),
  );
}
