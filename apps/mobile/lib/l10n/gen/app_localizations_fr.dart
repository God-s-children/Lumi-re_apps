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
  String get catalogueCouvert => 'Couvert';

  @override
  String cataloguePourcentage(int pourcentage) {
    return '$pourcentage %';
  }

  @override
  String livreNiveau(int n) {
    return 'Niveau $n';
  }

  @override
  String get livreChargement => 'Lecture de votre progression…';

  @override
  String livreProgression(int vus, int total, int pourcentage) {
    return '$vus versets vus sur $total ($pourcentage %)';
  }

  @override
  String get livreEtatVerrouille => 'Verrouillé';

  @override
  String get livreEtatOuvert => 'Ouvert';

  @override
  String get livreEtatEnCours => 'En cours';

  @override
  String get livreEtatTermine => 'Terminé';

  @override
  String livreCommentOuvrir(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Validez $n séries du niveau précédent pour l\'ouvrir.',
      one: 'Validez 1 série du niveau précédent pour l\'ouvrir.',
    );
    return '$_temp0';
  }

  @override
  String livreSeriesValidees(int validees, int requises) {
    return 'Séries validées : $validees sur $requises pour ouvrir le niveau suivant.';
  }

  @override
  String get livreNiveauTermine => 'Tous les versets de ce niveau sont vus.';

  @override
  String livreSerieEnCours(int suivante, int total) {
    return 'Série en cours : question $suivante sur $total.';
  }

  @override
  String get livreSerieEnCoursSansTotal => 'Une série est en cours.';

  @override
  String livreDerniereValidee(int score, int total) {
    return 'Dernière série : $score/$total, validée.';
  }

  @override
  String livreDerniereNonValidee(int score, int total) {
    return 'Dernière série : $score/$total, non validée.';
  }

  @override
  String get livreDerniereAbandonnee => 'Dernière série : abandonnée.';

  @override
  String get livreContinuer => 'Continuer';

  @override
  String get livreNouvelleSerie => 'Nouvelle série';

  @override
  String livreActionNiveau(int n, String action) {
    return 'Niveau $n : $action';
  }

  @override
  String livreRevisionDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Révision : $n versets à revoir',
      one: 'Révision : 1 verset à revoir',
    );
    return '$_temp0';
  }

  @override
  String serieTitre(String nom, int n) {
    return 'Série : $nom, niveau $n';
  }

  @override
  String revisionTitre(String nom) {
    return 'Révision : $nom';
  }

  @override
  String get parametresTitre => 'Paramètres';

  @override
  String get aProposTitre => 'À propos';

  @override
  String get introTitre => 'Introduction';

  @override
  String get introPrincipe =>
      'Lumière vous fait parcourir la Bible, livre par livre, sous forme de questions. Aucune question n\'est inventée : chacune vient du texte de la Louis Segond 1910.';

  @override
  String get introRevision =>
      'Les versets ratés reviennent en révision : un jour plus tard, puis 3, 7, 14 et 30 jours.';

  @override
  String get introCompte =>
      'Aucun compte n\'est nécessaire. Votre progression reste sur cet appareil. Exportez une sauvegarde depuis les paramètres pour ne pas la perdre.';

  @override
  String get introSuivant => 'Suivant';

  @override
  String get introCommencer => 'Commencer';

  @override
  String get parametresTaille => 'Taille du texte';

  @override
  String parametresTailleValeur(int pourcentage) {
    return '$pourcentage %';
  }

  @override
  String get parametresTheme => 'Thème';

  @override
  String get parametresThemeSysteme => 'Système';

  @override
  String get parametresThemeClair => 'Clair';

  @override
  String get parametresThemeSombre => 'Sombre';

  @override
  String get parametresRapports => 'Envoyer les rapports de plantage';

  @override
  String get parametresSauvegarde => 'Sauvegarde';

  @override
  String get parametresExporter => 'Exporter la sauvegarde';

  @override
  String get parametresImporter => 'Importer une sauvegarde';

  @override
  String parametresImportee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses ajoutées.',
      one: '1 réponse ajoutée.',
      zero: 'Aucune réponse nouvelle.',
    );
    return '$_temp0';
  }

  @override
  String get parametresSauvegardeRefusee =>
      'Ce fichier n\'est pas une sauvegarde Lumière valide.';

  @override
  String get parametresReinitialiser => 'Réinitialiser un livre';

  @override
  String get parametresReinitialiserChoix => 'Livre à réinitialiser';

  @override
  String get parametresReinitialiser1 => 'Confirmer la réinitialisation';

  @override
  String get parametresReinitialiser2 =>
      'Confirmer une seconde fois : la progression de ce livre sera effacée.';

  @override
  String parametresReinitialise(String nom) {
    return '$nom a été réinitialisé.';
  }

  @override
  String get aProposSegond =>
      'Bible Louis Segond 1910, domaine public, canon de 66 livres.';

  @override
  String get aProposOpenBible =>
      'Références croisées : OpenBible.info, licence CC-BY.';

  @override
  String get aProposLicences => 'Licences des bibliothèques';

  @override
  String aProposVersion(String version) {
    return 'Version de l\'application : $version';
  }

  @override
  String aProposCorpus(String version) {
    return 'Version du corpus : $version';
  }

  @override
  String get aProposConfidentialite => 'Politique de confidentialité';

  @override
  String get aProposConfidentialiteTexte =>
      'Lumière s\'utilise sans compte : la progression reste sur l\'appareil. Si vous choisissez une connexion Google, le serveur enregistre l\'adresse électronique, l\'identifiant Google et les événements de jeu, uniquement pour retrouver la progression sur vos autres appareils. Hébergement prévu : Oracle Cloud, dans l\'Union européenne. Conservation jusqu\'à la suppression du compte, puis 30 jours dans les sauvegardes. Vous pouvez exporter ou supprimer ces données depuis l\'écran Compte. Les rapports de plantage, s\'ils sont activés, ne contiennent ni texte saisi, ni identifiant de profil, ni adresse IP.';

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

  @override
  String get chargementCorpus => 'Préparation des versets…';

  @override
  String get chargementCorpusDetail =>
      'Lumière télécharge les versets une seule fois : ensuite, l\'application démarre directement.';

  @override
  String get bandeauStockage =>
      'Votre navigateur peut effacer vos données de Lumière s\'il manque de place. Pensez à exporter une sauvegarde depuis les paramètres.';

  @override
  String get bandeauStockageCompris => 'Compris';

  @override
  String get diagnosticTitre => 'Diagnostic (développement)';

  @override
  String diagnosticStockage(String nom) {
    return 'Stockage : $nom';
  }

  @override
  String diagnosticPersistant(String etat) {
    return 'Stockage persistant : $etat';
  }

  @override
  String diagnosticCorpus(String version, String verset) {
    return 'Corpus $version : $verset';
  }

  @override
  String diagnosticJournal(int n) {
    return 'Journal : $n événement(s)';
  }

  @override
  String get oui => 'oui';

  @override
  String get non => 'non';

  @override
  String get inconnu => 'inconnu';

  @override
  String questionProgression(int n, int total) {
    return '$n/$total';
  }

  @override
  String get questionValider => 'Valider';

  @override
  String get questionSuivante => 'Question suivante';

  @override
  String get questionVoirBilan => 'Voir le bilan';

  @override
  String get questionAbandonner => 'Abandonner';

  @override
  String get questionAbandonnerTitre => 'Abandonner la série ?';

  @override
  String get questionAbandonnerTexte =>
      'La série ne sera pas validée. Les questions déjà répondues restent comptées.';

  @override
  String get questionAbandonnerConfirmer => 'Abandonner';

  @override
  String get questionContinuer => 'Continuer la série';

  @override
  String get questionVrai => 'Vrai';

  @override
  String get questionFaux => 'Faux';

  @override
  String questionTrou(int n) {
    return 'Mot manquant $n';
  }

  @override
  String get questionTrouUnique => 'Mot manquant';

  @override
  String get questionSaisieVerset => 'Texte du verset';

  @override
  String get questionSaisieReference => 'Référence';

  @override
  String get questionContexte => 'Versets autour';

  @override
  String get questionMonter => 'Monter';

  @override
  String get questionDescendre => 'Descendre';

  @override
  String get questionJuste => 'Juste !';

  @override
  String get questionFausse => 'Ce n\'est pas la bonne réponse.';

  @override
  String questionReponseAttendue(String reponse) {
    return 'Réponse attendue : $reponse';
  }

  @override
  String questionMotsManquants(String mots) {
    return 'Il manquait : $mots';
  }

  @override
  String questionMotsEnTrop(String mots) {
    return 'En trop : $mots';
  }

  @override
  String questionReference(String livre, int chapitre, int verset) {
    return '$livre $chapitre:$verset';
  }

  @override
  String get outilsTestTitre => 'Outils de test';

  @override
  String get outilsTestAvertissement =>
      'Pour les essais seulement : absents de l\'application publiée.';

  @override
  String outilsTestHorloge(int jours) {
    String _temp0 = intl.Intl.pluralLogic(
      jours,
      locale: localeName,
      other: 'Horloge : avancée de $jours jours.',
      one: 'Horloge : avancée d\'1 jour.',
      zero: 'Horloge : heure réelle.',
    );
    return '$_temp0';
  }

  @override
  String get outilsTestAvancerUnJour => 'Avancer d\'un jour';

  @override
  String get outilsTestRemettreHorloge => 'Revenir à l\'heure réelle';

  @override
  String get outilsTestLigneCorpus => 'Ligne de grille : celle du niveau.';

  @override
  String outilsTestLigneForcee(int ligne) {
    return 'Ligne de grille imposée : $ligne.';
  }

  @override
  String get outilsTestLigneAucune => 'Celle du niveau';

  @override
  String get calculEnCours => 'Calcul en cours';

  @override
  String get serieChargement => 'Préparation de la série…';

  @override
  String get serieEpuisee => 'Vous avez vu tous les versets de ce niveau.';

  @override
  String serieTerminee(int score, int total) {
    return 'Série terminée : $score/$total.';
  }

  @override
  String get serieRetourLivre => 'Revenir au livre';

  @override
  String get bilanTitre => 'Bilan de la série';

  @override
  String bilanScore(int score, int total) {
    return '$score/$total bonnes réponses';
  }

  @override
  String get bilanValidee => 'Série validée';

  @override
  String get bilanNonValidee => 'Série non validée';

  @override
  String bilanSeuil(int requis, int total, int seuil) {
    return 'Pour valider : $requis bonnes réponses sur $total (seuil de $seuil %).';
  }

  @override
  String get bilanRevisionTerminee => 'Révision terminée';

  @override
  String bilanRevisionAvancent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n versets avancent d\'une boîte : vous les reverrez plus tard.',
      one: '1 verset avance d\'une boîte : vous le reverrez plus tard.',
      zero: 'Aucun verset n\'avance de boîte cette fois.',
    );
    return '$_temp0';
  }

  @override
  String bilanRevisionAcquis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n versets sont acquis : ils sortent des révisions.',
      one: '1 verset est acquis : il sort des révisions.',
    );
    return '$_temp0';
  }

  @override
  String bilanRevisionRetour(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n versets repartent en boîte 1 : vous les reverrez demain.',
      one: '1 verset repart en boîte 1 : vous le reverrez demain.',
    );
    return '$_temp0';
  }

  @override
  String bilanARevoir(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n versets manqués : vous les reverrez en révision dès demain.',
      one: '1 verset manqué : vous le reverrez en révision dès demain.',
    );
    return '$_temp0';
  }

  @override
  String revisionIndisponible(int n) {
    return 'Pas de révision à proposer pour l\'instant : il faut au moins $n versets à revoir.';
  }

  @override
  String get revisionSansQuestion =>
      'Pas de nouvelle question à poser sur ces versets pour l\'instant. Ils restent à revoir.';

  @override
  String accueilRevision(String livre, int n) {
    return '$livre : $n versets à revoir';
  }

  @override
  String bilanLivre(String livre, int avant, int apres) {
    return '$livre : $avant % avant cette série, $apres % maintenant.';
  }

  @override
  String bilanPalier(int palier) {
    return 'Palier atteint : $palier % du livre.';
  }

  @override
  String bilanNiveauOuvert(int n) {
    return 'Niveau $n ouvert.';
  }

  @override
  String bilanNiveauTermine(int n) {
    return 'Niveau $n terminé : tous ses versets sont vus.';
  }

  @override
  String get compteTitre => 'Compte';

  @override
  String get compteExplication =>
      'Votre progression sera sauvegardée et retrouvée sur vos autres appareils. L\'application reste utilisable sans compte.';

  @override
  String get compteConnexion => 'Se connecter avec Google';

  @override
  String get compteNonConfigure =>
      'Le projet Google Cloud n\'est pas encore créé. Vous pouvez continuer sans compte.';

  @override
  String compteFusion(int n) {
    return '$n réponses de cet appareil ont été ajoutées à votre compte.';
  }

  @override
  String get compteAutre =>
      'Cet appareil a déjà été synchronisé avec un autre compte. La fusion est refusée.';

  @override
  String get compteEffacer =>
      'Effacer les données de cet appareil puis se connecter';

  @override
  String get compteDeconnexion => 'Se déconnecter';

  @override
  String get compteGarderQuestion => 'Garder la progression sur cet appareil ?';

  @override
  String get compteGarder => 'Garder la progression';

  @override
  String get compteOublier => 'Oublier la progression de cet appareil';

  @override
  String get compteExporter => 'Exporter mes données';

  @override
  String get compteSupprimer => 'Supprimer mon compte';

  @override
  String get compteSupprimer1 =>
      'Supprimer le compte sur le serveur ? La progression de cet appareil est conservée.';

  @override
  String get compteSupprimer2 =>
      'Confirmez une seconde fois la suppression du compte.';

  @override
  String get compteIndicateurNonConnecte => 'Non connecté';

  @override
  String get compteIndicateurSynchronise => 'Synchronisé';

  @override
  String get compteIndicateurAttente => 'En attente de connexion';

  @override
  String get supprimerCompteTitre => 'Supprimer un compte';

  @override
  String get supprimerCompteTexte =>
      'Ouvrez Lumière, puis Paramètres, Compte, et Supprimer mon compte. Si vous n\'avez plus l\'application, écrivez à l\'adresse de contact du domaine dès qu\'il est en place. Aucun domaine n\'est acheté pour l\'instant.';
}
