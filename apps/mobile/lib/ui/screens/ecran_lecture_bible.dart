import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../bible/feuilletage.dart';
import '../../bible/plan_bible.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../providers/bible.dart';
import '../bible/cadre_bible.dart';
import '../bible/choix_chapitre.dart';
import '../bible/feuillet_vierge.dart';
import '../bible/page_chapitre.dart';
import '../bible/pile_de_feuillets.dart';
import '../bible/table_livres.dart';
import 'ecran_introuvable.dart';

/// D'où vient la page de lecture quand on l'ouvre depuis la table des
/// livres : la table, défilée de [decalage] pixels. La première page qui
/// tourne est alors cette table, au même endroit.
class DepartTable {
  const DepartTable(this.decalage);

  final double decalage;
}

/// La lecture d'un chapitre (route `/bible/:livre/:chapitre`).
///
/// La page reste la même d'un chapitre à l'autre (sa route garde la même
/// clé) : quand l'adresse change, que ce soit par les boutons, un
/// glissement du doigt, la tranche touchée, les flèches du clavier ou le
/// choix du chapitre, la page tourne vers l'endroit demandé :
///
/// - au chapitre voisin, une seule page tourne ;
/// - plus loin, on feuillette : de 4 à 16 pages selon la distance dans le
///   volume, pendant que la tranche dorée passe d'un côté à l'autre.
///
/// Sur le Web, l'adresse suit le chapitre (on peut la garder ou la
/// partager), mais l'historique du navigateur n'en garde qu'une : son
/// bouton « précédent » ramène à la table des livres, comme la flèche de
/// l'en-tête et le bouton « retour » d'Android.
///
/// Ouverte depuis la table des livres ([depart]), elle feuillette depuis
/// la table. Avec « réduire les animations » (`disableAnimations`), la
/// page change d'un coup.
class EcranLectureBible extends ConsumerStatefulWidget {
  const EcranLectureBible({required this.lieu, this.depart, super.key});

  final Lieu lieu;
  final DepartTable? depart;

  @override
  ConsumerState<EcranLectureBible> createState() => _EcranLectureBibleState();
}

/// Un feuilletage en cours : son horaire, la page du dessous et les
/// feuilles qui tournent, construites une fois pour toutes à son début.
class _Tour {
  _Tour({
    required this.feuilletage,
    required this.dessous,
    required this.feuilles,
    required this.depuis,
    required this.vers,
    this.defilementTable,
  });

  final Feuilletage feuilletage;
  final Widget dessous;
  final List<Widget> feuilles;

  /// La position de la tranche au départ et à l'arrivée.
  final double depuis;
  final double vers;

  /// Le défilement de la table, quand c'est elle qui tourne.
  final ScrollController? defilementTable;
}

