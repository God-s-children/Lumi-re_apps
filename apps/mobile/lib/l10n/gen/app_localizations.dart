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

  /// No description provided for @accueilBienvenue.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue dans Lumière'**
  String get accueilBienvenue;

  /// No description provided for @accueilCommencer.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un livre'**
  String get accueilCommencer;

  /// No description provided for @livresTitre.
  ///
  /// In fr, this message translates to:
  /// **'Livres'**
  String get livresTitre;

  /// No description provided for @livreNiveau.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {n}'**
  String livreNiveau(int n);

  /// No description provided for @livreRevision.
  ///
  /// In fr, this message translates to:
  /// **'Révision'**
  String get livreRevision;

  /// No description provided for @serieTitre.
  ///
  /// In fr, this message translates to:
  /// **'Série : {nom}, niveau {n}'**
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

  /// No description provided for @aProposTitre.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get aProposTitre;

  /// No description provided for @introTitre.
  ///
  /// In fr, this message translates to:
  /// **'Introduction'**
  String get introTitre;

  /// No description provided for @ecranProvisoire.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran sera construit dans un prochain ticket.'**
  String get ecranProvisoire;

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
