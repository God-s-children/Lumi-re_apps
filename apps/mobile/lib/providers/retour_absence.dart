import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_layer.dart';
import '../series/session_serie.dart';
import 'couche_donnees.dart';
import 'jeu.dart';
import 'livre.dart';
import 'outils_test.dart';

/// Durée pendant laquelle le message reste sur l'accueil : le temps d'une
/// visite. Ensuite, il ne revient pas avant une nouvelle absence, même pour
/// une personne qui lit la Bible chaque jour sans jouer.
const Duration dureeVisite = Duration(hours: 1);

/// Le message d'accueil après une absence (ENC-01) : rien n'a été joué
/// depuis [absenceDaysForReturn] jours au moins. `null` sinon, et tant que la
/// banque publiée n'a pas de message relu pour ce moment.
///
/// Recalculé avec [revisionsProposeesProvider] : il disparaît dès qu'une
/// série est jouée.
final retourAbsenceProvider = FutureProvider.autoDispose<Encouragement?>((
  ref,
) async {
  final revisions = await ref.watch(revisionsProposeesProvider.future);
  final donnees = await ref.watch(coucheDonneesProvider.future);
  final moteur = await ref.watch(encouragementsProvider.future);
  return messageRetour(
    donnees: donnees,
    moteur: moteur,
    // Seulement les révisions qui peuvent commencer : le message n'en promet
    // pas une que l'accueil ne propose pas.
    versetsDus: revisions.fold(0, (n, r) => n + r.versetsDus),
    maintenant: ref.watch(horlogeProvider)(),
  );
});

/// Choisit le message de retour, et l'inscrit au journal la première fois.
Future<Encouragement?> messageRetour({
  required DataLayer donnees,
  required BankEncouragementEngine moteur,
  required int versetsDus,
  required DateTime maintenant,
}) async {
  const declencheur = EncouragementTrigger.returnAfterAbsence;
  if (!moteur.hasMessagesFor(declencheur)) return null;

  // La dernière chose jouée, tous livres confondus.
  JournalEvent? dernier;
  for (final livre in (await donnees.events.etat()).books.values) {
    for (final e in livre.events) {
      if (dernier == null || e.occurredAt.isAfter(dernier.occurredAt)) {
        dernier = e;
      }
    }
  }
  if (dernier == null) return null;
  final absence = maintenant.difference(dernier.occurredAt).inDays;
  if (absence < absenceDaysForReturn) return null;

  // Déjà salué pendant cette absence ? Le même message reste le temps de la
  // visite, sans être inscrit une deuxième fois.
  final avant = <EncouragementShownEvent>[];
  DateTime? salue;
  for (final e in await donnees.events.encouragementsMontres()) {
    if (!e.occurredAt.isAfter(dernier.occurredAt)) {
      avant.add(e);
    } else if (e.trigger == declencheur) {
      salue ??= e.occurredAt;
    }
  }
  if (salue != null && maintenant.difference(salue) >= dureeVisite) {
    return null;
  }

  final Encouragement message;
  try {
    // L'identifiant et l'historique ne changent pas pendant l'absence : le
    // choix non plus.
    message = moteur.select(
      EncouragementContext(
        trigger: declencheur,
        eventId: dernier.eventId,
        revisionsDue: versetsDus,
        absenceDays: absence,
      ),
      avant,
    );
  } on StateError {
    return null; // Aucun message ne convient, même en repli.
  }
  if (salue == null) {
    await donnees.events.append(
      shownEvent(
        message,
        eventId: newEventId(),
        profileId: profilLocal,
        deviceId: appareilLocal,
        occurredAt: maintenant,
        corpusVersion: (await donnees.corpus.manifest()).corpusVersion,
        generatorVersion: dernier.generatorVersion,
      ),
    );
  }
  return message;
}
