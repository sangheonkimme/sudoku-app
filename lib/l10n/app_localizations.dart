import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
  ];

  /// App title displayed on home screen
  ///
  /// In en, this message translates to:
  /// **'SUDOKU'**
  String get appTitle;

  /// Button to start a new game
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// Button to continue a saved game
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// Button to view game records
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// Button to open settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Title for difficulty selection screen
  ///
  /// In en, this message translates to:
  /// **'Select Difficulty'**
  String get selectDifficulty;

  /// Easy difficulty level
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// Medium difficulty level
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// Hard difficulty level
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// Expert difficulty level
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expert;

  /// Range of blank cells for difficulty
  ///
  /// In en, this message translates to:
  /// **'Blanks {min}-{max}'**
  String blanksRange(int min, int max);

  /// Timer label
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// Difficulty label
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// Memo mode toggle
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get memo;

  /// Undo button
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Erase button
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// Hint button
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// Hint button with remaining count
  ///
  /// In en, this message translates to:
  /// **'Hint ({count})'**
  String hintCount(int count);

  /// Game clear celebration title
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get congratulations;

  /// Label for time spent
  ///
  /// In en, this message translates to:
  /// **'Time Spent'**
  String get timeSpent;

  /// Label for hints used count
  ///
  /// In en, this message translates to:
  /// **'Hints Used'**
  String get hintsUsed;

  /// Home button
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Total games played label
  ///
  /// In en, this message translates to:
  /// **'Total Games'**
  String get totalGames;

  /// Total games cleared label
  ///
  /// In en, this message translates to:
  /// **'Total Clears'**
  String get totalClears;

  /// No record placeholder
  ///
  /// In en, this message translates to:
  /// **'--:--'**
  String get noRecord;

  /// Setting for error highlighting
  ///
  /// In en, this message translates to:
  /// **'Error Highlight'**
  String get errorHighlight;

  /// Setting for same number highlighting
  ///
  /// In en, this message translates to:
  /// **'Same Number Highlight'**
  String get sameNumberHighlight;

  /// Setting for dark mode
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// Setting for sound
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// Setting for vibration
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Message when no hints remaining
  ///
  /// In en, this message translates to:
  /// **'No free hints left. Rewarded ad flow is placeholder in this MVP.'**
  String get noFreeHints;

  /// Banner ad placeholder
  ///
  /// In en, this message translates to:
  /// **'Banner Ad 320x50'**
  String get bannerAd;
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
      <String>['en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
