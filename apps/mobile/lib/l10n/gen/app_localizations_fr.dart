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
  String get accueilCommencer => 'Faire un quiz';

  @override
  String get accueilLireBible => 'Lire la Bible';

  @override
  String get accueilVerset =>
      'Ta parole est une lampe à mes pieds,\nEt une lumière sur mon sentier.';

  @override
  String get accueilVersetReference => 'Psaumes 119:105';

  @override
  String get livresTitre => 'Choisir un livre';

  @override
  String get catalogueChargement => 'Lecture des livres…';

  @override
  String cataloguePourcentage(int pourcentage) {
    return '$pourcentage %';
  }

  @override
  String get catalogueCouvert => 'Couvert';

  @override
  String catalogueARevoir(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n à revoir',
      one: '1 à revoir',
    );
    return '$_temp0';
  }

  @override
  String catalogueLivreSemantique(String nom, int pourcentage) {
    return '$nom : $pourcentage % des versets vus';
  }

  @override
  String livreNiveau(int n) {
    return 'Niveau $n';
  }

  @override
  String get livreChargement => 'Lecture de votre progression…';

  @override
  String livreProgression(int vus, int total, int pourcentage) {
    String _temp0 = intl.Intl.pluralLogic(
      vus,
      locale: localeName,
      other: '$vus versets vus',
      one: '1 verset vu',
      zero: '0 verset vu',
    );
    return '$_temp0 sur $total ($pourcentage %)';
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
    return 'Validez $n séries du niveau précédent pour l\'ouvrir.';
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
    return '$nom, niveau $n';
  }

  @override
  String revisionTitre(String nom) {
    return 'Révision : $nom';
  }

  @override
  String get parametresTitre => 'Paramètres';

  @override
  String get parametresApparence => 'Apparence';

  @override
  String get parametresThemeAppareil => 'Comme l\'appareil';

  @override
  String get parametresThemeAppareilDetail =>
      'Jour ou nuit, selon le réglage de votre téléphone ou de votre ordinateur';

  @override
  String get parametresThemeJour => 'Jour';

  @override
  String get parametresThemeJourDetail => 'Un fond clair, couleur de pierre';

  @override
  String get parametresThemeNuit => 'Nuit';

  @override
  String get parametresThemeNuitDetail =>
      'Des couleurs sombres et douces, pour lire le soir';

  @override
  String get aProposTitre => 'À propos';

  @override
  String get introPasser => 'Passer';

  @override
  String get introSuivant => 'Suivant';

  @override
  String get introCommencer => 'Commencer';

  @override
  String introEtape(int n, int total) {
    return 'Étape $n sur $total';
  }

  @override
  String get introPrincipeTitre => 'La Bible, en questions';

  @override
  String get introPrincipe =>
      'Vous avancez livre par livre, à votre rythme. Chaque question vient du texte de la Bible Louis Segond 1910.';

  @override
  String get introRevisionTitre => 'Ce qui échappe revient';

  @override
  String get introRevision =>
      'Un verset manqué revient le lendemain. Chaque bonne réponse l\'éloigne un peu plus, puis il quitte la révision. Une erreur le ramène au lendemain.';

  @override
  String get introRevisionDelais => 'Délais de révision, en jours';

  @override
  String get introCompteTitre => 'Aucun compte à créer';

  @override
  String get introCompte =>
      'Votre progression reste sur cet appareil. Pour ne pas la perdre, exportez de temps en temps une sauvegarde depuis les paramètres.';

  @override
  String get parametresTaille => 'Taille du texte';

  @override
  String get parametresTailleNormale => 'Normale';

  @override
  String get parametresTailleGrande => 'Grande';

  @override
  String get parametresTailleTresGrande => 'Très grande';

  @override
  String get parametresTailleDetail => 'S\'ajoute au réglage de votre appareil';

  @override
  String get parametresAide => 'Aide et informations';

  @override
  String get parametresSignaler => 'Signaler un problème';

  @override
  String get parametresSignalerDetail =>
      'Ouvre un courriel, que vous relisez avant de l\'envoyer';

  @override
  String get parametresRapports => 'Envoyer les rapports de plantage';

  @override
  String get parametresRapportsDetail =>
      'Aide à corriger les pannes. Ni vos réponses, ni votre compte n\'y figurent';

  @override
  String get parametresAProposDetail =>
      'Sources du texte, licences, confidentialité';

  @override
  String get reinitTitre => 'Recommencer un livre';

  @override
  String get reinitDetail => 'Efface votre progression dans ce livre';

  @override
  String get reinitChoix => 'Quel livre recommencer ?';

  @override
  String get reinitAucun => 'Vous n\'avez encore commencé aucun livre.';

  @override
  String reinitQuestion(String livre) {
    return 'Recommencer $livre ?';
  }

  @override
  String get reinitExplication =>
      'Votre pourcentage, vos niveaux ouverts et vos versets à revoir de ce livre seront effacés. Les autres livres ne changent pas.';

  @override
  String get reinitContinuer => 'Continuer';

  @override
  String get reinitAnnuler => 'Annuler';

  @override
  String reinitSeconde(String livre) {
    return 'Effacer $livre pour de bon ?';
  }

  @override
  String get reinitSecondeExplication =>
      'Il n\'y a pas de retour en arrière : importer une ancienne sauvegarde ne rendra pas cette progression.';

  @override
  String get reinitEffacer => 'Effacer';

  @override
  String reinitFait(String livre) {
    return '$livre repart de zéro.';
  }

  @override
  String get reinitEchec =>
      'La progression n\'a pas pu être effacée. Rien n\'a changé.';

  @override
  String get aProposTexteTitre => 'Le texte';

  @override
  String get aProposSegond =>
      'Bible Louis Segond 1910, domaine public. Texte numérique : eBible.org. Canon protestant de 66 livres.';

  @override
  String get aProposOpenBible =>
      'Références croisées : OpenBible.info, licence CC-BY.';

  @override
  String get aProposOpenBibleDetail =>
      'Elles servent à repérer les versets les plus connus.';

  @override
  String aProposVoirSource(String site) {
    return 'Voir le site $site';
  }

  @override
  String get aProposApplicationTitre => 'L\'application';

  @override
  String aProposVersion(String version) {
    return 'Version de l\'application : $version';
  }

  @override
  String aProposCorpus(String version) {
    return 'Version du texte et des annotations : $version';
  }

  @override
  String get aProposLicences => 'Licences des bibliothèques et des polices';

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
  String get autreOngletTitre => 'Lumière est ouverte dans un autre onglet';

  @override
  String get autreOngletTexte =>
      'Pour que vos réponses ne se mélangent pas, Lumière ne s\'utilise que dans un onglet à la fois. Vous pouvez fermer l\'autre, ou continuer ici : vous retrouverez votre progression.';

  @override
  String get autreOngletContinuer => 'Continuer ici';

  @override
  String get erreurStockageTexte =>
      'Votre navigateur ne donne plus accès aux données de Lumière. Elles ont peut-être été effacées. Rechargez la page ; si votre progression n\'est plus là et que vous avez exporté une sauvegarde, vous pourrez l\'importer depuis les paramètres.';

  @override
  String get erreurRecharger => 'Recharger la page';

  @override
  String get bandeauReconnexion =>
      'Votre compte est déconnecté : vos nouvelles réponses restent sur cet appareil.';

  @override
  String get bandeauReconnexionAction => 'Se reconnecter';

  @override
  String get bandeauReconnexionPlusTard => 'Plus tard';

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
  String questionCaseBonne(String reponse) {
    return '$reponse : bonne réponse';
  }

  @override
  String questionCaseVotreBonne(String reponse) {
    return '$reponse : votre réponse, juste';
  }

  @override
  String questionCaseVotreFausse(String reponse) {
    return '$reponse : votre réponse, fausse';
  }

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
  String questionProgressionLue(int n, int total) {
    return 'Question $n sur $total';
  }

  @override
  String get questionMonter => 'Monter';

  @override
  String get questionDescendre => 'Descendre';

  @override
  String questionMonterElement(String element) {
    return 'Monter : $element';
  }

  @override
  String questionDescendreElement(String element) {
    return 'Descendre : $element';
  }

  @override
  String questionPlace(int n, int total, String element) {
    return 'Place $n sur $total : $element';
  }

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
  String get outilsTestProvoquerErreur => 'Provoquer une erreur';

  @override
  String get calculEnCours => 'Calcul en cours';

  @override
  String get serieChargement => 'Préparation de la série…';

  @override
  String get serieEpuisee => 'Vous avez vu tous les versets de ce niveau.';

  @override
  String serieVerrouillee(int n) {
    return 'Ce niveau est encore verrouillé. Validez $n séries du niveau précédent pour l\'ouvrir.';
  }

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
  String bilanLivreVersets(String livre, int nouveaux, int vus, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      nouveaux,
      locale: localeName,
      other: '$nouveaux nouveaux versets vus',
      one: '1 nouveau verset vu',
    );
    return '$livre : $_temp0 dans cette série. Vous en avez vu $vus sur $total.';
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
  String get bibleTitre => 'La Sainte Bible';

  @override
  String get bibleVersion => 'Version Louis Segond 1910';

  @override
  String get bibleTableTitre => 'Table des livres';

  @override
  String get bibleAncienTestament => 'Ancien Testament';

  @override
  String get bibleNouveauTestament => 'Nouveau Testament';

  @override
  String get bibleChargement => 'Ouverture de la Bible…';

  @override
  String bibleReprendre(String livre, int chapitre) {
    return 'Reprendre : $livre $chapitre';
  }

  @override
  String bibleLivreSemantique(String livre, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapitres',
      one: '1 chapitre',
    );
    return '$livre, $_temp0';
  }

  @override
  String bibleReference(String livre, int chapitre) {
    return '$livre $chapitre';
  }

  @override
  String bibleChapitre(int n) {
    return 'Chapitre $n';
  }

  @override
  String get bibleChoisirChapitre => 'Choisir un chapitre';

  @override
  String bibleChoisirChapitreDe(String livre) {
    return '$livre : les chapitres';
  }

  @override
  String bibleChapitreSuivant(String reference) {
    return 'Chapitre suivant : $reference';
  }

  @override
  String bibleChapitrePrecedent(String reference) {
    return 'Chapitre précédent : $reference';
  }

  @override
  String bibleVerset(int n) {
    return 'Verset $n';
  }

  @override
  String get videoVoir => 'Voir la vidéo';

  @override
  String get videoBible => 'La Bible en vidéo';

  @override
  String get videoAncienTestament => 'L\'Ancien Testament en vidéo';

  @override
  String get videoNouveauTestament => 'Le Nouveau Testament en vidéo';

  @override
  String get videoFermer => 'Fermer';

  @override
  String get videoRegarder => 'Regarder';

  @override
  String videoChapitres(int premier, int dernier) {
    return 'Chapitres $premier à $dernier';
  }

  @override
  String get videoAuteur =>
      'Résumé animé créé par BibleProject, qui en est propriétaire. Il explique avec ses propres mots et ne remplace pas le texte de la Bible.';

  @override
  String get videoYoutube =>
      'La vidéo vient de YouTube et demande une connexion internet. YouTube reçoit votre adresse IP seulement si vous la lancez.';

  @override
  String get videoEchec =>
      'La vidéo ne s\'est pas ouverte. Vérifiez votre connexion, puis réessayez.';

  @override
  String get aProposConfidentialite => 'Politique de confidentialité';

  @override
  String get aProposConfidentialiteTexte =>
      'Lumière s\'utilise sans compte : la progression reste sur l\'appareil. Si vous choisissez une connexion Google, le serveur enregistre l\'adresse électronique, l\'identifiant Google et les événements de jeu, uniquement pour retrouver la progression sur vos autres appareils. Hébergement prévu : Oracle Cloud, dans l\'Union européenne. Conservation jusqu\'à la suppression du compte, puis 30 jours dans les sauvegardes. Si vous jouez à plusieurs, votre prénom est montré aux joueurs de la même partie. Les messages écrits pendant une partie passent par le serveur et n\'y sont pas gardés. Dès qu\'un joueur parle au micro, sa voix va directement aux appareils des autres joueurs : elle ne passe pas par le serveur et n\'est jamais enregistrée. Son appareil et les leurs voient alors l\'adresse IP l\'un de l\'autre, même chez ceux qui ne parlent pas. Vos camarades et les comptes que vous bloquez sont enregistrés avec votre compte. Vous pouvez exporter ou supprimer ces données depuis l\'écran Compte. Les rapports de plantage, s\'ils sont activés, sont envoyés au service Sentry et ne contiennent ni texte saisi, ni identifiant de profil, ni adresse IP. Les vidéos sont jouées par YouTube (Google), qui reçoit votre adresse IP seulement quand vous en lancez une.';

  @override
  String get compteAnnuler => 'Annuler';

  @override
  String get compteAReconnecter =>
      'Votre session a pris fin. Reconnectez-vous au même compte pour reprendre la sauvegarde. Rien n\'est perdu sur cet appareil.';

  @override
  String get compteAutre =>
      'Cet appareil a déjà été synchronisé avec un autre compte. La fusion est refusée.';

  @override
  String get compteConnexion => 'Se connecter avec Google';

  @override
  String get compteContinuer => 'Continuer';

  @override
  String get compteDeconnexion => 'Se déconnecter';

  @override
  String get compteEchecExport =>
      'L\'export n\'a pas pu être fait. Vérifiez votre connexion, puis réessayez.';

  @override
  String get compteEchecSuppression =>
      'Le compte n\'a pas été supprimé. Vérifiez votre connexion, puis réessayez.';

  @override
  String get compteEchecConnexion =>
      'La connexion n\'a pas abouti. Vérifiez votre réseau, puis réessayez.';

  @override
  String get compteEchecEffacement =>
      'La progression de cet appareil n\'a pas pu être effacée.';

  @override
  String get compteEffacerConfirmation =>
      'Toute la progression de cet appareil sera effacée, sans retour possible.';

  @override
  String compteNonEnvoyees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n réponses de cet appareil ne sont pas encore sur votre compte. Elles seront perdues.',
      one: '1 réponse de cet appareil n\'est pas encore sur votre compte. Elle sera perdue.',
    );
    return '$_temp0';
  }

  @override
  String get compteEffacer =>
      'Effacer les données de cet appareil puis se connecter';

  @override
  String get compteExplication =>
      'Votre progression sera sauvegardée et retrouvée sur vos autres appareils. L\'application reste utilisable sans compte.';

  @override
  String get compteExporter => 'Exporter mes données';

  @override
  String compteFusion(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses de cet appareil ont été ajoutées',
      one: '1 réponse de cet appareil a été ajoutée',
    );
    return '$_temp0 à votre compte.';
  }

  @override
  String get compteGarder => 'Garder la progression';

  @override
  String get compteGarderQuestion => 'Garder la progression sur cet appareil ?';

  @override
  String get compteIndicateurNonConnecte => 'Non connecté';

  @override
  String get compteNonConfigure =>
      'Le projet Google Cloud n\'est pas encore créé. Vous pouvez continuer sans compte.';

  @override
  String get compteOublier => 'Oublier la progression de cet appareil';

  @override
  String get compteSupprimer => 'Supprimer mon compte';

  @override
  String get compteSupprimer1 =>
      'Supprimer le compte sur le serveur ? La progression de cet appareil est conservée.';

  @override
  String get compteSupprimer2 =>
      'Confirmez une seconde fois la suppression du compte.';

  @override
  String get compteTitre => 'Compte';

  @override
  String get camaradesTitre => 'Camarades';

  @override
  String get camaradesAucun =>
      'Personne pour l\'instant. À la fin d\'une partie, vous pouvez proposer à un joueur de devenir camarades.';

  @override
  String get camaradesChargement => 'Chargement des camarades…';

  @override
  String get camaradesErreur =>
      'Cela n\'a pas marché. Vérifiez votre connexion, puis réessayez.';

  @override
  String get camaradesReessayer => 'Réessayer';

  @override
  String get camaradesImpossible => 'Ce n\'est pas possible avec ce joueur.';

  @override
  String camaradesRecue(String nom) {
    return '$nom propose de devenir camarades';
  }

  @override
  String get camaradesAccepter => 'Accepter';

  @override
  String get camaradesRefuser => 'Refuser';

  @override
  String get camaradesRetirer => 'Retirer';

  @override
  String camaradesRetirerQuestion(String nom) {
    return 'Retirer $nom de vos camarades ?';
  }

  @override
  String get camaradesBloquer => 'Bloquer';

  @override
  String camaradesBloquerQuestion(String nom) {
    return 'Bloquer $nom ? Vous ne pourrez plus être camarades ni jouer dans la même partie.';
  }

  @override
  String get camaradesDebloquer => 'Débloquer';

  @override
  String get camaradesBloque => 'Compte bloqué';

  @override
  String get camaradesEnvoyee => 'Demande envoyée';

  @override
  String get camaradesDeja => 'Camarades';

  @override
  String get camaradesProposer => 'Devenir camarades';

  @override
  String get camaradesBilan => 'Rejouer ensemble plus tard';

  @override
  String get inviterTitre => 'Inviter un camarade';

  @override
  String get inviterAide =>
      'L\'invitation apparaît chez votre camarade, dans « Jouer ensemble ».';

  @override
  String get inviterBouton => 'Inviter';

  @override
  String get inviterFait => 'Invitation envoyée';

  @override
  String invitationRecue(String nom) {
    return '$nom vous invite à jouer';
  }

  @override
  String invitationPartie(String livre, int niveau) {
    return '$livre, niveau $niveau';
  }

  @override
  String get sauvegardeTitre => 'Sauvegarde';

  @override
  String get sauvegardeExporter => 'Exporter ma progression';

  @override
  String get sauvegardeExporterDetail =>
      'Garder toutes vos réponses dans un fichier';

  @override
  String get sauvegardeImporter => 'Importer une sauvegarde';

  @override
  String get sauvegardeImporterDetail =>
      'Ajouter les réponses d\'un fichier, sans rien effacer ici';

  @override
  String sauvegardeImportee(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses ajoutées.',
      one: '1 réponse ajoutée.',
      zero: 'Rien de nouveau : ces réponses étaient déjà là.',
    );
    return '$_temp0';
  }

  @override
  String get sauvegardeIllisible =>
      'Ce fichier n\'est pas une sauvegarde de Lumière, ou il est abîmé. Rien n\'a changé.';

  @override
  String get sauvegardeVersionInconnue =>
      'Cette sauvegarde vient d\'une autre version de Lumière. Mettez l\'application à jour, puis réessayez.';

  @override
  String get sauvegardeEchecExport =>
      'La sauvegarde n\'a pas pu être créée. Réessayez.';

  @override
  String get sauvegardeEchecImport =>
      'Le fichier n\'a pas pu être importé. Réessayez.';

  @override
  String get supprimerCompteTexte =>
      'Ouvrez Lumière, puis Paramètres, Compte, et Supprimer mon compte. Si vous n\'avez plus l\'application, écrivez à l\'adresse de contact du domaine dès qu\'il est en place. Aucun domaine n\'est acheté pour l\'instant.';

  @override
  String get supprimerCompteTitre => 'Supprimer un compte';

  @override
  String get jouerEnsemble => 'Jouer ensemble';

  @override
  String get jouerIntro =>
      'Répondez ensemble aux mêmes questions, de 2 à 4 joueurs : avec vos proches grâce à un code, ou dans une partie ouverte à tous.';

  @override
  String get jouerSansCompte =>
      'Connectez-vous pour jouer avec d\'autres personnes';

  @override
  String get jouerVersCompte => 'Aller au compte';

  @override
  String get jouerCreer => 'Créer une partie';

  @override
  String get jouerRejoindre => 'Rejoindre';

  @override
  String get jouerEntrerCode => 'Entrer un code';

  @override
  String get jouerOuvertes => 'Parties ouvertes à tous';

  @override
  String get jouerOuvertesAttente => 'Recherche des parties…';

  @override
  String get jouerOuvertesAucune =>
      'Aucune partie ouverte en ce moment. Créez la vôtre et ouvrez-la à tous.';

  @override
  String get jouerOuvertesErreur =>
      'La liste n\'a pas pu être chargée. Vérifiez votre connexion, puis actualisez.';

  @override
  String get jouerOuvertesPrenom =>
      'Les autres joueurs de la partie verront votre prénom.';

  @override
  String get jouerActualiser => 'Actualiser';

  @override
  String jouerPartieOuverte(String livre, int niveau) {
    return '$livre, niveau $niveau';
  }

  @override
  String jouerPlacesPrises(int joueurs, int places) {
    String _temp0 = intl.Intl.pluralLogic(
      joueurs,
      locale: localeName,
      other: '$joueurs joueurs sur $places',
      one: '1 joueur sur $places',
    );
    return '$_temp0';
  }

  @override
  String get jouerLibre => 'Ouverte à tous';

  @override
  String get jouerLibreOui =>
      'Tout joueur connecté peut entrer sans code et verra votre prénom.';

  @override
  String get jouerLibreNon =>
      'Seules les personnes qui ont le code peuvent entrer.';

  @override
  String get jouerLivre => 'Livre';

  @override
  String get jouerNiveau => 'Niveau';

  @override
  String get jouerPlaces => 'Nombre de joueurs';

  @override
  String get jouerCreerBouton => 'Créer la partie';

  @override
  String get jouerCode => 'Code';

  @override
  String get jouerCopier => 'Copier le code';

  @override
  String get jouerAttenteCode =>
      'Donnez ce code à vos proches pour qu\'ils entrent.';

  @override
  String get jouerAttenteLibre =>
      'Partie ouverte à tous : elle est dans la liste. Vos proches peuvent aussi entrer avec ce code.';

  @override
  String get jouerPresents => 'Présents';

  @override
  String jouerAttendus(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encore $n joueurs.',
      one: 'Encore 1 joueur.',
      zero: 'La salle est complète.',
    );
    return '$_temp0';
  }

  @override
  String get jouerAnnuler => 'Annuler';

  @override
  String get jouerQuitter => 'Quitter';

  @override
  String get jouerCommencer => 'Commencer à ce nombre';

  @override
  String get jouerAnnulee => 'La partie a été annulée';

  @override
  String get jouerCodeChamp => 'Code de la partie';

  @override
  String get jouerCodeInconnu => 'Code inconnu';

  @override
  String get jouerSallePleine => 'La salle est pleine';

  @override
  String get jouerSalleExpiree => 'Ce code a expiré';

  @override
  String get jouerSalleAnnulee => 'La partie a été annulée';

  @override
  String get jouerLivreInsuffisant =>
      'Ce livre n\'a pas assez de versets pour ce niveau';

  @override
  String get jouerErreur => 'La partie n\'a pas pu s\'ouvrir. Réessayez.';

  @override
  String get jouerListeFigee => 'La liste des présents ne se met plus à jour.';

  @override
  String get partieReponseEnvoyee => 'Réponse envoyée';

  @override
  String partieScore(String nom, int score) {
    return '$nom : $score';
  }

  @override
  String get partieJuste => 'juste';

  @override
  String get partieRate => 'raté';

  @override
  String partieRang(int rang, String nom, int score) {
    return '$rang. $nom — $score / 10';
  }

  @override
  String get partieRetourLivres => 'Retour aux livres';

  @override
  String get partieTropTard =>
      'Trop tard : le temps de cette question est écoulé.';

  @override
  String get partieAbsent =>
      'Vous avez été absent plus d\'une minute. Les autres joueurs finissent la partie.';

  @override
  String get partieNonEnvoyee =>
      'Le serveur n\'a pas confirmé votre réponse. Vérifiez votre connexion, puis réessayez. Si la première est arrivée, c\'est elle qui compte.';

  @override
  String partieTempsRestant(int secondes) {
    return 'Il reste $secondes s';
  }

  @override
  String partieTempsRestantLu(int secondes) {
    String _temp0 = intl.Intl.pluralLogic(
      secondes,
      locale: localeName,
      other: 'Il reste $secondes secondes',
      one: 'Il reste 1 seconde',
    );
    return '$_temp0';
  }

  @override
  String get partieTempsEcoule => 'Temps écoulé';

  @override
  String get partieSeul => 'Vous êtes seul. La partie s\'arrête.';

  @override
  String get partieQuitter => 'Quitter';

  @override
  String get discussionChamp => 'Écrire un message';

  @override
  String get discussionEnvoyer => 'Envoyer';

  @override
  String get discussionFermee => 'La discussion reprend après la correction.';

  @override
  String get discussionVous => 'Vous';

  @override
  String discussionAuteur(String nom) {
    return '$nom : ';
  }

  @override
  String get discussionDebit =>
      'Trop de messages. Attendez un peu avant d\'écrire encore.';

  @override
  String get discussionTropLong => 'Un message fait au plus 200 caractères.';

  @override
  String get discussionNonEnvoye => 'Le message n\'est pas parti. Réessayez.';

  @override
  String get voixParler => 'Maintenir pour parler';

  @override
  String get voixConnexion => 'Connexion…';

  @override
  String get voixParle => 'On vous entend';

  @override
  String get voixIndisponible =>
      'Le micro est désactivé. La discussion écrite reste disponible.';
}
