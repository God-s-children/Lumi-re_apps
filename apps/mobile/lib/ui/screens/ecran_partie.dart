import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../partie/question_partie.dart';
import '../partie/discussion.dart';
import '../partie/temps_restant.dart';
import '../question/carte_retour.dart';
import '../question/vue_question.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/titre_barre.dart';

/// Phase affichée pendant une partie (LUM-152).
enum PhasePartie { question, envoyee, cloture, bilan, seul, annulee }

/// Écran de partie : question, attente, correction, classement.
class EcranPartie extends StatelessWidget {
  const EcranPartie({
    required this.phase,
    required this.nomLivre,
    required this.onQuitter,
    required this.onLivres,
    this.question,
    this.position = 1,
    this.versets = const {},
    this.scores = const [],
    this.juste,
    this.reponseAttendue,
    this.versetsCorrection = const {},
    this.references = const [],
    this.resultats = const [],
    this.bilan,
    this.onValider,
    this.suite,
    this.discussion,
    this.temps,
    super.key,
  });

  final PhasePartie phase;
  final String nomLivre;
  final Question? question;
  final int position;
  final Map<String, Verse> versets;
  final List<Map<String, Object?>> scores;
  final bool? juste;
  final String? reponseAttendue;
  final Map<String, Verse> versetsCorrection;
  final List<String> references;
  final List<Map<String, Object?>> resultats;
  final Map<String, Object?>? bilan;
  final Future<void> Function(UserAnswer reponse)? onValider;
  final VoidCallback onQuitter;
  final VoidCallback onLivres;

  /// Sous le classement : les autres joueurs (LUM-155).
  final Widget? suite;

  /// En bas de l'écran (LUM-153).
  final Widget? discussion;

  /// Toujours visible au-dessus de la question, puis de l'attente (LUM-169).
  final TempsRestant? temps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Le clavier d'une réponse à écrire prend déjà la moitié du téléphone.
    final cachee = switch (phase) {
      PhasePartie.annulee || PhasePartie.seul => true,
      PhasePartie.question => MediaQuery.viewInsetsOf(context).bottom > 0,
      _ => false,
    };
    return Scaffold(
      appBar: barreTitre(context, l10n.jouerEnsemble),
      body: SafeArea(
        top: false,
        child: avecDiscussion(switch (phase) {
          PhasePartie.annulee => _message(context, l10n.jouerAnnulee),
          PhasePartie.seul => _message(context, l10n.partieSeul),
          PhasePartie.bilan => _bilan(context),
          PhasePartie.envoyee => _avecTemps(_attente(context)),
          PhasePartie.cloture => _cloture(context),
          PhasePartie.question => _avecTemps(_question()),
        }, cachee ? null : discussion),
      ),
    );
  }

  Widget _avecTemps(Widget contenu) => temps == null
      ? contenu
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: temps,
            ),
            Expanded(child: contenu),
          ],
        );

  Widget _question() {
    final actuelle = question;
    if (actuelle == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return VueQuestion(
      question: actuelle,
      position: position,
      total: questionsParPartie,
      verses: versets,
      bookName: nomLivre,
      onValidate: onValider ?? (_) {},
    );
  }

  Widget _attente(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LargeurLisible(
      builder: (context, marges) => ListView(
        padding: marges.add(const EdgeInsets.all(16)),
        children: [
          Text(
            l10n.partieReponseEnvoyee,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          ..._scores(context, scores),
        ],
      ),
    );
  }

  Widget _cloture(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resultat = ValidationResult(
      status: juste == true ? AnswerStatus.correct : AnswerStatus.incorrect,
      expectedAnswer: reponseAttendue ?? '',
      referenceVerseIds: references,
    );
    return LargeurLisible(
      builder: (context, marges) => ListView(
        padding: marges.add(const EdgeInsets.all(16)),
        children: [
          // Avant la carte : quatre versets à relire pousseraient les scores
          // sous le bas d'un téléphone, et la correction ne dure que 8 secondes.
          for (final ligne in resultats)
            Text(
              '${ligne['nom']} : ${ligne['juste'] == true ? l10n.partieJuste : l10n.partieRate} · ${l10n.partieScore('${ligne['nom']}', (ligne['score'] as num?)?.toInt() ?? 0)}',
            ),
          const SizedBox(height: 16),
          CarteRetour(
            result: resultat,
            verses: versetsCorrection,
            reference: (verset) =>
                l10n.questionReference(nomLivre, verset.chapter, verset.number),
            answerShown: false,
          ),
        ],
      ),
    );
  }

  Widget _bilan(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lignes = (bilan?['lignes'] as List?) ?? const [];
    return LargeurLisible(
      builder: (context, marges) => ListView(
        padding: marges.add(const EdgeInsets.all(16)),
        children: [
          Text(
            '${bilan?['phrase'] ?? ''}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          for (final ligne in lignes)
            if (ligne is Map)
              Text(
                l10n.partieRang(
                  (ligne['rang'] as num?)?.toInt() ?? 0,
                  '${ligne['nom']}',
                  (ligne['score'] as num?)?.toInt() ?? 0,
                ),
              ),
          if (suite != null) ...[const SizedBox(height: 24), suite!],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: onLivres,
            child: Text(l10n.partieRetourLivres),
          ),
        ],
      ),
    );
  }

  Widget _message(BuildContext context, String texte) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(texte, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onQuitter, child: Text(l10n.partieQuitter)),
          ],
        ),
      ),
    );
  }

  List<Widget> _scores(
    BuildContext context,
    List<Map<String, Object?>> lignes,
  ) {
    final l10n = AppLocalizations.of(context);
    return [
      for (final ligne in lignes)
        Text(
          l10n.partieScore(
            '${ligne['nom']}',
            (ligne['score'] as num?)?.toInt() ?? 0,
          ),
        ),
    ];
  }
}

/// Lit le message `jeu` du serveur.
PhasePartie phaseDepuisJeu(Map<String, Object?>? jeu, {required bool envoyee}) {
  final type = jeu?['type'];
  if (type == 'bilan') return PhasePartie.bilan;
  if (type == 'cloture') return PhasePartie.cloture;
  if (type == 'seul') return PhasePartie.seul;
  if (type == 'question' && envoyee) return PhasePartie.envoyee;
  return PhasePartie.question;
}

Question? questionDuJeu(Map<String, Object?>? jeu) {
  if (jeu == null || jeu['type'] != 'question') return null;
  final publique = jeu['question'];
  if (publique is! Map) return null;
  return questionDepuisPublique(
    Map<String, Object?>.from(publique),
    index: (jeu['index'] as num?)?.toInt() ?? 0,
  );
}
