import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../widgets/largeur_lisible.dart';
import '../widgets/raccourcis_clavier.dart';
import 'carte_retour.dart';
import 'reponse_choix.dart';
import 'reponse_ordre.dart';
import 'reponse_paires.dart';
import 'reponse_saisie.dart';
import 'reponse_vrai_faux.dart';

/// L'envoi d'une réponse a échoué et l'écran l'a déjà dit : la question peut
/// être validée de nouveau, sans passer par l'écran d'erreur.
class ReponseNonEnvoyee implements Exception {
  const ReponseNonEnvoyee();
}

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
  /// Enregistre la réponse. Si cela échoue, la question peut être validée
  /// de nouveau.
  final FutureOr<void> Function(UserAnswer reponse) onValidate;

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

  /// Vrai ou faux : la valeur touchée, pour la montrer après la correction.
  bool? _vraiFaux;
  late List<TextEditingController> _saisies;
  late List<int> _ordre;
  late List<int?> _paires;

  /// Vrai dès que la réponse est envoyée : plus rien ne la change ni ne
  /// l'envoie deux fois, même avant l'arrivée du résultat.
  bool _envoyee = false;

  /// Vrai dès que l'ordre proposé a été modifié.
  bool _ordreTouche = false;

  final ScrollController _defilement = ScrollController();

  /// Repère le début du retour, pour l'amener à l'écran après la réponse.
  final GlobalKey _debutRetour = GlobalKey();

  /// Où placer le curseur du lecteur d'écran : le verdict après la réponse,
  /// la position dans la série à la question suivante.
  final GlobalKey _verdict = GlobalKey();
  final GlobalKey _position = GlobalKey();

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
        _lireDepuis(_position);
      });
    } else if (old.result == null && widget.result != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_montrerRetour()),
      );
    }
  }

  /// Après la réponse, amène le retour et le bouton « Question suivante » à
  /// l'écran : sur une question longue, ils sont sous le bas de l'écran, et
  /// rien ne dirait qu'il faut faire défiler pour continuer.
  Future<void> _montrerRetour() async {
    final repere = _debutRetour.currentContext;
    if (!mounted || repere == null) return;
    await Scrollable.ensureVisible(
      repere,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
    _lireDepuis(_verdict);
  }

  /// Place le curseur du lecteur d'écran (LUM-101) sur [repere]. Le bouton
  /// touché vient de disparaître : sans cela, TalkBack repart du haut de
  /// l'écran, à une dizaine de gestes du verdict.
  void _lireDepuis(GlobalKey repere) {
    if (!SemanticsBinding.instance.semanticsEnabled) return;
    // À l'image suivante : l'écran transmis au lecteur d'écran est à jour.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        repere.currentContext?.findRenderObject()?.sendSemanticsEvent(
          const FocusSemanticEvent(),
        );
      })
      ..scheduleFrame();
  }

  void _preparer() {
    final key = widget.question.answerKey;
    _choix = null;
    _vraiFaux = null;
    _ordreTouche = false;
    _envoyee = false;
    // Chaque frappe met à jour l'état du bouton « Valider ».
    _saisies = [
      if (key is TypingAnswerKey)
        for (var i = 0; i < key.blanks.length; i++)
          TextEditingController()..addListener(_rafraichir),
    ];
    _ordre = key is OrderingAnswerKey
        ? [for (var i = 0; i < key.items.length; i++) i]
        : const [];
    _paires = key is MatchingAnswerKey
        ? [for (var i = 0; i < key.left.length; i++) null]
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
    MatchingAnswerKey() =>
      _paires.any((i) => i == null)
          ? null
          : UserAnswer.matching(rightIndices: [for (final i in _paires) i!]),
  };

  void _valider() {
    final r = _reponse;
    if (r != null) unawaited(_envoyer(r));
  }

  void _repondreVraiFaux(bool valeur) {
    if (_repondu || _envoyee) return;
    setState(() => _vraiFaux = valeur);
    unawaited(_envoyer(UserAnswer.trueFalse(value: valeur)));
  }

  Future<void> _envoyer(UserAnswer reponse) async {
    if (_repondu || _envoyee) return;
    _envoyee = true;
    final question = widget.question.fingerprint;
    try {
      await widget.onValidate(reponse);
    } on Object catch (erreur) {
      // Rien n'a été enregistré : la question peut être validée de nouveau.
      // L'erreur, elle, suit son chemin jusqu'à l'écran d'erreur, sauf si
      // l'appelant l'a déjà dite.
      if (mounted && widget.question.fingerprint == question) {
        setState(() {
          _envoyee = false;
          _vraiFaux = null;
        });
      }
      if (erreur is! ReponseNonEnvoyee) rethrow;
    }
  }

  /// Au clavier (LUM-104) : 1 à 5 désigne une réponse, Entrée valide.
  bool _touche(KeyDownEvent touche) {
    // Après la réponse, « Question suivante » a le focus : Entrée y va seule.
    if (_repondu || _envoyee) return false;
    final focus = FocusManager.instance.primaryFocus;
    if (estEntree(touche)) {
      // Un bouton ou un champ a le focus : Entrée agit d'abord sur lui.
      if (focus != null && focus is! FocusScopeNode) return false;
      // Un ordre jamais modifié ne part pas tout seul : ce serait une
      // Entrée de trop après « Question suivante ».
      final ordre = widget.question.answerKey is OrderingAnswerKey;
      if (_reponse == null || (ordre && !_ordreTouche)) return false;
      _valider();
      return true;
    }
    final rang = rangDeReponse(touche);
    if (rang == null) return false;
    switch (widget.question.answerKey) {
      case ChoiceAnswerKey(:final choices) when rang < choices.length:
        // Sans cela, Entrée choisirait de nouveau le bouton atteint par Tab.
        if (focus is! FocusScopeNode) focus?.unfocus();
        setState(() => _choix = rang);
        return true;
      case TrueFalseAnswerKey() when rang < 2:
        _repondreVraiFaux(rang == 0);
        return true;
      default:
        return false;
    }
  }

  String _reference(Verse v) =>
      AppLocalizations.of(context)
          .questionReference(widget.bookName, v.chapter, v.number);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = widget.question;
    final theme = Theme.of(context);

    // Une colonne entière plutôt qu'une liste paresseuse : le retour existe
    // dès la réponse, même hors de l'écran, et peut y être amené.
    // Le bouton reste hors du défilement, au-dessus de la barre système :
    // un retour long ne le pousse plus sous la navigation Android.
    final bouton = !_repondu && q.answerKey is! TrueFalseAnswerKey
        ? FilledButton(
            onPressed: _reponse == null ? null : _valider,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
            ),
            child: Text(l10n.questionValider),
          )
        : _repondu
        ? FilledButton(
            // Un bouton neuf à chaque question. Sans clé, Flutter reprend celui
            // de « Valider », qui ne prend le focus tout seul qu'une fois : dès
            // la deuxième question, Entrée ne continuait plus.
            key: ValueKey('suite-${widget.question.fingerprint}'),
            onPressed: widget.onNext,
            autofocus: true,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size.fromHeight(52)),
            ),
            child: Text(
              widget.isLast ? l10n.questionVoirBilan : l10n.questionSuivante,
            ),
          )
        : null;
    return RaccourcisClavier(
      onTouche: _touche,
      child: LargeurLisible(
        builder: (context, marges) {
          // Bord à bord (Android 15, targetSdk 36) : la barre à 3 boutons
          // recouvre le bas de l'écran. On la laisse libre.
          final basSysteme = MediaQuery.paddingOf(context).bottom;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _defilement,
                  padding:
                      EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        bouton == null ? 16 + basSysteme : 16,
                      ) +
                      marges,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Lu à chaque nouvelle question : sinon, rien ne dirait au
                      // lecteur d'écran que l'écran a changé. Sur Android, le curseur
                      // y est placé (`_lireDepuis`), ce qui suffit à le faire lire ;
                      // le Web ne connaît pas cet événement, il faut l'annoncer.
                      Semantics(
                        key: _position,
                        container: true,
                        liveRegion: kIsWeb,
                        child: Text(
                          l10n.questionProgression(
                            widget.position,
                            widget.total,
                          ),
                          semanticsLabel: l10n.questionProgressionLue(
                            widget.position,
                            widget.total,
                          ),
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: widget.position / widget.total,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          q.prompt,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._passage(),
                      const SizedBox(height: 16),
                      _modeDeReponse(),
                      if (_repondu) ...[
                        const SizedBox(height: 16),
                        SizedBox(key: _debutRetour),
                        ..._retour(widget.result!),
                      ],
                    ],
                  ),
                ),
              ),
              if (bouton != null)
                Padding(
                  padding:
                      EdgeInsets.fromLTRB(16, 8, 16, 16 + basSysteme) + marges,
                  child: bouton,
                ),
            ],
          );
        },
      ),
    );
  }

  /// Le passage et son contexte, dans l'ordre du texte.
  List<Widget> _passage() {
    final q = widget.question;
    // Pour l'ordre, ces versets donneraient la réponse (D26).
    // Banque de savoir : le verset n'est montré qu'au retour, s'il
    // n'est pas déjà dans le passage (trou).
    if (q.patternId == PatternId.order ||
        q.patternId == PatternId.bankOrder ||
        ((q.patternId == PatternId.bankMcq ||
                q.patternId == PatternId.bankTrueFalse ||
                q.patternId == PatternId.bankMatch) &&
            q.passage.isEmpty)) {
      return const [];
    }
    final lecture = StylesLecture.of(context);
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
          padding: const EdgeInsets.only(bottom: 10),
          child: id == q.passageVerseId
              ? _versetAvecTrous()
              : Text(widget.verses[id]?.text ?? '', style: lecture.contexte),
        ),
    ];
  }

  Widget _versetAvecTrous() {
    final l10n = AppLocalizations.of(context);
    final q = widget.question;
    final plusieurs = q.blankCount > 1;
    final trou = TextStyle(
      fontWeight: FontWeight.w600,
      color: Palette.of(context).lampeTexte,
    );
    return Text.rich(
      TextSpan(
        style: StylesLecture.of(context).verset,
        children: [
          for (final s in q.passage)
            switch (s) {
              TextSegment(:final text) => TextSpan(text: text),
              BlankSegment(:final blankIndex) => TextSpan(
                text: plusieurs ? ' ____ (${blankIndex + 1}) ' : ' ____ ',
                // Le tiret bas ne se lit pas : on dit qu'il manque un mot.
                semanticsLabel: plusieurs
                    ? ' (${l10n.questionTrou(blankIndex + 1)}) '
                    : ' (${l10n.questionTrouUnique}) ',
                style: trou,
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
        // Un champ neuf par question : sur un téléphone, un champ repris
        // de la question précédente (désactivé après la réponse, puis
        // réactivé) gardait le focus sans recevoir la frappe.
        key: ValueKey(widget.question.fingerprint),
        controllers: _saisies,
        enabled: !_repondu,
        onSubmit: () {
          setState(() {});
          _valider();
        },
      ),
      OrderingAnswerKey(:final items) => ReponseOrdre(
        // À chaque question son état : l'élément déplacé dans l'une ne doit
        // pas s'annoncer dans la suivante, même si les éléments sont les
        // mêmes.
        key: ValueKey(widget.question.fingerprint),
        items: items,
        order: _ordre,
        onChanged: _repondu
            ? null
            : (o) => setState(() {
                _ordre = o;
                _ordreTouche = true;
              }),
      ),
      TrueFalseAnswerKey(:final isTrue) => ReponseVraiFaux(
        choisie: _vraiFaux,
        bonne: _repondu ? isTrue : null,
        onAnswer: _repondu ? null : _repondreVraiFaux,
      ),
      MatchingAnswerKey(
        :final left,
        :final right,
        :final correctRightIndices,
      ) =>
        ReponsePaires(
          key: ValueKey(widget.question.fingerprint),
          left: left,
          right: right,
          selectedRightIndices: _paires,
          correctRightIndices: _repondu ? correctRightIndices : null,
          onChanged: _repondu ? (_) {} : (v) => setState(() => _paires = v),
        ),
    };
  }

  /// Après la réponse : le retour (LUM-098). Le bouton pour continuer
  /// reste sous la zone qui défile.
  List<Widget> _retour(ValidationResult r) => [
    CarteRetour(
      verdictKey: _verdict,
      result: r,
      verses: widget.verses,
      reference: _reference,
      encouragement: widget.encouragement,
      explanation: widget.question.explanation,
      answerShown: widget.question.answerKey is! TypingAnswerKey,
    ),
  ];
}
