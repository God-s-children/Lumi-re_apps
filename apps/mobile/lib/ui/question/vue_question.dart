import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import 'reponse_choix.dart';
import 'reponse_ordre.dart';
import 'reponse_saisie.dart';
import 'reponse_vrai_faux.dart';

/// Une question à l'écran (LUM-097, CLI-01) : l'énoncé, le passage avec ses
/// trous, les versets de contexte en gris, le mode de réponse, puis, une
/// fois la réponse validée, le retour (juste ou faux, réponse attendue,
/// versets complets avec leur référence).
///
/// La référence des versets reste cachée tant que la question n'a pas de
/// réponse : elle donnerait la solution (patron CHAPITRE, par exemple).
class VueQuestion extends StatefulWidget {
  const VueQuestion({
    required this.question,
    required this.position,
    required this.total,
    required this.verses,
    required this.bookName,
    required this.onValidate,
    this.result,
    this.onNext,
    this.isLast = false,
    super.key,
  });

  final Question question;

  /// Rang de la question dans la série, à partir de 1.
  final int position;
  final int total;

  /// Les versets de la question (passage, contexte, supports), par
  /// identifiant.
  final Map<String, Verse> verses;

  /// Nom court du livre, pour les références (« Marc 4:40 »).
  final String bookName;

  /// Appelé quand l'utilisateur valide sa réponse.
  final ValueChanged<UserAnswer> onValidate;

  /// Le résultat, une fois la réponse validée ; `null` avant.
  final ValidationResult? result;

  /// Passe à la question suivante (ou au bilan, si [isLast]).
  final VoidCallback? onNext;
  final bool isLast;

  @override
  State<VueQuestion> createState() => _VueQuestionState();
}

class _VueQuestionState extends State<VueQuestion> {
  int? _choix;
  late List<TextEditingController> _saisies;
  late List<int> _ordre;

  @override
  void initState() {
    super.initState();
    _preparer();
  }

  @override
  void didUpdateWidget(VueQuestion old) {
    super.didUpdateWidget(old);
    if (old.question.fingerprint != widget.question.fingerprint) {
      _liberer();
      _preparer();
    }
  }

  void _preparer() {
    final key = widget.question.answerKey;
    _choix = null;
    // Chaque frappe met à jour l'état du bouton « Valider ».
    _saisies = [
      if (key is TypingAnswerKey)
        for (var i = 0; i < key.blanks.length; i++)
          TextEditingController()..addListener(_rafraichir),
    ];
    _ordre = key is OrderingAnswerKey
        ? [for (var i = 0; i < key.items.length; i++) i]
        : const [];
  }

  void _rafraichir() {
    if (mounted) setState(() {});
  }

  void _liberer() {
    for (final c in _saisies) {
      c.dispose();
    }
  }

  @override
  void dispose() {
    _liberer();
    super.dispose();
  }

  bool get _repondu => widget.result != null;

  /// La réponse en cours, ou `null` si elle n'est pas encore complète.
  UserAnswer? get _reponse => switch (widget.question.answerKey) {
    ChoiceAnswerKey() =>
      _choix == null ? null : UserAnswer.choice(choiceIndex: _choix!),
    TypingAnswerKey() =>
      _saisies.every((c) => c.text.trim().isEmpty)
          ? null
          : UserAnswer.typing(blanks: [for (final c in _saisies) c.text]),
    OrderingAnswerKey() => UserAnswer.ordering(order: _ordre),
    TrueFalseAnswerKey() => null, // validée directement par les boutons
  };

  void _valider() {
    final r = _reponse;
    if (r != null && !_repondu) widget.onValidate(r);
  }

  String _reference(Verse v) =>
      AppLocalizations.of(context)
          .questionReference(widget.bookName, v.chapter, v.number);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = widget.question;
    final theme = Theme.of(context);
    final gris = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.questionProgression(widget.position, widget.total),
          style: theme.textTheme.labelLarge,
        ),
        LinearProgressIndicator(value: widget.position / widget.total),
        const SizedBox(height: 16),
        Text(q.prompt, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ..._passage(gris),
        const SizedBox(height: 16),
        _modeDeReponse(),
        const SizedBox(height: 16),
        if (!_repondu && q.answerKey is! TrueFalseAnswerKey)
          FilledButton(
            onPressed: _reponse == null ? null : _valider,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
            ),
            child: Text(l10n.questionValider),
          ),
        if (_repondu) ..._retour(widget.result!),
      ],
    );
  }

  /// Le passage et son contexte, dans l'ordre du texte.
  List<Widget> _passage(Color gris) {
    final q = widget.question;
    final ids = {...q.contextVerseIds, ?q.passageVerseId}.toList()
      ..sort((a, b) {
        final va = widget.verses[a];
        final vb = widget.verses[b];
        if (va == null || vb == null) return a.compareTo(b);
        final c = va.chapter.compareTo(vb.chapter);
        return c != 0 ? c : va.number.compareTo(vb.number);
      });
    return [
      for (final id in ids)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: id == q.passageVerseId
              ? _versetAvecTrous()
              : Text(
                  widget.verses[id]?.text ?? '',
                  style: TextStyle(color: gris),
                ),
        ),
    ];
  }

  Widget _versetAvecTrous() {
    final q = widget.question;
    final plusieurs = q.blankCount > 1;
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodyLarge,
        children: [
          for (final s in q.passage)
            switch (s) {
              TextSegment(:final text) => TextSpan(text: text),
              BlankSegment(:final blankIndex) => TextSpan(
                text: plusieurs ? ' ____ (${blankIndex + 1}) ' : ' ____ ',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            },
        ],
      ),
    );
  }

  Widget _modeDeReponse() {
    final key = widget.question.answerKey;
    return switch (key) {
      ChoiceAnswerKey(:final choices, :final correctIndex) => ReponseChoix(
        choices: choices,
        selected: _choix,
        correctIndex: _repondu ? correctIndex : null,
        onSelected: _repondu ? null : (i) => setState(() => _choix = i),
      ),
      TypingAnswerKey() => ReponseSaisie(
        controllers: _saisies,
        enabled: !_repondu,
        onSubmit: () {
          setState(() {});
          _valider();
        },
      ),
      OrderingAnswerKey(:final items) => ReponseOrdre(
        items: items,
        order: _ordre,
        onChanged: _repondu ? null : (o) => setState(() => _ordre = o),
      ),
      TrueFalseAnswerKey() => ReponseVraiFaux(
        onAnswer: _repondu
            ? null
            : (v) => widget.onValidate(UserAnswer.trueFalse(value: v)),
      ),
    };
  }

  /// Après la réponse : juste ou faux, la réponse attendue, les mots
  /// manquants, et les versets entiers avec leur référence (VAL-07).
  List<Widget> _retour(ValidationResult r) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final juste = r.status == AnswerStatus.correct;
    return [
      Card(
        color: juste
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                juste ? l10n.questionJuste : l10n.questionFausse,
                style: theme.textTheme.titleMedium,
              ),
              if (!juste) ...[
                const SizedBox(height: 4),
                Text(l10n.questionReponseAttendue(r.expectedAnswer)),
                if (r.missingWords.isNotEmpty)
                  Text(l10n.questionMotsManquants(r.missingWords.join(', '))),
              ],
              const SizedBox(height: 12),
              for (final id in r.referenceVerseIds)
                if (widget.verses[id] case final v?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${_reference(v)}  ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: v.text),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: widget.onNext,
        autofocus: true,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
        ),
        child: Text(
          widget.isLast ? l10n.questionVoirBilan : l10n.questionSuivante,
        ),
      ),
    ];
  }
}
