/// Fenêtre vocale d'une salle (LUM-154).
///
/// Le moteur ne transporte pas la voix et n'enregistre rien. Il dit seulement
/// si le micro peut être ouvert, et il le ferme au bout de 30 secondes.
library;

const Duration dureeAppuiVoix = Duration(seconds: 30);

const String phraseMicroIndisponible =
    'Le micro est désactivé. La discussion écrite reste disponible.';

/// L'état du bouton « Parler » pour un joueur.
class SessionVoix {
  bool ouverte = false;
  DateTime? depuis;
  bool repli = false;

  /// Ouvre le micro si la discussion est autorisée et que l'appareil le
  /// permet. Sinon, [repli] devient vrai et rien ne s'ouvre.
  void appuyer({
    required bool autorisee,
    required bool microDisponible,
    required DateTime maintenant,
  }) {
    if (!autorisee || !microDisponible) {
      ouverte = false;
      depuis = null;
      repli = true;
      return;
    }
    repli = false;
    ouverte = true;
    depuis = maintenant;
  }

  void relacher() {
    ouverte = false;
    depuis = null;
  }

  /// Ferme le micro si l'appui dure 30 secondes, ou si la question s'ouvre.
  void tic({required bool autorisee, required DateTime maintenant}) {
    if (!autorisee) {
      ouverte = false;
      depuis = null;
      return;
    }
    final debut = depuis;
    if (ouverte &&
        debut != null &&
        maintenant.difference(debut) >= dureeAppuiVoix) {
      relacher();
    }
  }
}
