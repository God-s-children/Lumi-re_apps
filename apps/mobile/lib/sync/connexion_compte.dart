import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/bible.dart';
import '../providers/couche_donnees.dart';
import 'client_api.dart';
import 'session_compte.dart';
import 'synchroniseur.dart';

/// Demande à Google le jeton d'identité ; `null` si la personne a renoncé.
typedef DemandeJetonGoogle = Future<String?> Function();

/// La connexion Google de la plateforme. `null` tant que le projet Google
/// Cloud n'existe pas (LUM-140) : l'écran Compte le dit alors.
final jetonGoogleProvider = Provider<DemandeJetonGoogle?>((ref) => null);

enum IssueConnexion {
  connecte,

  /// La personne a fermé la fenêtre de Google.
  annulee,

  /// Les données de l'appareil appartiennent à un autre compte. Rien n'a été
  /// envoyé ni reçu.
  autreCompte,

  /// Pas de réseau, ou le serveur a refusé.
  echec,
}

/// Se connecter, changer de compte, se déconnecter (LUM-146). L'état est vrai
/// pendant qu'une de ces actions est en cours.
///
/// Chaque action qui change de compte ferme d'abord la session, puis attend
/// la fin de la synchronisation en cours : elle ne peut donc rien écrire dans
/// un journal effacé ni dans la session suivante.
class ConnexionCompte extends Notifier<bool> {
  /// La session ouverte sur l'autre compte, en attente d'une décision.
  SessionOuverte? _enAttente;

  @override
  bool build() => false;

  SessionCompteNotifier get _session =>
      ref.read(sessionCompteProvider.notifier);
  SessionCompte get _actuelle => ref.read(sessionCompteProvider);
  ClientApi get _api => ref.read(clientApiProvider);
  Synchroniseur get _synchroniseur => ref.read(synchroniseurProvider);

  Future<IssueConnexion> connecter() => _seul(() async {
    final demander = ref.read(jetonGoogleProvider);
    if (demander == null) return IssueConnexion.echec;
    final SessionOuverte ouverte;
    try {
      final jeton = await demander();
      if (jeton == null) return IssueConnexion.annulee;
      ouverte = await _api.ouvrirSession(
        jeton,
        plateforme: kIsWeb ? 'web' : 'android',
      );
    } on Object {
      return IssueConnexion.echec;
    }
    final proprietaire = _actuelle.proprietaire;
    if (proprietaire != null && proprietaire != ouverte.compteId) {
      _enAttente = ouverte;
      await _session.remplacer(_actuelle.copyWith(autreCompte: true));
      return IssueConnexion.autreCompte;
    }
    await _installer(ouverte);
    return IssueConnexion.connecte;
  }, siOccupe: IssueConnexion.annulee);

  /// Après la double confirmation : efface la progression de l'autre compte
  /// de cet appareil, puis termine la connexion commencée. Lève une erreur si
  /// l'effacement échoue : rien n'est alors connecté.
  Future<IssueConnexion> effacerPuisConnecter() => _seul(() async {
    final ouverte = _enAttente;
    if (ouverte == null) return IssueConnexion.echec;
    await _effacer();
    _enAttente = null;
    await _installer(ouverte);
    return IssueConnexion.connecte;
  }, siOccupe: IssueConnexion.annulee);

  /// Renonce à l'autre compte : l'appareil garde sa progression.
  Future<void> abandonner() => _seul(() async {
    final ouverte = _enAttente;
    _enAttente = null;
    await _session.remplacer(_actuelle.copyWith(autreCompte: false));
    if (ouverte != null) await _api.fermerSession(ouverte.refreshToken);
  });

  /// Les réponses de cet appareil qui ne sont pas encore sur le compte, après
  /// un dernier essai d'envoi. `null` si une autre action est en cours.
  Future<int?> reponsesNonEnvoyees() => _seul(() async {
    _synchroniseur.repartir();
    await _synchroniseur.passer().timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
    final donnees = await ref.read(coucheDonneesProvider.future);
    final session = _actuelle;
    return (await donnees.events.all())
        .whereType<AnswerEvent>()
        .where(
          (e) =>
              !session.synchronises.contains(e.eventId) &&
              !session.refuses.contains(e.eventId),
        )
        .length;
  });

  /// Ferme la session. Avec [garder], la progression reste sur l'appareil,
  /// qui se souvient du compte auquel elle appartient.
  Future<void> deconnecter({required bool garder}) => _seul(() async {
    final jeton = _actuelle.refreshToken;
    await _session.deconnecter();
    await _synchroniseur.attendre();
    try {
      if (!garder) await _effacer();
    } finally {
      await _api.fermerSession(jeton);
    }
  });

  /// Supprime le compte du serveur. Faux si le serveur ne l'a pas confirmé :
  /// la session reste alors ouverte, puisque le compte existe encore.
  Future<bool> supprimer() => _seul(() async {
    if (!await _api.supprimerCompte()) return false;
    await _session.deconnecter();
    await _synchroniseur.attendre();
    // La progression reste ici et n'appartient plus à personne : un prochain
    // compte la recevra en entier.
    await _session.remplacer(SessionCompte.deconnecte);
    return true;
  }, siOccupe: false);

  Future<void> _installer(SessionOuverte ouverte) async {
    await _synchroniseur.attendre();
    _synchroniseur.repartir();
    await _session.remplacer(
      _actuelle.copyWith(
        compteId: ouverte.compteId,
        proprietaire: ouverte.compteId,
        accessToken: ouverte.accessToken,
        refreshToken: ouverte.refreshToken,
        autreCompte: false,
        fusionEnCours: true,
        oubliFusion: true,
      ),
    );
    await _synchroniseur.passer();
  }

  /// Vide le journal, les séries et la place dans la Bible. La session, déjà
  /// fermée, n'est oubliée qu'ensuite : si l'effacement échoue, l'appareil
  /// sait toujours à qui sont les données.
  Future<void> _effacer() async {
    await _synchroniseur.attendre();
    final donnees = await ref.read(coucheDonneesProvider.future);
    await donnees.effacerProgression();
    await _session.remplacer(SessionCompte.deconnecte);
    await ref.read(derniereLectureProvider.notifier).oublier();
    relireProgression(ref);
  }

  /// Une seule action à la fois : un double appui ne fait rien de plus.
  Future<T> _seul<T>(Future<T> Function() action, {T? siOccupe}) async {
    if (state) return siOccupe as T;
    state = true;
    try {
      return await action();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final connexionCompteProvider = NotifierProvider<ConnexionCompte, bool>(
  ConnexionCompte.new,
);