class _EcranLectureBibleState extends ConsumerState<EcranLectureBible>
    with SingleTickerProviderStateMixin {
  late final AnimationController _horloge = AnimationController(vsync: this)
    ..addListener(_suivreTranche)
    ..addStatusListener(_finTour);
  final _tranche = ValueNotifier<double>(0);
  final _focus = FocusNode(debugLabel: 'lecture');

  /// Le chapitre affiché (celui d'arrivée pendant un feuilletage).
  late Lieu _affiche = widget.lieu;
  _Tour? _tour;
  var _ouvert = false;
  Lieu? _note;

  /// Une clé par page réelle : une page qui passe du dessous à une feuille
  /// (ou l'inverse) garde son état, en particulier son défilement.
  final _cles = <Lieu, GlobalKey>{};

  bool get _anime => !MediaQuery.disableAnimationsOf(context);

  PlanBible? get _plan => ref.read(planBibleProvider).value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ouvert) return;
    _ouvert = true;
    final plan = _plan;
    if (plan == null || !plan.contient(_affiche)) return;
    _tranche.value = plan.position(_affiche);
    final depart = widget.depart;
    if (depart != null && _anime) _feuilleterDepuisTable(plan, depart);
  }

  @override
  void didUpdateWidget(EcranLectureBible ancien) {
    super.didUpdateWidget(ancien);
    if (widget.lieu != _affiche) _vers(widget.lieu);
  }

  @override
  void dispose() {
    _horloge.dispose();
    _tour?.defilementTable?.dispose();
    _tranche.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// La page de [lieu] ; [primaire] pour la page posée, que l'on lit (voir
  /// [PageChapitre.primaire]).
  Widget _page(PlanBible plan, Lieu lieu, {bool primaire = false}) =>
      KeyedSubtree(
        key: _cles.putIfAbsent(lieu, GlobalKey.new),
        child: PageChapitre(
          lieu: lieu,
          plan: plan,
          primaire: primaire,
          onTable: _versTable,
          onChapitres: () => _choisirChapitre(plan),
          onAller: _aller,
        ),
      );

  List<Widget> _vierges(int nombre, Lieu cible) => [
    for (var k = 0; k < nombre; k++)
      FeuilletVierge(graine: Object.hash(cible, k)),
  ];

  /// La première ouverture, depuis la table : la table tourne, puis les
  /// pages filent jusqu'au livre.
  void _feuilleterDepuisTable(PlanBible plan, DepartTable depart) {
    final vers = plan.position(_affiche);
    final f = Feuilletage.pages(pagesFeuilletees(0, vers), Sens.avant);
    final defilement = ScrollController(initialScrollOffset: depart.decalage);
    _lancer(
      _Tour(
        feuilletage: f,
        dessous: _page(plan, _affiche),
        feuilles: [
          TableDesLivres(
            plan: plan,
            reprendre: ref.read(derniereLectureProvider),
            controleur: defilement,
          ),
          ..._vierges(f.nombre - 1, _affiche),
        ],
        depuis: 0,
        vers: vers,
        defilementTable: defilement,
      ),
    );
  }

  /// Tourne les pages de [_affiche] jusqu'à [cible].
  void _vers(Lieu cible) {
    final plan = _plan;
    final depart = _affiche;
    _arreterTour();
    _affiche = cible;
    if (plan == null || !plan.contient(cible)) return;
    if (!_anime || !plan.contient(depart)) {
      _tranche.value = plan.position(cible);
      return;
    }
    final depuis = plan.position(depart);
    final vers = plan.position(cible);
    final sens = vers >= depuis ? Sens.avant : Sens.arriere;
    final voisin =
        plan.suivant(depart) == cible || plan.precedent(depart) == cible;
    final f = voisin
        ? Feuilletage.unePage(sens)
        : Feuilletage.pages(pagesFeuilletees(depuis, vers), sens);
    _cles.removeWhere((l, _) => l != depart && l != cible);
    final vierges = _vierges(f.nombre - 1, cible);
    _lancer(
      _Tour(
        feuilletage: f,
        dessous: _page(plan, sens == Sens.avant ? cible : depart),
        feuilles: sens == Sens.avant
            ? [_page(plan, depart), ...vierges]
            : [...vierges, _page(plan, cible)],
        depuis: depuis,
        vers: vers,
      ),
    );
  }

  void _lancer(_Tour tour) {
    _tour = tour;
    _horloge
      ..duration = Duration(
        milliseconds: (tour.feuilletage.duree * 1000).round(),
      )
      ..forward(from: 0);
  }

  void _arreterTour() {
    final tour = _tour;
    if (tour == null) return;
    _horloge.stop();
    _tour = null;
    // La table qui tournait quitte l'arbre à la prochaine image : son
    // défilement est libéré après.
    if (tour.defilementTable case final defilement?) {
      WidgetsBinding.instance.addPostFrameCallback((_) => defilement.dispose());
    }
  }

  void _suivreTranche() {
    final tour = _tour;
    if (tour == null) return;
    final t = _horloge.value * tour.feuilletage.duree;
    _tranche.value = lerpDouble(
      tour.depuis,
      tour.vers,
      tour.feuilletage.avanceeGlobale(t),
    )!;
  }

  void _finTour(AnimationStatus statut) {
    if (statut != AnimationStatus.completed || _tour == null) return;
    setState(() {
      _arreterTour();
      _cles.removeWhere((l, _) => l != _affiche);
    });
    final plan = _plan;
    if (plan != null) _tranche.value = plan.position(_affiche);
  }

  /// Garde le chapitre affiché pour « Reprendre », une fois par chapitre,
  /// après la construction : on ne change pas un fournisseur pendant
  /// qu'on construit.
  void _noter() {
    final lieu = _affiche;
    if (lieu == _note) return;
    _note = lieu;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(derniereLectureProvider.notifier).noter(lieu);
    });
  }

  /// Va à [lieu] sans ajouter d'étape à l'historique du navigateur.
  void _aller(Lieu? lieu) {
    if (lieu == null) return;
    Router.neglect(context, () => context.go(lieu.adresse));
  }

  void _versTable() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/bible');
    }
  }

  Future<void> _choisirChapitre(PlanBible plan) async {
    final livre = plan.livre(_affiche.idLivre);
    if (livre == null) return;
    final n = await choisirChapitre(
      context,
      livre: livre,
      courant: _affiche.chapitre,
    );
    if (n != null && mounted) _aller(Lieu(livre.id, n));
  }

  KeyEventResult _touche(FocusNode _, KeyEvent evenement) {
    if (evenement is! KeyDownEvent && evenement is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final plan = _plan;
    if (plan == null) return KeyEventResult.ignored;
    final fleche =
        evenement.logicalKey == LogicalKeyboardKey.arrowRight ||
        evenement.logicalKey == LogicalKeyboardKey.arrowLeft;
    // Une flèche gardée enfoncée tourne les pages une à une : la répétition
    // attend que la page en cours soit posée, sinon chaque page
    // recommencerait à tourner sans jamais finir.
    if (fleche && evenement is KeyRepeatEvent && _tour != null) {
      return KeyEventResult.handled;
    }
    if (evenement.logicalKey == LogicalKeyboardKey.arrowRight) {
      _aller(plan.suivant(_affiche));
      return KeyEventResult.handled;
    }
    if (evenement.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _aller(plan.precedent(_affiche));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _glisser(DragEndDetails details, PlanBible plan) {
    final vitesse = details.primaryVelocity ?? 0;
    if (vitesse < -250) _aller(plan.suivant(_affiche));
    if (vitesse > 250) _aller(plan.precedent(_affiche));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Palette.of(context);
    final plan = ref.watch(planBibleProvider);
    switch (plan) {
      case AsyncError(:final error, :final stackTrace):
        // L'erreur remonte à l'écran d'erreur global (LUM-090).
        Error.throwWithStackTrace(error, stackTrace);
      case AsyncData(:final value) when !value.contient(_affiche):
        return const EcranIntrouvable();
      case AsyncData():
        break;
      default:
        return Scaffold(
          backgroundColor: palette.surfaceBasse,
          body: CadreBible(
            position: _tranche,
            child: FondPage(child: Center(child: Text(l10n.bibleChargement))),
          ),
        );
    }
    final plan_ = plan.requireValue;
    final tour = _tour;
    if (tour == null) _tranche.value = plan_.position(_affiche);
    _noter();
    // Le chapitre précédent et le suivant se chargent d'avance : ils sont
    // prêts quand la page tourne.
    final precedent = plan_.precedent(_affiche);
    final suivant = plan_.suivant(_affiche);
    for (final l in [?precedent, ?suivant]) {
      ref.listen(chapitreBibleProvider(l.idLivre, l.chapitre), (_, _) {});
    }
    return Scaffold(
      backgroundColor: palette.surfaceBasse,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _touche,
        child: CadreBible(
          position: _tranche,
          onBordGauche: precedent == null ? null : () => _aller(precedent),
          onBordDroit: suivant == null ? null : () => _aller(suivant),
          child: GestureDetector(
            onHorizontalDragEnd: (d) => _glisser(d, plan_),
            child: IgnorePointer(
              ignoring: tour != null,
              child: tour == null
                  ? PileDeFeuillets(
                      dessous: _page(plan_, _affiche, primaire: true),
                    )
                  : PileDeFeuillets(
                      dessous: tour.dessous,
                      feuilletage: tour.feuilletage,
                      feuilles: tour.feuilles,
                      temps: _horloge,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
