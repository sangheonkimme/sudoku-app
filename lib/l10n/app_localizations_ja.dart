// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '数独';

  @override
  String get newGame => '新しいゲーム';

  @override
  String get continueGame => '続ける';

  @override
  String get records => '記録';

  @override
  String get settings => '設定';

  @override
  String get selectDifficulty => '難易度選択';

  @override
  String get easy => '簡単';

  @override
  String get medium => '普通';

  @override
  String get hard => '難しい';

  @override
  String get expert => '上級';

  @override
  String blanksRange(int min, int max) {
    return '空白 $min-$max個';
  }

  @override
  String get time => '時間';

  @override
  String get difficulty => '難易度';

  @override
  String get memo => 'メモ';

  @override
  String get undo => '元に戻す';

  @override
  String get erase => '消去';

  @override
  String get hint => 'ヒント';

  @override
  String hintCount(int count) {
    return 'ヒント ($count)';
  }

  @override
  String get congratulations => 'おめでとうございます！';

  @override
  String get timeSpent => '所要時間';

  @override
  String get hintsUsed => 'ヒント使用';

  @override
  String get home => 'ホーム';

  @override
  String get totalGames => '総ゲーム数';

  @override
  String get totalClears => '総クリア数';

  @override
  String get noRecord => '--:--';

  @override
  String get errorHighlight => 'エラー表示';

  @override
  String get sameNumberHighlight => '同じ数字の強調';

  @override
  String get darkMode => 'ダークモード';

  @override
  String get sound => 'サウンド';

  @override
  String get vibration => '振動';

  @override
  String get save => '保存';

  @override
  String get back => '戻る';

  @override
  String get noFreeHints => '無料ヒントがありません。報酬広告フローはMVPでは実装されていません。';

  @override
  String get bannerAd => 'バナー広告 320x50';
}
