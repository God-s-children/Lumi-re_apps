import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../providers/couche_donnees.dart';
import '../../providers/jeu.dart';
import '../../providers/livre.dart';
import '../../series/session_serie.dart';
import '../bilan/vue_bilan.dart';
import '../question/vue_question.dart';

/// Série de questions d'un niveau (route `/livre/:id/niveau/:n/serie`,
/// LUM-097), avec le retour après chaque question et le bilan de fin
/// (LUM-098).
class EcranSerie extends ConsumerStatefulWidget {
  const EcranSerie({
    required this.idLivre,
    required this.nomLivre,
    required this.niveau,
    super.key,
  });

  final String idLivre;

  /// Nom court affiché, par exemple « Marc ».
  final String nomLivre;
  final int niveau;

  @override
  ConsumerState<EcranSerie> createState() => _EcranSerieState();
}

class _EcranSerieState extends ConsumerState<EcranSerie> {
  /// `null` tant que la série se prépare.
  Future<SessionSerie?>? _ouverture;
  SessionSerie? _session;

  @override
  void initState() {
    super.initState();
    _ouverture = _ouvrir();
  }

  Future<SessionSerie?> _ouvrir() async {
    final session = await SessionSerie.ouvrir(
      donnees: await ref.read(coucheDonneesProvider.future),
      generateur: ref.read(generateurProvider),
      validateur: await ref.read(validateurProvider.future),
      encouragements: await ref.read(encouragementsProvider.future),
      idLivre: widget.idLivre,
      niveau: widget.niveau,
    );
    // La barre du haut (bouton « Abandonner ») dépend aussi de la session.
    if (mounted) {
      setState(() => _session = session);
      _journalChange();
    }
    return session;
  }

  /// Le journal vient de changer (série commencée, réponse, fin, abandon) :
  /// l'écran livre, resté dessous, relira son état (LUM-096).
  void _journalChange() => ref.invalidate(etatDuLivreProvider(widget.idLivre));

  Future<void> _valider(UserAnswer reponse) async {
    await _session!.valider(reponse);
    if (mounted) {
      setState(() {});
      _journalChange();
    }
  }

  Future<void> _suivante() async {
    await _session!.suivante();
    if (mounted) {
      setState(() {});
      _journalChange();
    }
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.serieTitre(widget.nomLivre, widget.niveau)),
        actions: [
          if (enJeu)
            TextButton(
              onPressed: _abandonner,
              child: Text(l10n.questionAbandonner),
            ),
        ],
      ),
      body: FutureBuilder<SessionSerie?>(
        future: _ouverture,
        builder: (context, etat) {
          if (etat.hasError) throw etat.error!;
          if (etat.connectionState != ConnectionState.done) {
            return Center(child: Text(l10n.serieChargement));
          }
          final s = etat.data;
          if (s == null) return _fin(l10n.serieEpuisee);
          if (s.bilan case final bilan?) {
            return VueBilan(
              report: bilan,
              bookName: widget.nomLivre,
              messages: s.encouragementsBilan,
              onBack: () => context.go('/livre/${widget.idLivre}'),
            );
          }
          if (s.finie || s.toutesRepondues) {
            return _fin(l10n.serieTerminee(s.justes, s.serie.questions.length));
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
    );
  }

  Widget _fin(String texte) => Center(
    child: Padding(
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
