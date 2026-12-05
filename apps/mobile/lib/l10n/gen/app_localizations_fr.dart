// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get nomApplication => 'Lumière';

  @override
  String get accueilTitre => 'Accueil';

  @override
  String get accueilBienvenue => 'Bienvenue dans Lumière';

  @override
  String get accueilCommencer => 'Choisir un livre';

  @override
  String get livresTitre => 'Livres';

  @override
  String livreTitre(String id) {
    return 'Livre $id';
  }

  @override
  String livreNiveau(int n) {
    return 'Niveau $n';
  }

  @override
  String get livreRevision => 'Révision';

  @override
  String serieTitre(String id, int n) {
    return 'Série : $id, niveau $n';
  }

  @override
  String revisionTitre(String id) {
    return 'Révision : $id';
  }

  @override
  String get parametresTitre => 'Paramètres';

  @override
  String get aProposTitre => 'À propos';

  @override
  String get introTitre => 'Introduction';

  @override
  String get ecranProvisoire =>
      'Cet écran sera construit dans un prochain ticket.';

  @override
  String get pageIntrouvableTitre => 'Page introuvable';

  @override
  String get pageIntrouvableTexte =>
      'Cette adresse ne correspond à aucune page de Lumière.';

  @override
  String get retourAccueil => 'Revenir à l\'accueil';

  @override
  String get erreurTitre => 'Un problème est survenu';

  @override
  String get erreurTexte =>
      'Nous sommes désolés. Vous pouvez nous signaler le problème, puis revenir à l\'accueil.';

  @override
  String get erreurSignaler => 'Signaler';

  @override
  String get erreurCourrielSujet => 'Lumière : signalement d\'un problème';

  @override
  String erreurCourrielCorps(String details) {
    return 'Décrivez ici ce que vous faisiez quand le problème est survenu :\n\n\n---\nInformations techniques : $details';
  }

  @override
  String get erreurCourrielImpossible =>
      'Aucune application de courriel n\'a pu être ouverte.';
}
