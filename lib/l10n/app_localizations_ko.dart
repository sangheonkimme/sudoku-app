// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '스도쿠';

  @override
  String get newGame => '새 게임';

  @override
  String get continueGame => '이어하기';

  @override
  String get records => '기록';

  @override
  String get settings => '설정';

  @override
  String get selectDifficulty => '난이도 선택';

  @override
  String get easy => '쉬움';

  @override
  String get medium => '보통';

  @override
  String get hard => '어려움';

  @override
  String get expert => '전문가';

  @override
  String blanksRange(int min, int max) {
    return '빈칸 $min-$max개';
  }

  @override
  String get time => '시간';

  @override
  String get difficulty => '난이도';

  @override
  String get memo => '메모';

  @override
  String get undo => '실행취소';

  @override
  String get erase => '지우기';

  @override
  String get hint => '힌트';

  @override
  String hintCount(int count) {
    return '힌트 ($count)';
  }

  @override
  String get congratulations => '축하합니다!';

  @override
  String get timeSpent => '소요 시간';

  @override
  String get hintsUsed => '힌트 사용';

  @override
  String get home => '홈';

  @override
  String get totalGames => '총 게임 수';

  @override
  String get totalClears => '총 클리어 수';

  @override
  String get noRecord => '--:--';

  @override
  String get errorHighlight => '오류 표시';

  @override
  String get sameNumberHighlight => '같은 숫자 강조';

  @override
  String get darkMode => '다크 모드';

  @override
  String get sound => '사운드';

  @override
  String get vibration => '진동';

  @override
  String get save => '저장';

  @override
  String get back => '뒤로';

  @override
  String get noFreeHints => '남은 물음 힌트가 없습니다. 보상형 광고 플로우는 MVP에서 구현되지 않았습니다.';

  @override
  String get bannerAd => '배너 광고 320x50';
}
