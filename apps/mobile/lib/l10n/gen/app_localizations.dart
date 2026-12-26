import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// Nom de l'application (Q4).
  ///
  /// In fr, this message translates to:
  /// **'Lumière'**
  String get nomApplication;

  /// No description provided for @accueilTitre.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get accueilTitre;

  /// No description provided for @accueilCommencer.
  ///
  /// In fr, this message translates to:
  /// **'Faire un quiz'**
  String get accueilCommencer;

  /// Bouton de l'accueil qui ouvre la lecture de la Bible (route /bible).
  ///
  /// In fr, this message translates to:
  /// **'Lire la Bible'**
  String get accueilLireBible;

  /// Psaume 119:105, tel quel dans la Segond 1910 du corpus (vérifié dans corpus.sqlite).
  ///
  /// In fr, this message translates to:
  /// **'Ta parole est une lampe à mes pieds,\nEt une lumière sur mon sentier.'**
  String get accueilVerset;

  /// No description provided for @accueilVersetReference.
  ///
  /// In fr, this message translates to:
  /// **'Psaumes 119:105'**
  String get accueilVersetReference;

  /// No description provided for @livresTitre.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un livre'**
  String get livresTitre;

  /// No description provided for @catalogueChargement.
  ///
  /// In fr, this message translates to:
  /// **'Lecture des livres…'**
  String get catalogueChargement;

  /// No description provided for @cataloguePourcentage.
  ///
  /// In fr, this message translates to:
  /// **'{pourcentage} %'**
  String cataloguePourcentage(int pourcentage);

  /// No description provided for @catalogueCouvert.
  ///
  /// In fr, this message translates to:
  /// **'Couvert'**
  String get catalogueCouvert;

  /// No description provided for @catalogueARevoir.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 à revoir} other{{n} à revoir}}'**
  String catalogueARevoir(int n);

  /// No description provided for @catalogueLivreSemantique.
  ///
  /// In fr, this message translates to:
  /// **'{nom} : {pourcentage} % des versets vus'**
  String catalogueLivreSemantique(String nom, int pourcentage);

  /// No description provided for @livreNiveau.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {n}'**
  String livreNiveau(int n);

  /// No description provided for @livreChargement.
  ///
  /// In fr, this message translates to:
  /// **'Lecture de votre progression…'**
  String get livreChargement;

  /// No description provided for @livreProgression.
  ///
  /// In fr, this message translates to:
  /// **'{vus, plural, =0{0 verset vu} =1{1 verset vu} other{{vus} versets vus}} sur {total} ({pourcentage} %)'**
  String livreProgression(int vus, int total, int pourcentage);

  /// No description provided for @livreEtatVerrouille.
  ///
  /// In fr, this message translates to:
  /// **'Verrouillé'**
  String get livreEtatVerrouille;

  /// No description provided for @livreEtatOuvert.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get livreEtatOuvert;

  /// No description provided for @livreEtatEnCours.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get livreEtatEnCours;

  /// No description provided for @livreEtatTermine.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get livreEtatTermine;

  /// No description provided for @livreCommentOuvrir.
  ///
  /// In fr, this message translates to:
  /// **'Validez {n} séries du niveau précédent pour l\'ouvrir.'**
  String livreCommentOuvrir(int n);

  /// No description provided for @livreSeriesValidees.
  ///
  /// In fr, this message translates to:
  /// **'Séries validées : {validees} sur {requises} pour ouvrir le niveau suivant.'**
  String livreSeriesValidees(int validees, int requises);

  /// No description provided for @livreNiveauTermine.
  ///
  /// In fr, this message translates to:
  /// **'Tous les versets de ce niveau sont vus.'**
  String get livreNiveauTermine;

  /// No description provided for @livreSerieEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Série en cours : question {suivante} sur {total}.'**
  String livreSerieEnCours(int suivante, int total);

  /// No description provided for @livreSerieEnCoursSansTotal.
  ///
  /// In fr, this message translates to:
  /// **'Une série est en cours.'**
  String get livreSerieEnCoursSansTotal;

  /// No description provided for @livreDerniereValidee.
  ///
  /// In fr, this message translates to:
  /// **'Dernière série : {score}/{total}, validée.'**
  String livreDerniereValidee(int score, int total);

  /// No description provided for @livreDerniereNonValidee.
  ///
  /// In fr, this message translates to:
  /// **'Dernière série : {score}/{total}, non validée.'**
  String livreDerniereNonValidee(int score, int total);

  /// No description provided for @livreDerniereAbandonnee.
  ///
  /// In fr, this message translates to:
  /// **'Dernière série : abandonnée.'**
  String get livreDerniereAbandonnee;

  /// No description provided for @livreContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get livreContinuer;

  /// No description provided for @livreNouvelleSerie.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle série'**
  String get livreNouvelleSerie;

  /// No description provided for @livreActionNiveau.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {n} : {action}'**
  String livreActionNiveau(int n, String action);

  /// No description provided for @livreRevisionDue.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Révision : 1 verset à revoir} other{Révision : {n} versets à revoir}}'**
  String livreRevisionDue(int n);

  /// No description provided for @serieTitre.
  ///
  /// In fr, this message translates to:
  /// **'{nom}, niveau {n}'**
  String serieTitre(String nom, int n);

  /// No description provided for @revisionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Révision : {nom}'**
  String revisionTitre(String nom);

  /// No description provided for @parametresTitre.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get parametresTitre;

  /// No description provided for @parametresApparence.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get parametresApparence;

  /// No description provided for @parametresThemeAppareil.
  ///
  /// In fr, this message translates to:
  /// **'Comme l\'appareil'**
  String get parametresThemeAppareil;

  /// No description provided for @parametresThemeAppareilDetail.
  ///
  /// In fr, this message translates to:
  /// **'Jour ou nuit, selon le réglage de votre téléphone ou de votre ordinateur'**
  String get parametresThemeAppareilDetail;

  /// No description provided for @parametresThemeJour.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get parametresThemeJour;

  /// No description provided for @parametresThemeJourDetail.
  ///
  /// In fr, this message translates to:
  /// **'Un fond clair, couleur de pierre'**
  String get parametresThemeJourDetail;

  /// No description provided for @parametresThemeNuit.
  ///
  /// In fr, this message translates to:
  /// **'Nuit'**
  String get parametresThemeNuit;

  /// No description provided for @parametresThemeNuitDetail.
  ///
  /// In fr, this message translates to:
  /// **'Des couleurs sombres et douces, pour lire le soir'**
  String get parametresThemeNuitDetail;

  /// No description provided for @aProposTitre.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get aProposTitre;

  /// No description provided for @introPasser.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get introPasser;

  /// No description provided for @introSuivant.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get introSuivant;

  /// No description provided for @introCommencer.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get introCommencer;

  /// No description provided for @introEtape.
  ///
  /// In fr, this message translates to:
  /// **'Étape {n} sur {total}'**
  String introEtape(int n, int total);

  /// No description provided for @introPrincipeTitre.
  ///
  /// In fr, this message translates to:
  /// **'La Bible, en questions'**
  String get introPrincipeTitre;

  /// No description provided for @introPrincipe.
  ///
  /// In fr, this message translates to:
  /// **'Vous avancez livre par livre, à votre rythme. Chaque question vient du texte de la Bible Louis Segond 1910.'**
  String get introPrincipe;

  /// No description provided for @introRevisionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui échappe revient'**
  String get introRevisionTitre;

  /// No description provided for @introRevision.
  ///
  /// In fr, this message translates to:
  /// **'Un verset manqué revient le lendemain. Chaque bonne réponse l\'éloigne un peu plus, puis il quitte la révision. Une erreur le ramène au lendemain.'**
  String get introRevision;

  /// No description provided for @introRevisionDelais.
  ///
  /// In fr, this message translates to:
  /// **'Délais de révision, en jours'**
  String get introRevisionDelais;

  /// No description provided for @introCompteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte à créer'**
  String get introCompteTitre;

  /// No description provided for @introCompte.
  ///
  /// In fr, this message translates to:
  /// **'Votre progression reste sur cet appareil. Pour ne pas la perdre, exportez de temps en temps une sauvegarde depuis les paramètres.'**
  String get introCompte;

  /// No description provided for @parametresTaille.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get parametresTaille;

  /// No description provided for @parametresTailleNormale.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get parametresTailleNormale;

  /// No description provided for @parametresTailleGrande.
  ///
  /// In fr, this message translates to:
  /// **'Grande'**
  String get parametresTailleGrande;

  /// No description provided for @parametresTailleTresGrande.
  ///
  /// In fr, this message translates to:
  /// **'Très grande'**
  String get parametresTailleTresGrande;

  /// No description provided for @parametresTailleDetail.
  ///
  /// In fr, this message translates to:
  /// **'S\'ajoute au réglage de votre appareil'**
  String get parametresTailleDetail;

  /// No description provided for @parametresAide.
  ///
  /// In fr, this message translates to:
  /// **'Aide et informations'**
  String get parametresAide;

  /// No description provided for @parametresSignaler.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get parametresSignaler;

  /// No description provided for @parametresSignalerDetail.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre un courriel, que vous relisez avant de l\'envoyer'**
  String get parametresSignalerDetail;

  /// No description provided for @parametresRapports.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer les rapports de plantage'**
  String get parametresRapports;

  /// No description provided for @parametresRapportsDetail.
  ///
  /// In fr, this message translates to:
  /// **'Aide à corriger les pannes. Ni vos réponses, ni votre compte n\'y figurent'**
  String get parametresRapportsDetail;

  /// No description provided for @parametresAProposDetail.
  ///
  /// In fr, this message translates to:
  /// **'Sources du texte, licences, confidentialité'**
  String get parametresAProposDetail;

  /// No description provided for @reinitTitre.
  ///
  /// In fr, this message translates to:
  /// **'Recommencer un livre'**
  String get reinitTitre;

  /// No description provided for @reinitDetail.
  ///
  /// In fr, this message translates to:
  /// **'Efface votre progression dans ce livre'**
  String get reinitDetail;

  /// No description provided for @reinitChoix.
  ///
  /// In fr, this message translates to:
  /// **'Quel livre recommencer ?'**
  String get reinitChoix;

  /// No description provided for @reinitAucun.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez encore commencé aucun livre.'**
  String get reinitAucun;

  /// No description provided for @reinitQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Recommencer {livre} ?'**
  String reinitQuestion(String livre);

  /// No description provided for @reinitExplication.
  ///
  /// In fr, this message translates to:
  /// **'Votre pourcentage, vos niveaux ouverts et vos versets à revoir de ce livre seront effacés. Les autres livres ne changent pas.'**
  String get reinitExplication;

  /// No description provided for @reinitContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get reinitContinuer;

  /// No description provided for @reinitAnnuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get reinitAnnuler;

  /// No description provided for @reinitSeconde.
  ///
  /// In fr, this message translates to:
  /// **'Effacer {livre} pour de bon ?'**
  String reinitSeconde(String livre);

  /// No description provided for @reinitSecondeExplication.
  ///
  /// In fr, this message translates to:
  /// **'Il n\'y a pas de retour en arrière : importer une ancienne sauvegarde ne rendra pas cette progression.'**
  String get reinitSecondeExplication;

  /// No description provided for @reinitEffacer.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get reinitEffacer;

  /// No description provided for @reinitFait.
  ///
  /// In fr, this message translates to:
  /// **'{livre} repart de zéro.'**
  String reinitFait(String livre);

  /// No description provided for @reinitEchec.
  ///
  /// In fr, this message translates to:
  /// **'La progression n\'a pas pu être effacée. Rien n\'a changé.'**
  String get reinitEchec;

  /// No description provided for @aProposTexteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Le texte'**
  String get aProposTexteTitre;

  /// No description provided for @aProposSegond.
  ///
  /// In fr, this message translates to:
  /// **'Bible Louis Segond 1910, domaine public. Texte numérique : eBible.org. Canon protestant de 66 livres.'**
  String get aProposSegond;

  /// No description provided for @aProposOpenBible.
  ///
  /// In fr, this message translates to:
  /// **'Références croisées : OpenBible.info, licence CC-BY.'**
  String get aProposOpenBible;

  /// No description provided for @aProposOpenBibleDetail.
  ///
  /// In fr, this message translates to:
  /// **'Elles servent à repérer les versets les plus connus.'**
  String get aProposOpenBibleDetail;

  /// No description provided for @aProposVoirSource.
  ///
  /// In fr, this message translates to:
  /// **'Voir le site {site}'**
  String aProposVoirSource(String site);

  /// No description provided for @aProposApplicationTitre.
  ///
  /// In fr, this message translates to:
  /// **'L\'application'**
  String get aProposApplicationTitre;

  /// No description provided for @aProposVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version de l\'application : {version}'**
  String aProposVersion(String version);

  /// No description provided for @aProposCorpus.
  ///
  /// In fr, this message translates to:
  /// **'Version du texte et des annotations : {version}'**
  String aProposCorpus(String version);

  /// No description provided for @aProposLicences.
  ///
  /// In fr, this message translates to:
  /// **'Licences des bibliothèques et des polices'**
  String get aProposLicences;

  /// No description provided for @pageIntrouvableTitre.
  ///
  /// In fr, this message translates to:
  /// **'Page introuvable'**
  String get pageIntrouvableTitre;

  /// No description provided for @pageIntrouvableTexte.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse ne correspond à aucune page de Lumière.'**
  String get pageIntrouvableTexte;

  /// No description provided for @retourAccueil.
  ///
  /// In fr, this message translates to:
  /// **'Revenir à l\'accueil'**
  String get retourAccueil;

  /// No description provided for @erreurTitre.
  ///
  /// In fr, this message translates to:
  /// **'Un problème est survenu'**
  String get erreurTitre;

  /// No description provided for @erreurTexte.
  ///
  /// In fr, this message translates to:
  /// **'Nous sommes désolés. Vous pouvez nous signaler le problème, puis revenir à l\'accueil.'**
  String get erreurTexte;

  /// No description provided for @erreurSignaler.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get erreurSignaler;

  /// No description provided for @erreurCourrielSujet.
  ///
  /// In fr, this message translates to:
  /// **'Lumière : signalement d\'un problème'**
  String get erreurCourrielSujet;

  /// Corps du courriel prérempli. Aucune donnée personnelle (Q1).
  ///
  /// In fr, this message translates to:
  /// **'Décrivez ici ce que vous faisiez quand le problème est survenu :\n\n\n---\nInformations techniques : {details}'**
  String erreurCourrielCorps(String details);

  /// No description provided for @erreurCourrielImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Aucune application de courriel n\'a pu être ouverte.'**
  String get erreurCourrielImpossible;

  /// No description provided for @chargementCorpus.
  ///
  /// In fr, this message translates to:
  /// **'Préparation des versets…'**
  String get chargementCorpus;

  /// No description provided for @chargementCorpusDetail.
  ///
  /// In fr, this message translates to:
  /// **'Lumière télécharge les versets une seule fois : ensuite, l\'application démarre directement.'**
  String get chargementCorpusDetail;

  /// No description provided for @autreOngletTitre.
  ///
  /// In fr, this message translates to:
  /// **'Lumière est ouverte dans un autre onglet'**
  String get autreOngletTitre;

  /// No description provided for @autreOngletTexte.
  ///
  /// In fr, this message translates to:
  /// **'Pour que vos réponses ne se mélangent pas, Lumière ne s\'utilise que dans un onglet à la fois. Vous pouvez fermer l\'autre, ou continuer ici : vous retrouverez votre progression.'**
  String get autreOngletTexte;

  /// No description provided for @autreOngletContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer ici'**
  String get autreOngletContinuer;

  /// No description provided for @erreurStockageTexte.
  ///
  /// In fr, this message translates to:
  /// **'Votre navigateur ne donne plus accès aux données de Lumière. Elles ont peut-être été effacées. Rechargez la page ; si votre progression n\'est plus là et que vous avez exporté une sauvegarde, vous pourrez l\'importer depuis les paramètres.'**
  String get erreurStockageTexte;

  /// No description provided for @erreurRecharger.
  ///
  /// In fr, this message translates to:
  /// **'Recharger la page'**
  String get erreurRecharger;

  /// No description provided for @bandeauReconnexion.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est déconnecté : vos nouvelles réponses restent sur cet appareil.'**
  String get bandeauReconnexion;

  /// No description provided for @bandeauReconnexionAction.
  ///
  /// In fr, this message translates to:
  /// **'Se reconnecter'**
  String get bandeauReconnexionAction;

  /// No description provided for @bandeauReconnexionPlusTard.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get bandeauReconnexionPlusTard;

  /// No description provided for @bandeauStockage.
  ///
  /// In fr, this message translates to:
  /// **'Votre navigateur peut effacer vos données de Lumière s\'il manque de place. Pensez à exporter une sauvegarde depuis les paramètres.'**
  String get bandeauStockage;

  /// No description provided for @bandeauStockageCompris.
  ///
  /// In fr, this message translates to:
  /// **'Compris'**
  String get bandeauStockageCompris;

  /// No description provided for @diagnosticTitre.
  ///
  /// In fr, this message translates to:
  /// **'Diagnostic (développement)'**
  String get diagnosticTitre;

  /// No description provided for @diagnosticStockage.
  ///
  /// In fr, this message translates to:
  /// **'Stockage : {nom}'**
  String diagnosticStockage(String nom);

  /// No description provided for @diagnosticPersistant.
  ///
  /// In fr, this message translates to:
  /// **'Stockage persistant : {etat}'**
  String diagnosticPersistant(String etat);

  /// No description provided for @diagnosticCorpus.
  ///
  /// In fr, this message translates to:
  /// **'Corpus {version} : {verset}'**
  String diagnosticCorpus(String version, String verset);

  /// No description provided for @diagnosticJournal.
  ///
  /// In fr, this message translates to:
  /// **'Journal : {n} événement(s)'**
  String diagnosticJournal(int n);

  /// No description provided for @oui.
  ///
  /// In fr, this message translates to:
  /// **'oui'**
  String get oui;

  /// No description provided for @non.
  ///
  /// In fr, this message translates to:
  /// **'non'**
  String get non;

  /// No description provided for @inconnu.
  ///
  /// In fr, this message translates to:
  /// **'inconnu'**
  String get inconnu;

  /// Position dans la série, par exemple 3/12.
  ///
  /// In fr, this message translates to:
  /// **'{n}/{total}'**
  String questionProgression(int n, int total);

  /// No description provided for @questionValider.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get questionValider;

  /// No description provided for @questionSuivante.
  ///
  /// In fr, this message translates to:
  /// **'Question suivante'**
  String get questionSuivante;

  /// No description provided for @questionVoirBilan.
  ///
  /// In fr, this message translates to:
  /// **'Voir le bilan'**
  String get questionVoirBilan;

  /// No description provided for @questionAbandonner.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get questionAbandonner;

  /// No description provided for @questionAbandonnerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner la série ?'**
  String get questionAbandonnerTitre;

  /// No description provided for @questionAbandonnerTexte.
  ///
  /// In fr, this message translates to:
  /// **'La série ne sera pas validée. Les questions déjà répondues restent comptées.'**
  String get questionAbandonnerTexte;

  /// No description provided for @questionAbandonnerConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get questionAbandonnerConfirmer;

  /// No description provided for @questionContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer la série'**
  String get questionContinuer;

  /// No description provided for @questionCaseBonne.
  ///
  /// In fr, this message translates to:
  /// **'{reponse} : bonne réponse'**
  String questionCaseBonne(String reponse);

  /// No description provided for @questionCaseVotreBonne.
  ///
  /// In fr, this message translates to:
  /// **'{reponse} : votre réponse, juste'**
  String questionCaseVotreBonne(String reponse);

  /// No description provided for @questionCaseVotreFausse.
  ///
  /// In fr, this message translates to:
  /// **'{reponse} : votre réponse, fausse'**
  String questionCaseVotreFausse(String reponse);

  /// No description provided for @questionVrai.
  ///
  /// In fr, this message translates to:
  /// **'Vrai'**
  String get questionVrai;

  /// No description provided for @questionFaux.
  ///
  /// In fr, this message translates to:
  /// **'Faux'**
  String get questionFaux;

  /// No description provided for @questionTrou.
  ///
  /// In fr, this message translates to:
  /// **'Mot manquant {n}'**
  String questionTrou(int n);

  /// No description provided for @questionTrouUnique.
  ///
  /// In fr, this message translates to:
  /// **'Mot manquant'**
  String get questionTrouUnique;

  /// Ce que dit le lecteur d'écran à la place de « 3/12 ».
  ///
  /// In fr, this message translates to:
  /// **'Question {n} sur {total}'**
  String questionProgressionLue(int n, int total);

  /// No description provided for @questionMonter.
  ///
  /// In fr, this message translates to:
  /// **'Monter'**
  String get questionMonter;

  /// No description provided for @questionDescendre.
  ///
  /// In fr, this message translates to:
  /// **'Descendre'**
  String get questionDescendre;

  /// No description provided for @questionMonterElement.
  ///
  /// In fr, this message translates to:
  /// **'Monter : {element}'**
  String questionMonterElement(String element);

  /// No description provided for @questionDescendreElement.
  ///
  /// In fr, this message translates to:
  /// **'Descendre : {element}'**
  String questionDescendreElement(String element);

  /// Un élément à remettre dans l'ordre, pour le lecteur d'écran.
  ///
  /// In fr, this message translates to:
  /// **'Place {n} sur {total} : {element}'**
  String questionPlace(int n, int total, String element);

  /// No description provided for @questionJuste.
  ///
  /// In fr, this message translates to:
  /// **'Juste !'**
  String get questionJuste;

  /// No description provided for @questionFausse.
  ///
  /// In fr, this message translates to:
  /// **'Ce n\'est pas la bonne réponse.'**
  String get questionFausse;

  /// No description provided for @questionReponseAttendue.
  ///
  /// In fr, this message translates to:
  /// **'Réponse attendue : {reponse}'**
  String questionReponseAttendue(String reponse);

  /// No description provided for @questionMotsManquants.
  ///
  /// In fr, this message translates to:
  /// **'Il manquait : {mots}'**
  String questionMotsManquants(String mots);

  /// No description provided for @questionMotsEnTrop.
  ///
  /// In fr, this message translates to:
  /// **'En trop : {mots}'**
  String questionMotsEnTrop(String mots);

  /// No description provided for @questionReference.
  ///
  /// In fr, this message translates to:
  /// **'{livre} {chapitre}:{verset}'**
  String questionReference(String livre, int chapitre, int verset);

  /// No description provided for @outilsTestTitre.
  ///
  /// In fr, this message translates to:
  /// **'Outils de test'**
  String get outilsTestTitre;

  /// No description provided for @outilsTestAvertissement.
  ///
  /// In fr, this message translates to:
  /// **'Pour les essais seulement : absents de l\'application publiée.'**
  String get outilsTestAvertissement;

  /// No description provided for @outilsTestHorloge.
  ///
  /// In fr, this message translates to:
  /// **'{jours, plural, =0{Horloge : heure réelle.} =1{Horloge : avancée d\'1 jour.} other{Horloge : avancée de {jours} jours.}}'**
  String outilsTestHorloge(int jours);

  /// No description provided for @outilsTestAvancerUnJour.
  ///
  /// In fr, this message translates to:
  /// **'Avancer d\'un jour'**
  String get outilsTestAvancerUnJour;

  /// No description provided for @outilsTestRemettreHorloge.
  ///
  /// In fr, this message translates to:
  /// **'Revenir à l\'heure réelle'**
  String get outilsTestRemettreHorloge;

  /// No description provided for @outilsTestLigneCorpus.
  ///
  /// In fr, this message translates to:
  /// **'Ligne de grille : celle du niveau.'**
  String get outilsTestLigneCorpus;

  /// No description provided for @outilsTestLigneForcee.
  ///
  /// In fr, this message translates to:
  /// **'Ligne de grille imposée : {ligne}.'**
  String outilsTestLigneForcee(int ligne);

  /// No description provided for @outilsTestLigneAucune.
  ///
  /// In fr, this message translates to:
  /// **'Celle du niveau'**
  String get outilsTestLigneAucune;

  /// No description provided for @outilsTestProvoquerErreur.
  ///
  /// In fr, this message translates to:
  /// **'Provoquer une erreur'**
  String get outilsTestProvoquerErreur;

  /// Annoncé aux lecteurs d'écran pendant la construction d'une série ou d'un bilan.
  ///
  /// In fr, this message translates to:
  /// **'Calcul en cours'**
  String get calculEnCours;

  /// No description provided for @serieChargement.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de la série…'**
  String get serieChargement;

  /// No description provided for @serieEpuisee.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez vu tous les versets de ce niveau.'**
  String get serieEpuisee;

  /// No description provided for @serieVerrouillee.
  ///
  /// In fr, this message translates to:
  /// **'Ce niveau est encore verrouillé. Validez {n} séries du niveau précédent pour l\'ouvrir.'**
  String serieVerrouillee(int n);

  /// No description provided for @serieTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Série terminée : {score}/{total}.'**
  String serieTerminee(int score, int total);

  /// No description provided for @serieRetourLivre.
  ///
  /// In fr, this message translates to:
  /// **'Revenir au livre'**
  String get serieRetourLivre;

  /// No description provided for @bilanTitre.
  ///
  /// In fr, this message translates to:
  /// **'Bilan de la série'**
  String get bilanTitre;

  /// No description provided for @bilanScore.
  ///
  /// In fr, this message translates to:
  /// **'{score}/{total} bonnes réponses'**
  String bilanScore(int score, int total);

  /// No description provided for @bilanValidee.
  ///
  /// In fr, this message translates to:
  /// **'Série validée'**
  String get bilanValidee;

  /// No description provided for @bilanNonValidee.
  ///
  /// In fr, this message translates to:
  /// **'Série non validée'**
  String get bilanNonValidee;

  /// No description provided for @bilanSeuil.
  ///
  /// In fr, this message translates to:
  /// **'Pour valider : {requis} bonnes réponses sur {total} (seuil de {seuil} %).'**
  String bilanSeuil(int requis, int total, int seuil);

  /// No description provided for @bilanRevisionTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Révision terminée'**
  String get bilanRevisionTerminee;

  /// No description provided for @bilanRevisionAvancent.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucun verset n\'avance de boîte cette fois.} =1{1 verset avance d\'une boîte : vous le reverrez plus tard.} other{{n} versets avancent d\'une boîte : vous les reverrez plus tard.}}'**
  String bilanRevisionAvancent(int n);

  /// No description provided for @bilanRevisionAcquis.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 verset est acquis : il sort des révisions.} other{{n} versets sont acquis : ils sortent des révisions.}}'**
  String bilanRevisionAcquis(int n);

  /// No description provided for @bilanRevisionRetour.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 verset repart en boîte 1 : vous le reverrez demain.} other{{n} versets repartent en boîte 1 : vous les reverrez demain.}}'**
  String bilanRevisionRetour(int n);

  /// No description provided for @bilanARevoir.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 verset manqué : vous le reverrez en révision dès demain.} other{{n} versets manqués : vous les reverrez en révision dès demain.}}'**
  String bilanARevoir(int n);

  /// No description provided for @revisionIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Pas de révision à proposer pour l\'instant : il faut au moins {n} versets à revoir.'**
  String revisionIndisponible(int n);

  /// No description provided for @revisionSansQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Pas de nouvelle question à poser sur ces versets pour l\'instant. Ils restent à revoir.'**
  String get revisionSansQuestion;

  /// No description provided for @accueilRevision.
  ///
  /// In fr, this message translates to:
  /// **'{livre} : {n} versets à revoir'**
  String accueilRevision(String livre, int n);

  /// No description provided for @bilanLivre.
  ///
  /// In fr, this message translates to:
  /// **'{livre} : {avant} % avant cette série, {apres} % maintenant.'**
  String bilanLivre(String livre, int avant, int apres);

  /// No description provided for @bilanLivreVersets.
  ///
  /// In fr, this message translates to:
  /// **'{livre} : {nouveaux, plural, =1{1 nouveau verset vu} other{{nouveaux} nouveaux versets vus}} dans cette série. Vous en avez vu {vus} sur {total}.'**
  String bilanLivreVersets(String livre, int nouveaux, int vus, int total);

  /// No description provided for @bilanPalier.
  ///
  /// In fr, this message translates to:
  /// **'Palier atteint : {palier} % du livre.'**
  String bilanPalier(int palier);

  /// No description provided for @bilanNiveauOuvert.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {n} ouvert.'**
  String bilanNiveauOuvert(int n);

  /// No description provided for @bilanNiveauTermine.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {n} terminé : tous ses versets sont vus.'**
  String bilanNiveauTermine(int n);

  /// Titre de la table des livres, comme sur la page de titre d'une Bible imprimée.
  ///
  /// In fr, this message translates to:
  /// **'La Sainte Bible'**
  String get bibleTitre;

  /// No description provided for @bibleVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version Louis Segond 1910'**
  String get bibleVersion;

  /// No description provided for @bibleTableTitre.
  ///
  /// In fr, this message translates to:
  /// **'Table des livres'**
  String get bibleTableTitre;

  /// No description provided for @bibleAncienTestament.
  ///
  /// In fr, this message translates to:
  /// **'Ancien Testament'**
  String get bibleAncienTestament;

  /// No description provided for @bibleNouveauTestament.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau Testament'**
  String get bibleNouveauTestament;

  /// No description provided for @bibleChargement.
  ///
  /// In fr, this message translates to:
  /// **'Ouverture de la Bible…'**
  String get bibleChargement;

  /// No description provided for @bibleReprendre.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre : {livre} {chapitre}'**
  String bibleReprendre(String livre, int chapitre);

  /// No description provided for @bibleLivreSemantique.
  ///
  /// In fr, this message translates to:
  /// **'{livre}, {n, plural, =1{1 chapitre} other{{n} chapitres}}'**
  String bibleLivreSemantique(String livre, int n);

  /// Le livre et le chapitre, par exemple « Psaumes 23 ».
  ///
  /// In fr, this message translates to:
  /// **'{livre} {chapitre}'**
  String bibleReference(String livre, int chapitre);

  /// No description provided for @bibleChapitre.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre {n}'**
  String bibleChapitre(int n);

  /// No description provided for @bibleChoisirChapitre.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un chapitre'**
  String get bibleChoisirChapitre;

  /// No description provided for @bibleChoisirChapitreDe.
  ///
  /// In fr, this message translates to:
  /// **'{livre} : les chapitres'**
  String bibleChoisirChapitreDe(String livre);

  /// No description provided for @bibleChapitreSuivant.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre suivant : {reference}'**
  String bibleChapitreSuivant(String reference);

  /// No description provided for @bibleChapitrePrecedent.
  ///
  /// In fr, this message translates to:
  /// **'Chapitre précédent : {reference}'**
  String bibleChapitrePrecedent(String reference);

  /// No description provided for @bibleVerset.
  ///
  /// In fr, this message translates to:
  /// **'Verset {n}'**
  String bibleVerset(int n);

  /// No description provided for @videoVoir.
  ///
  /// In fr, this message translates to:
  /// **'Voir la vidéo'**
  String get videoVoir;

  /// No description provided for @videoBible.
  ///
  /// In fr, this message translates to:
  /// **'La Bible en vidéo'**
  String get videoBible;

  /// No description provided for @videoAncienTestament.
  ///
  /// In fr, this message translates to:
  /// **'L\'Ancien Testament en vidéo'**
  String get videoAncienTestament;

  /// No description provided for @videoNouveauTestament.
  ///
  /// In fr, this message translates to:
  /// **'Le Nouveau Testament en vidéo'**
  String get videoNouveauTestament;

  /// No description provided for @videoFermer.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get videoFermer;

  /// No description provided for @videoRegarder.
  ///
  /// In fr, this message translates to:
  /// **'Regarder'**
  String get videoRegarder;

  /// No description provided for @videoChapitres.
  ///
  /// In fr, this message translates to:
  /// **'Chapitres {premier} à {dernier}'**
  String videoChapitres(int premier, int dernier);

  /// No description provided for @videoAuteur.
  ///
  /// In fr, this message translates to:
  /// **'Résumé animé créé par BibleProject, qui en est propriétaire. Il explique avec ses propres mots et ne remplace pas le texte de la Bible.'**
  String get videoAuteur;

  /// No description provided for @videoYoutube.
  ///
  /// In fr, this message translates to:
  /// **'La vidéo vient de YouTube et demande une connexion internet. YouTube reçoit votre adresse IP seulement si vous la lancez.'**
  String get videoYoutube;

  /// No description provided for @videoEchec.
  ///
  /// In fr, this message translates to:
  /// **'La vidéo ne s\'est pas ouverte. Vérifiez votre connexion, puis réessayez.'**
  String get videoEchec;

  /// No description provided for @aProposConfidentialite.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get aProposConfidentialite;

  /// No description provided for @aProposConfidentialiteTexte.
  ///
  /// In fr, this message translates to:
  /// **'Lumière s\'utilise sans compte : la progression reste sur l\'appareil. Si vous choisissez une connexion Google, le serveur enregistre l\'adresse électronique, l\'identifiant Google et les événements de jeu, uniquement pour retrouver la progression sur vos autres appareils. Hébergement prévu : Oracle Cloud, dans l\'Union européenne. Conservation jusqu\'à la suppression du compte, puis 30 jours dans les sauvegardes. Si vous jouez à plusieurs, votre prénom est montré aux joueurs de la même partie. Les messages écrits pendant une partie passent par le serveur et n\'y sont pas gardés. Dès qu\'un joueur parle au micro, sa voix va directement aux appareils des autres joueurs : elle ne passe pas par le serveur et n\'est jamais enregistrée. Son appareil et les leurs voient alors l\'adresse IP l\'un de l\'autre, même chez ceux qui ne parlent pas. Vos camarades et les comptes que vous bloquez sont enregistrés avec votre compte. Vous pouvez exporter ou supprimer ces données depuis l\'écran Compte. Les rapports de plantage, s\'ils sont activés, sont envoyés au service Sentry et ne contiennent ni texte saisi, ni identifiant de profil, ni adresse IP. Les vidéos sont jouées par YouTube (Google), qui reçoit votre adresse IP seulement quand vous en lancez une.'**
  String get aProposConfidentialiteTexte;

  /// No description provided for @compteAnnuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get compteAnnuler;

  /// No description provided for @compteAReconnecter.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a pris fin. Reconnectez-vous au même compte pour reprendre la sauvegarde. Rien n\'est perdu sur cet appareil.'**
  String get compteAReconnecter;

  /// No description provided for @compteAutre.
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil a déjà été synchronisé avec un autre compte. La fusion est refusée.'**
  String get compteAutre;

  /// No description provided for @compteConnexion.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter avec Google'**
  String get compteConnexion;

  /// No description provided for @compteContinuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get compteContinuer;

  /// No description provided for @compteDeconnexion.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get compteDeconnexion;

  /// No description provided for @compteEchecExport.
  ///
  /// In fr, this message translates to:
  /// **'L\'export n\'a pas pu être fait. Vérifiez votre connexion, puis réessayez.'**
  String get compteEchecExport;

  /// No description provided for @compteEchecSuppression.
  ///
  /// In fr, this message translates to:
  /// **'Le compte n\'a pas été supprimé. Vérifiez votre connexion, puis réessayez.'**
  String get compteEchecSuppression;

  /// No description provided for @compteEchecConnexion.
  ///
  /// In fr, this message translates to:
  /// **'La connexion n\'a pas abouti. Vérifiez votre réseau, puis réessayez.'**
  String get compteEchecConnexion;

  /// No description provided for @compteEchecEffacement.
  ///
  /// In fr, this message translates to:
  /// **'La progression de cet appareil n\'a pas pu être effacée.'**
  String get compteEchecEffacement;

  /// No description provided for @compteEffacerConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Toute la progression de cet appareil sera effacée, sans retour possible.'**
  String get compteEffacerConfirmation;

  /// No description provided for @compteNonEnvoyees.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 réponse de cet appareil n\'est pas encore sur votre compte. Elle sera perdue.} other{{n} réponses de cet appareil ne sont pas encore sur votre compte. Elles seront perdues.}}'**
  String compteNonEnvoyees(int n);

  /// No description provided for @compteEffacer.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les données de cet appareil puis se connecter'**
  String get compteEffacer;

  /// No description provided for @compteExplication.
  ///
  /// In fr, this message translates to:
  /// **'Votre progression sera sauvegardée et retrouvée sur vos autres appareils. L\'application reste utilisable sans compte.'**
  String get compteExplication;

  /// No description provided for @compteExporter.
  ///
  /// In fr, this message translates to:
  /// **'Exporter mes données'**
  String get compteExporter;

  /// No description provided for @compteFusion.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 réponse de cet appareil a été ajoutée} other{{n} réponses de cet appareil ont été ajoutées}} à votre compte.'**
  String compteFusion(int n);

  /// No description provided for @compteGarder.
  ///
  /// In fr, this message translates to:
  /// **'Garder la progression'**
  String get compteGarder;

  /// No description provided for @compteGarderQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Garder la progression sur cet appareil ?'**
  String get compteGarderQuestion;

  /// No description provided for @compteIndicateurNonConnecte.
  ///
  /// In fr, this message translates to:
  /// **'Non connecté'**
  String get compteIndicateurNonConnecte;

  /// No description provided for @compteNonConfigure.
  ///
  /// In fr, this message translates to:
  /// **'Le projet Google Cloud n\'est pas encore créé. Vous pouvez continuer sans compte.'**
  String get compteNonConfigure;

  /// No description provided for @compteOublier.
  ///
  /// In fr, this message translates to:
  /// **'Oublier la progression de cet appareil'**
  String get compteOublier;

  /// No description provided for @compteSupprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get compteSupprimer;

  /// No description provided for @compteSupprimer1.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le compte sur le serveur ? La progression de cet appareil est conservée.'**
  String get compteSupprimer1;

  /// No description provided for @compteSupprimer2.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez une seconde fois la suppression du compte.'**
  String get compteSupprimer2;

  /// No description provided for @compteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get compteTitre;

  /// No description provided for @camaradesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Camarades'**
  String get camaradesTitre;

  /// No description provided for @camaradesAucun.
  ///
  /// In fr, this message translates to:
  /// **'Personne pour l\'instant. À la fin d\'une partie, vous pouvez proposer à un joueur de devenir camarades.'**
  String get camaradesAucun;

  /// No description provided for @camaradesChargement.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des camarades…'**
  String get camaradesChargement;

  /// No description provided for @camaradesErreur.
  ///
  /// In fr, this message translates to:
  /// **'Cela n\'a pas marché. Vérifiez votre connexion, puis réessayez.'**
  String get camaradesErreur;

  /// No description provided for @camaradesReessayer.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get camaradesReessayer;

  /// No description provided for @camaradesImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Ce n\'est pas possible avec ce joueur.'**
  String get camaradesImpossible;

  /// No description provided for @camaradesRecue.
  ///
  /// In fr, this message translates to:
  /// **'{nom} propose de devenir camarades'**
  String camaradesRecue(String nom);

  /// No description provided for @camaradesAccepter.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get camaradesAccepter;

  /// No description provided for @camaradesRefuser.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get camaradesRefuser;

  /// No description provided for @camaradesRetirer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get camaradesRetirer;

  /// No description provided for @camaradesRetirerQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {nom} de vos camarades ?'**
  String camaradesRetirerQuestion(String nom);

  /// No description provided for @camaradesBloquer.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get camaradesBloquer;

  /// No description provided for @camaradesBloquerQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer {nom} ? Vous ne pourrez plus être camarades ni jouer dans la même partie.'**
  String camaradesBloquerQuestion(String nom);

  /// No description provided for @camaradesDebloquer.
  ///
  /// In fr, this message translates to:
  /// **'Débloquer'**
  String get camaradesDebloquer;

  /// No description provided for @camaradesBloque.
  ///
  /// In fr, this message translates to:
  /// **'Compte bloqué'**
  String get camaradesBloque;

  /// No description provided for @camaradesEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get camaradesEnvoyee;

  /// No description provided for @camaradesDeja.
  ///
  /// In fr, this message translates to:
  /// **'Camarades'**
  String get camaradesDeja;

  /// No description provided for @camaradesProposer.
  ///
  /// In fr, this message translates to:
  /// **'Devenir camarades'**
  String get camaradesProposer;

  /// No description provided for @camaradesBilan.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer ensemble plus tard'**
  String get camaradesBilan;

  /// No description provided for @inviterTitre.
  ///
  /// In fr, this message translates to:
  /// **'Inviter un camarade'**
  String get inviterTitre;

  /// No description provided for @inviterAide.
  ///
  /// In fr, this message translates to:
  /// **'L\'invitation apparaît chez votre camarade, dans « Jouer ensemble ».'**
  String get inviterAide;

  /// No description provided for @inviterBouton.
  ///
  /// In fr, this message translates to:
  /// **'Inviter'**
  String get inviterBouton;

  /// No description provided for @inviterFait.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée'**
  String get inviterFait;

  /// No description provided for @invitationRecue.
  ///
  /// In fr, this message translates to:
  /// **'{nom} vous invite à jouer'**
  String invitationRecue(String nom);

  /// No description provided for @invitationPartie.
  ///
  /// In fr, this message translates to:
  /// **'{livre}, niveau {niveau}'**
  String invitationPartie(String livre, int niveau);

  /// No description provided for @sauvegardeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde'**
  String get sauvegardeTitre;

  /// No description provided for @sauvegardeExporter.
  ///
  /// In fr, this message translates to:
  /// **'Exporter ma progression'**
  String get sauvegardeExporter;

  /// No description provided for @sauvegardeExporterDetail.
  ///
  /// In fr, this message translates to:
  /// **'Garder toutes vos réponses dans un fichier'**
  String get sauvegardeExporterDetail;

  /// No description provided for @sauvegardeImporter.
  ///
  /// In fr, this message translates to:
  /// **'Importer une sauvegarde'**
  String get sauvegardeImporter;

  /// No description provided for @sauvegardeImporterDetail.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter les réponses d\'un fichier, sans rien effacer ici'**
  String get sauvegardeImporterDetail;

  /// No description provided for @sauvegardeImportee.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Rien de nouveau : ces réponses étaient déjà là.} =1{1 réponse ajoutée.} other{{n} réponses ajoutées.}}'**
  String sauvegardeImportee(int n);

  /// No description provided for @sauvegardeIllisible.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n\'est pas une sauvegarde de Lumière, ou il est abîmé. Rien n\'a changé.'**
  String get sauvegardeIllisible;

  /// No description provided for @sauvegardeVersionInconnue.
  ///
  /// In fr, this message translates to:
  /// **'Cette sauvegarde vient d\'une autre version de Lumière. Mettez l\'application à jour, puis réessayez.'**
  String get sauvegardeVersionInconnue;

  /// No description provided for @sauvegardeEchecExport.
  ///
  /// In fr, this message translates to:
  /// **'La sauvegarde n\'a pas pu être créée. Réessayez.'**
  String get sauvegardeEchecExport;

  /// No description provided for @sauvegardeEchecImport.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier n\'a pas pu être importé. Réessayez.'**
  String get sauvegardeEchecImport;

  /// No description provided for @supprimerCompteTexte.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez Lumière, puis Paramètres, Compte, et Supprimer mon compte. Si vous n\'avez plus l\'application, écrivez à l\'adresse de contact du domaine dès qu\'il est en place. Aucun domaine n\'est acheté pour l\'instant.'**
  String get supprimerCompteTexte;

  /// No description provided for @supprimerCompteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer un compte'**
  String get supprimerCompteTitre;

  /// No description provided for @jouerEnsemble.
  ///
  /// In fr, this message translates to:
  /// **'Jouer ensemble'**
  String get jouerEnsemble;

  /// No description provided for @jouerIntro.
  ///
  /// In fr, this message translates to:
  /// **'Répondez ensemble aux mêmes questions, de 2 à 4 joueurs : avec vos proches grâce à un code, ou dans une partie ouverte à tous.'**
  String get jouerIntro;

  /// No description provided for @jouerSansCompte.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour jouer avec d\'autres personnes'**
  String get jouerSansCompte;

  /// No description provided for @jouerVersCompte.
  ///
  /// In fr, this message translates to:
  /// **'Aller au compte'**
  String get jouerVersCompte;

  /// No description provided for @jouerCreer.
  ///
  /// In fr, this message translates to:
  /// **'Créer une partie'**
  String get jouerCreer;

  /// No description provided for @jouerRejoindre.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get jouerRejoindre;

  /// No description provided for @jouerEntrerCode.
  ///
  /// In fr, this message translates to:
  /// **'Entrer un code'**
  String get jouerEntrerCode;

  /// No description provided for @jouerOuvertes.
  ///
  /// In fr, this message translates to:
  /// **'Parties ouvertes à tous'**
  String get jouerOuvertes;

  /// No description provided for @jouerOuvertesAttente.
  ///
  /// In fr, this message translates to:
  /// **'Recherche des parties…'**
  String get jouerOuvertesAttente;

  /// No description provided for @jouerOuvertesAucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucune partie ouverte en ce moment. Créez la vôtre et ouvrez-la à tous.'**
  String get jouerOuvertesAucune;

  /// No description provided for @jouerOuvertesErreur.
  ///
  /// In fr, this message translates to:
  /// **'La liste n\'a pas pu être chargée. Vérifiez votre connexion, puis actualisez.'**
  String get jouerOuvertesErreur;

  /// No description provided for @jouerOuvertesPrenom.
  ///
  /// In fr, this message translates to:
  /// **'Les autres joueurs de la partie verront votre prénom.'**
  String get jouerOuvertesPrenom;

  /// No description provided for @jouerActualiser.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get jouerActualiser;

  /// No description provided for @jouerPartieOuverte.
  ///
  /// In fr, this message translates to:
  /// **'{livre}, niveau {niveau}'**
  String jouerPartieOuverte(String livre, int niveau);

  /// No description provided for @jouerPlacesPrises.
  ///
  /// In fr, this message translates to:
  /// **'{joueurs, plural, =1{1 joueur sur {places}} other{{joueurs} joueurs sur {places}}}'**
  String jouerPlacesPrises(int joueurs, int places);

  /// No description provided for @jouerLibre.
  ///
  /// In fr, this message translates to:
  /// **'Ouverte à tous'**
  String get jouerLibre;

  /// No description provided for @jouerLibreOui.
  ///
  /// In fr, this message translates to:
  /// **'Tout joueur connecté peut entrer sans code et verra votre prénom.'**
  String get jouerLibreOui;

  /// No description provided for @jouerLibreNon.
  ///
  /// In fr, this message translates to:
  /// **'Seules les personnes qui ont le code peuvent entrer.'**
  String get jouerLibreNon;

  /// No description provided for @jouerLivre.
  ///
  /// In fr, this message translates to:
  /// **'Livre'**
  String get jouerLivre;

  /// No description provided for @jouerNiveau.
  ///
  /// In fr, this message translates to:
  /// **'Niveau'**
  String get jouerNiveau;

  /// No description provided for @jouerPlaces.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de joueurs'**
  String get jouerPlaces;

  /// No description provided for @jouerCreerBouton.
  ///
  /// In fr, this message translates to:
  /// **'Créer la partie'**
  String get jouerCreerBouton;

  /// No description provided for @jouerCode.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get jouerCode;

  /// No description provided for @jouerCopier.
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get jouerCopier;

  /// No description provided for @jouerAttenteCode.
  ///
  /// In fr, this message translates to:
  /// **'Donnez ce code à vos proches pour qu\'ils entrent.'**
  String get jouerAttenteCode;

  /// No description provided for @jouerAttenteLibre.
  ///
  /// In fr, this message translates to:
  /// **'Partie ouverte à tous : elle est dans la liste. Vos proches peuvent aussi entrer avec ce code.'**
  String get jouerAttenteLibre;

  /// No description provided for @jouerPresents.
  ///
  /// In fr, this message translates to:
  /// **'Présents'**
  String get jouerPresents;

  /// No description provided for @jouerAttendus.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{La salle est complète.} =1{Encore 1 joueur.} other{Encore {n} joueurs.}}'**
  String jouerAttendus(int n);

  /// No description provided for @jouerAnnuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get jouerAnnuler;

  /// No description provided for @jouerQuitter.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get jouerQuitter;

  /// No description provided for @jouerCommencer.
  ///
  /// In fr, this message translates to:
  /// **'Commencer à ce nombre'**
  String get jouerCommencer;

  /// No description provided for @jouerAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'La partie a été annulée'**
  String get jouerAnnulee;

  /// No description provided for @jouerCodeChamp.
  ///
  /// In fr, this message translates to:
  /// **'Code de la partie'**
  String get jouerCodeChamp;

  /// No description provided for @jouerCodeInconnu.
  ///
  /// In fr, this message translates to:
  /// **'Code inconnu'**
  String get jouerCodeInconnu;

  /// No description provided for @jouerSallePleine.
  ///
  /// In fr, this message translates to:
  /// **'La salle est pleine'**
  String get jouerSallePleine;

  /// No description provided for @jouerSalleExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Ce code a expiré'**
  String get jouerSalleExpiree;

  /// No description provided for @jouerSalleAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'La partie a été annulée'**
  String get jouerSalleAnnulee;

  /// No description provided for @jouerLivreInsuffisant.
  ///
  /// In fr, this message translates to:
  /// **'Ce livre n\'a pas assez de versets pour ce niveau'**
  String get jouerLivreInsuffisant;

  /// No description provided for @jouerErreur.
  ///
  /// In fr, this message translates to:
  /// **'La partie n\'a pas pu s\'ouvrir. Réessayez.'**
  String get jouerErreur;

  /// No description provided for @jouerListeFigee.
  ///
  /// In fr, this message translates to:
  /// **'La liste des présents ne se met plus à jour.'**
  String get jouerListeFigee;

  /// No description provided for @partieReponseEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Réponse envoyée'**
  String get partieReponseEnvoyee;

  /// No description provided for @partieScore.
  ///
  /// In fr, this message translates to:
  /// **'{nom} : {score}'**
  String partieScore(String nom, int score);

  /// No description provided for @partieJuste.
  ///
  /// In fr, this message translates to:
  /// **'juste'**
  String get partieJuste;

  /// No description provided for @partieRate.
  ///
  /// In fr, this message translates to:
  /// **'raté'**
  String get partieRate;

  /// No description provided for @partieRang.
  ///
  /// In fr, this message translates to:
  /// **'{rang}. {nom} — {score} / 10'**
  String partieRang(int rang, String nom, int score);

  /// No description provided for @partieRetourLivres.
  ///
  /// In fr, this message translates to:
  /// **'Retour aux livres'**
  String get partieRetourLivres;

  /// No description provided for @partieTropTard.
  ///
  /// In fr, this message translates to:
  /// **'Trop tard : le temps de cette question est écoulé.'**
  String get partieTropTard;

  /// No description provided for @partieAbsent.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez été absent plus d\'une minute. Les autres joueurs finissent la partie.'**
  String get partieAbsent;

  /// No description provided for @partieNonEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur n\'a pas confirmé votre réponse. Vérifiez votre connexion, puis réessayez. Si la première est arrivée, c\'est elle qui compte.'**
  String get partieNonEnvoyee;

  /// No description provided for @partieTempsRestant.
  ///
  /// In fr, this message translates to:
  /// **'Il reste {secondes} s'**
  String partieTempsRestant(int secondes);

  /// No description provided for @partieTempsRestantLu.
  ///
  /// In fr, this message translates to:
  /// **'{secondes, plural, =1{Il reste 1 seconde} other{Il reste {secondes} secondes}}'**
  String partieTempsRestantLu(int secondes);

  /// No description provided for @partieTempsEcoule.
  ///
  /// In fr, this message translates to:
  /// **'Temps écoulé'**
  String get partieTempsEcoule;

  /// No description provided for @partieSeul.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes seul. La partie s\'arrête.'**
  String get partieSeul;

  /// No description provided for @partieQuitter.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get partieQuitter;

  /// No description provided for @discussionChamp.
  ///
  /// In fr, this message translates to:
  /// **'Écrire un message'**
  String get discussionChamp;

  /// No description provided for @discussionEnvoyer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get discussionEnvoyer;

  /// No description provided for @discussionFermee.
  ///
  /// In fr, this message translates to:
  /// **'La discussion reprend après la correction.'**
  String get discussionFermee;

  /// No description provided for @discussionVous.
  ///
  /// In fr, this message translates to:
  /// **'Vous'**
  String get discussionVous;

  /// No description provided for @discussionAuteur.
  ///
  /// In fr, this message translates to:
  /// **'{nom} : '**
  String discussionAuteur(String nom);

  /// No description provided for @discussionDebit.
  ///
  /// In fr, this message translates to:
  /// **'Trop de messages. Attendez un peu avant d\'écrire encore.'**
  String get discussionDebit;

  /// No description provided for @discussionTropLong.
  ///
  /// In fr, this message translates to:
  /// **'Un message fait au plus 200 caractères.'**
  String get discussionTropLong;

  /// No description provided for @discussionNonEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Le message n\'est pas parti. Réessayez.'**
  String get discussionNonEnvoye;

  /// No description provided for @voixParler.
  ///
  /// In fr, this message translates to:
  /// **'Maintenir pour parler'**
  String get voixParler;

  /// No description provided for @voixConnexion.
  ///
  /// In fr, this message translates to:
  /// **'Connexion…'**
  String get voixConnexion;

  /// No description provided for @voixParle.
  ///
  /// In fr, this message translates to:
  /// **'On vous entend'**
  String get voixParle;

  /// No description provided for @voixIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Le micro est désactivé. La discussion écrite reste disponible.'**
  String get voixIndisponible;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
