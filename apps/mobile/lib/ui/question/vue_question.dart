import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import 'carte_retour.dart';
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
    this.encouragement,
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

  /// L'encouragement affiché avec le retour (LUM-098), s'il y en a un.
  final String? encouragement;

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

  final ScrollController _defilement = ScrollController();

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
      // Une nouvelle question se lit depuis le haut. Après l'image : déplacer
      // la vue pendant la construction préviendrait la barre de titre, qui
      // n'a pas le droit de se redessiner à ce moment-là.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _defilement.hasClients) _defilement.jumpTo(0);
      });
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
    _defilement.dispose();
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

  /// Entrée valide la réponse, ou passe à la suite (LUM-104).
  ///
  /// Si un bouton a le focus (choix, flèche, Valider), c'est lui qui
  /// reçoit Entrée : le raccourci ne doit pas l'empêcher de s'activer.
  void _entree() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx != null) {
      final action = Actions.maybeFind<ActivateIntent>(ctx);
      if (action != null && action.isEnabled(const ActivateIntent())) {
        Actions.invoke(ctx, const ActivateIntent());
        return;
      }
    }
    if (_repondu) {
      widget.onNext?.call();
    } else {
      _valider();
    }
  }

  /// Les touches 1 à 5 choisissent une réponse (LUM-104).
  void _chiffre(int index) {
    if (_repondu || widget.question.answerKey is! ChoiceAnswerKey) return;
    final choix = widget.question.answerKey as ChoiceAnswerKey;
    if (index >= choix.choices.length) return;
    setState(() => _choix = index);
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

    // Une colonne entière plutôt qu'une liste paresseuse : le retour existe
    // dès la réponse, même hors de l'écran, et peut y être amené.
    // Écrire un verset entier : Entrée passe à la ligne. Le bouton
    // « Valider » envoie la réponse.
    final ecrire = q.patternId == PatternId.writeVerse && !_repondu;
    return CallbackShortcuts(
      bindings: {
        if (!ecrire) const SingleActivator(LogicalKeyboardKey.enter): _entree,
        if (!ecrire)
          const SingleActivator(LogicalKeyboardKey.numpadEnter): _entree,
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (context.canPop()) context.pop();
        },
        const SingleActivator(LogicalKeyboardKey.digit1): () => _chiffre(0),
        const SingleActivator(LogicalKeyboardKey.digit2): () => _chiffre(1),
        const SingleActivator(LogicalKeyboardKey.digit3): () => _chiffre(2),
        const SingleActivator(LogicalKeyboardKey.digit4): () => _chiffre(3),
        const SingleActivator(LogicalKeyboardKey.digit5): () => _chiffre(4),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _defilement,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.questionProgression(widget.position, widget.total),
                      style: theme.textTheme.labelLarge,
                    ),
                    LinearProgressIndicator(
                      value: widget.position / widget.total,
                    ),
                    const SizedBox(height: 12),
                    Text(q.prompt, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    ..._passage(),
                    if (q.contextVerseIds.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: const EdgeInsets.only(bottom: 8),
                        title: Text(l10n.questionContexte),
                        children: _contexte(gris),
                      ),
                    ],
                    const SizedBox(height: 8),
                    _modeDeReponse(),
                  ],
                ),
              ),
            ),
            if (_repondu)
              CarteRetour(
                key: ValueKey(q.fingerprint),
                result: widget.result!,
                verses: widget.verses,
                reference: _reference,
                encouragement: widget.encouragement,
                onNext: widget.onNext,
                isLast: widget.isLast,
              ),
            if (!_repondu && q.answerKey is! TrueFalseAnswerKey)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: FilledButton(
                    onPressed: _reponse == null ? null : _valider,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.disabled)
                            ? const Color(0xFFE5E5E5)
                            : const Color(0xFF58A700),
                      ),
                      foregroundColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.disabled)
                            ? const Color(0xFFAFAFAF)
                            : Colors.white,
                      ),
                      minimumSize: const WidgetStatePropertyAll(
                        Size.fromHeight(48),
                      ),
                      shape: const WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                    child: Text(l10n.questionValider),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Le verset à compléter, ou le texte dont on demande la référence.
  /// « Écrivez Jean 1:1 » n'affiche pas le verset : il est la réponse.
  /// Le contexte reste replié : sur un téléphone, quatre versets autour
  /// poussaient le champ de saisie sous l'écran.
  List<Widget> _passage() {
    if (widget.question.patternId == PatternId.writeVerse) return const [];
    return [_versetAvecTrous()];
  }

  List<Widget> _contexte(Color gris) {
    final q = widget.question;
    final ids = {...q.contextVerseIds}.toList()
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
    final q = widget.question;
    final l10n = AppLocalizations.of(context);
    final key = q.answerKey;
    return switch (key) {
      ChoiceAnswerKey(:final choices, :final correctIndex) => ReponseChoix(
        choices: choices,
        selected: _choix,
        correctIndex: _repondu ? correctIndex : null,
        onSelected: _repondu ? null : (i) => setState(() => _choix = i),
      ),
      TypingAnswerKey() => ReponseSaisie(
        // Un champ neuf par question : sur un téléphone, un champ repris
        // de la question précédente (désactivé après la réponse, puis
        // réactivé) gardait le focus sans recevoir la frappe.
        key: ValueKey(widget.question.fingerprint),
        controllers: _saisies,
        enabled: !_repondu,
        label: switch (q.patternId) {
          PatternId.writeVerse => l10n.questionSaisieVerset,
          PatternId.citeReference => l10n.questionSaisieReference,
          _ => null,
        },
        maxLines: q.patternId == PatternId.writeVerse ? 6 : 1,
        capitalization: q.patternId == PatternId.writeVerse
            ? TextCapitalization.sentences
            : q.patternId == PatternId.citeReference
            ? TextCapitalization.words
            : TextCapitalization.none,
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
}
