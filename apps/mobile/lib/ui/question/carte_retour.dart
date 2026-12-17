import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// Le retour après une réponse, calé en bas de l'écran.
///
/// Juste : fond vert, coche, puis le bouton pour continuer.
/// Raté : le bandeau secoue, fond rouge, croix, et la bonne réponse
/// est écrite avant de continuer. Le mot et l'icône se lisent sans
/// les couleurs (LUM-098).
class CarteRetour extends StatefulWidget {
  const CarteRetour({
    required this.result,
    required this.verses,
    required this.reference,
    required this.onNext,
    required this.isLast,
    this.encouragement,
    super.key,
  });

  static const Color fondJuste = Color(0xFFD7FFB8);
  static const Color encreJuste = Color(0xFF3C7A00);
  static const Color boutonJuste = Color(0xFF58A700);
  static const Color fondFaux = Color(0xFFFFDFE0);
  static const Color encreFaux = Color(0xFFB00020);
  static const Color boutonFaux = Color(0xFFEA2B2B);

  final ValidationResult result;
  final Map<String, Verse> verses;
  final String Function(Verse) reference;
  final VoidCallback? onNext;
  final bool isLast;
  final String? encouragement;

  @override
  State<CarteRetour> createState() => _CarteRetourState();
}

class _CarteRetourState extends State<CarteRetour>
    with TickerProviderStateMixin {
  late final AnimationController _entree;
  late final AnimationController _secousse;
  var _lance = false;

  bool get _juste => widget.result.status == AnswerStatus.correct;

  @override
  void initState() {
    super.initState();
    _entree = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _secousse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lance) return;
    _lance = true;
    final reduit = MediaQuery.disableAnimationsOf(context);
    if (reduit) _entree.value = 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!reduit) {
        _entree.forward();
        if (!_juste) _secousse.forward();
      }
      if (_juste) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void dispose() {
    _entree.dispose();
    _secousse.dispose();
    super.dispose();
  }

  double get _decalage {
    final t = _secousse.value;
    if (t == 0 || t == 1) return 0;
    const amplitudes = [0, -10, 10, -8, 6, -3, 0];
    final i = (t * (amplitudes.length - 1)).floor();
    final f = t * (amplitudes.length - 1) - i;
    return amplitudes[i] + (amplitudes[i + 1] - amplitudes[i]) * f;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final juste = _juste;
    final fond = juste ? CarteRetour.fondJuste : CarteRetour.fondFaux;
    final encre = juste ? CarteRetour.encreJuste : CarteRetour.encreFaux;
    final bouton = juste ? CarteRetour.boutonJuste : CarteRetour.boutonFaux;
    final statut = juste ? l10n.questionJuste : l10n.questionFausse;
    final result = widget.result;

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _entree, curve: Curves.easeOut)),
      child: AnimatedBuilder(
        animation: _secousse,
        builder: (context, child) =>
            Transform.translate(offset: Offset(_decalage, 0), child: child),
        child: Material(
          key: const Key('bandeau-retour'),
          color: fond,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    container: true,
                    liveRegion: true,
                    header: true,
                    label: statut,
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          Icon(
                            juste ? Icons.check_circle : Icons.cancel,
                            color: encre,
                            size: 32,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              statut,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: encre,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 96),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.questionReponseAttendue(result.expectedAnswer),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: encre,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (result.missingWords.isNotEmpty)
                            Text(
                              l10n.questionMotsManquants(
                                result.missingWords.join(', '),
                              ),
                              style: TextStyle(color: encre),
                            ),
                          if (result.extraWords.isNotEmpty)
                            Text(
                              l10n.questionMotsEnTrop(
                                result.extraWords.join(', '),
                              ),
                              style: TextStyle(color: encre),
                            ),
                          const SizedBox(height: 8),
                          for (final id in result.referenceVerseIds)
                            if (widget.verses[id] case final v?)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(color: encre),
                                    children: [
                                      TextSpan(
                                        text: '${widget.reference(v)}  ',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(text: v.text),
                                    ],
                                  ),
                                ),
                              ),
                          if (widget.encouragement case final message?)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                message,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: encre,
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
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(bouton),
                      foregroundColor: const WidgetStatePropertyAll(
                        Colors.white,
                      ),
                      minimumSize: const WidgetStatePropertyAll(
                        Size.fromHeight(48),
                      ),
                      maximumSize: const WidgetStatePropertyAll(
                        Size.fromHeight(48),
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: const WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                    child: Text(
                      widget.isLast
                          ? l10n.questionVoirBilan
                          : l10n.questionSuivante,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
