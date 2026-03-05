// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SUDOKU';

  @override
  String get newGame => 'New Game';

  @override
  String get continueGame => 'Continue';

  @override
  String get records => 'Records';

  @override
  String get settings => 'Settings';

  @override
  String get selectDifficulty => 'Select Difficulty';

  @override
  String get easy => 'Easy';

  @override
  String get medium => 'Medium';

  @override
  String get hard => 'Hard';

  @override
  String get expert => 'Expert';

  @override
  String blanksRange(int min, int max) {
    return 'Blanks $min-$max';
  }

  @override
  String get time => 'Time';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get memo => 'Memo';

  @override
  String get undo => 'Undo';

  @override
  String get erase => 'Erase';

  @override
  String get hint => 'Hint';

  @override
  String hintCount(int count) {
    return 'Hint ($count)';
  }

  @override
  String get congratulations => 'Congratulations!';

  @override
  String get timeSpent => 'Time Spent';

  @override
  String get hintsUsed => 'Hints Used';

  @override
  String get home => 'Home';

  @override
  String get totalGames => 'Total Games';

  @override
  String get totalClears => 'Total Clears';

  @override
  String get noRecord => '--:--';

  @override
  String get errorHighlight => 'Error Highlight';

  @override
  String get sameNumberHighlight => 'Same Number Highlight';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get sound => 'Sound';

  @override
  String get vibration => 'Vibration';

  @override
  String get save => 'Save';

  @override
  String get back => 'Back';

  @override
  String get noFreeHints =>
      'No free hints left. Rewarded ad flow is placeholder in this MVP.';

  @override
  String get bannerAd => 'Banner Ad 320x50';
}
