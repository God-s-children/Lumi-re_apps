import 'package:domain/domain.dart';

/// Le journal de l'utilisateur avec son état tenu à jour en mémoire
/// (PERF-01, `LiveJournal` du domaine).
///
/// Le journal n'est lu et projeté qu'une fois, au premier besoin. Ensuite,
/// chaque événement ajouté met l'état à jour sans rien relire : l'écran du
/// livre, l'accueil et l'ouverture d'une série lisent [etat], et plus le
/// journal entier.
///
/// C'est aussi le magasin d'événements de l'application : tout ajout passe
/// par ici, donc l'état ne peut pas prendre de retard sur le journal.
class JournalVivant implements EventStore {
  JournalVivant(EventStore magasin) : _magasin = _Magasin(magasin);

  final _Magasin _magasin;
  Future<LiveJournal>? _vivant;

  Future<LiveJournal> _ouvrir() => _vivant ??= LiveJournal.open(_magasin);

  /// À appeler quand le journal a été vidé : l'état sera relu au prochain
  /// besoin.
  void repartir() {
    _vivant = null;
    _magasin.montres = [];
  }

  /// L'état de l'utilisateur, à jour de tous les événements ajoutés.
  Future<UserState> etat() async => (await _ouvrir()).state;

  /// L'état de [idLivre] (vide s'il n'a encore aucun événement).
  Future<BookState> etatDuLivre(String idLivre) async =>
      (await etat()).book(idLivre);

  /// Les encouragements déjà montrés, dans l'ordre du journal. Ils ne sont
  /// rattachés à aucun livre : l'état projeté ne les garde pas.
  Future<List<EncouragementShownEvent>> encouragementsMontres() async {
    await _ouvrir();
    return List.unmodifiable(_magasin.montres);
  }

  @override
  Future<bool> append(JournalEvent event) async {
    final ajoute = await (await _ouvrir()).append(event);
    if (ajoute && event is EncouragementShownEvent) {
      _magasin.montres
        ..add(event)
        ..sort(compareJournalEvents);
    }
    return ajoute;
  }

  /// Ajoute plusieurs événements d'un coup (import, synchronisation). Le
  /// journal est relu une fois si l'un d'eux était nouveau.
  @override
  Future<int> appendAll(Iterable<JournalEvent> events) async =>
      (await _ouvrir()).appendAll(events);

  @override
  Future<List<JournalEvent>> all() => _magasin.all();

  @override
  Future<List<JournalEvent>> byBook(String bookId) => _magasin.byBook(bookId);
}

/// Le magasin vu par `LiveJournal` : à chaque lecture complète (ouverture,
/// ou ajout en nombre), il retient les encouragements montrés.
class _Magasin implements EventStore {
  _Magasin(this._magasin);

  final EventStore _magasin;
  List<EncouragementShownEvent> montres = [];

  @override
  Future<List<JournalEvent>> all() async {
    final tous = await _magasin.all();
    montres = tous.whereType<EncouragementShownEvent>().toList()
      ..sort(compareJournalEvents);
    return tous;
  }

  @override
  Future<bool> append(JournalEvent event) => _magasin.append(event);

  @override
  Future<int> appendAll(Iterable<JournalEvent> events) =>
      _magasin.appendAll(events);

  @override
  Future<List<JournalEvent>> byBook(String bookId) => _magasin.byBook(bookId);
}
