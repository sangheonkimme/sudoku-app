import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = AppStorage();
  await storage.init();
  runApp(SudokuApp(storage: storage));
}

enum Difficulty {
  easy(Colors.green, 30, 35),
  medium(Colors.amber, 36, 45),
  hard(Colors.red, 46, 52),
  expert(Colors.black87, 53, 58);

  const Difficulty(this.color, this.minBlanks, this.maxBlanks);
  final Color color;
  final int minBlanks;
  final int maxBlanks;

  String get key => name;

  String label(AppLocalizations l10n) {
    switch (this) {
      case Difficulty.easy:
        return l10n.easy;
      case Difficulty.medium:
        return l10n.medium;
      case Difficulty.hard:
        return l10n.hard;
      case Difficulty.expert:
        return l10n.expert;
    }
  }
}

class AppSettings {
  const AppSettings({
    required this.errorHighlight,
    required this.sameNumberHighlight,
    required this.darkMode,
    required this.sound,
    required this.vibration,
  });

  final bool errorHighlight;
  final bool sameNumberHighlight;
  final bool darkMode;
  final bool sound;
  final bool vibration;

  factory AppSettings.defaults() {
    return const AppSettings(
      errorHighlight: true,
      sameNumberHighlight: true,
      darkMode: false,
      sound: true,
      vibration: true,
    );
  }

  AppSettings copyWith({
    bool? errorHighlight,
    bool? sameNumberHighlight,
    bool? darkMode,
    bool? sound,
    bool? vibration,
  }) {
    return AppSettings(
      errorHighlight: errorHighlight ?? this.errorHighlight,
      sameNumberHighlight: sameNumberHighlight ?? this.sameNumberHighlight,
      darkMode: darkMode ?? this.darkMode,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'errorHighlight': errorHighlight,
      'sameNumberHighlight': sameNumberHighlight,
      'darkMode': darkMode,
      'sound': sound,
      'vibration': vibration,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      errorHighlight: json['errorHighlight'] as bool? ?? true,
      sameNumberHighlight: json['sameNumberHighlight'] as bool? ?? true,
      darkMode: json['darkMode'] as bool? ?? false,
      sound: json['sound'] as bool? ?? true,
      vibration: json['vibration'] as bool? ?? true,
    );
  }
}

class AppStats {
  AppStats({
    required this.bestSeconds,
    required this.totalGames,
    required this.totalClears,
  });

  final Map<String, int> bestSeconds;
  final int totalGames;
  final int totalClears;

  factory AppStats.defaults() {
    return AppStats(
      bestSeconds: <String, int>{},
      totalGames: 0,
      totalClears: 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bestSeconds': bestSeconds,
      'totalGames': totalGames,
      'totalClears': totalClears,
    };
  }

  factory AppStats.fromJson(Map<String, dynamic> json) {
    return AppStats(
      bestSeconds: Map<String, int>.from(
        json['bestSeconds'] as Map? ?? <String, int>{},
      ),
      totalGames: json['totalGames'] as int? ?? 0,
      totalClears: json['totalClears'] as int? ?? 0,
    );
  }

  AppStats onGameStarted() {
    return AppStats(
      bestSeconds: bestSeconds,
      totalGames: totalGames + 1,
      totalClears: totalClears,
    );
  }

  AppStats onGameCleared(Difficulty difficulty, int elapsedSeconds) {
    final updatedBest = Map<String, int>.from(bestSeconds);
    final prev = updatedBest[difficulty.key];
    if (prev == null || elapsedSeconds < prev) {
      updatedBest[difficulty.key] = elapsedSeconds;
    }
    return AppStats(
      bestSeconds: updatedBest,
      totalGames: totalGames,
      totalClears: totalClears + 1,
    );
  }
}

class GameSnapshot {
  const GameSnapshot({
    required this.difficulty,
    required this.board,
    required this.solution,
    required this.givens,
    required this.notes,
    required this.elapsedSeconds,
    required this.hintsUsed,
    required this.remainingHints,
    required this.memoMode,
  });

  final Difficulty difficulty;
  final List<List<int>> board;
  final List<List<int>> solution;
  final List<List<bool>> givens;
  final Map<int, Set<int>> notes;
  final int elapsedSeconds;
  final int hintsUsed;
  final int remainingHints;
  final bool memoMode;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'difficulty': difficulty.name,
      'board': board,
      'solution': solution,
      'givens': givens,
      'elapsedSeconds': elapsedSeconds,
      'hintsUsed': hintsUsed,
      'remainingHints': remainingHints,
      'memoMode': memoMode,
      'notes': notes.map(
        (key, value) =>
            MapEntry<String, List<int>>(key.toString(), value.toList()),
      ),
    };
  }

  factory GameSnapshot.fromJson(Map<String, dynamic> json) {
    final notesRaw = Map<String, dynamic>.from(
      json['notes'] as Map? ?? <String, dynamic>{},
    );
    final notes = <int, Set<int>>{};
    for (final entry in notesRaw.entries) {
      notes[int.parse(entry.key)] = Set<int>.from(
        (entry.value as List).cast<int>(),
      );
    }
    return GameSnapshot(
      difficulty: Difficulty.values.firstWhere(
        (d) => d.name == json['difficulty'],
      ),
      board: _intGridFromDynamic(json['board']),
      solution: _intGridFromDynamic(json['solution']),
      givens: _boolGridFromDynamic(json['givens']),
      notes: notes,
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      hintsUsed: json['hintsUsed'] as int? ?? 0,
      remainingHints: json['remainingHints'] as int? ?? 3,
      memoMode: json['memoMode'] as bool? ?? false,
    );
  }
}

class MoveAction {
  const MoveAction({
    required this.row,
    required this.col,
    required this.beforeValue,
    required this.afterValue,
    required this.beforeNotes,
    required this.afterNotes,
  });

  final int row;
  final int col;
  final int beforeValue;
  final int afterValue;
  final Set<int> beforeNotes;
  final Set<int> afterNotes;
}

class GeneratedPuzzle {
  const GeneratedPuzzle({
    required this.puzzle,
    required this.solution,
    required this.givens,
  });

  final List<List<int>> puzzle;
  final List<List<int>> solution;
  final List<List<bool>> givens;
}

class AppStorage {
  static const _settingsKey = 'app.settings';
  static const _statsKey = 'app.stats';
  static const _snapshotKey = 'app.snapshot';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<AppSettings> loadSettings() async {
    final raw = _prefs?.getString(_settingsKey);
    if (raw == null) {
      return AppSettings.defaults();
    }
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs?.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<AppStats> loadStats() async {
    final raw = _prefs?.getString(_statsKey);
    if (raw == null) {
      return AppStats.defaults();
    }
    return AppStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveStats(AppStats stats) async {
    await _prefs?.setString(_statsKey, jsonEncode(stats.toJson()));
  }

  Future<GameSnapshot?> loadSnapshot() async {
    final raw = _prefs?.getString(_snapshotKey);
    if (raw == null) {
      return null;
    }
    return GameSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSnapshot(GameSnapshot snapshot) async {
    await _prefs?.setString(_snapshotKey, jsonEncode(snapshot.toJson()));
  }

  Future<void> clearSnapshot() async {
    await _prefs?.remove(_snapshotKey);
  }
}

class SudokuApp extends StatefulWidget {
  const SudokuApp({super.key, required this.storage});

  final AppStorage storage;

  @override
  State<SudokuApp> createState() => _SudokuAppState();
}

class _SudokuAppState extends State<SudokuApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  AppSettings _settings = AppSettings.defaults();
  AppStats _stats = AppStats.defaults();
  GameSnapshot? _savedSnapshot;
  bool _isLoading = true;

  NavigatorState get _navigator => _navigatorKey.currentState!;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final settings = await widget.storage.loadSettings();
    final stats = await widget.storage.loadStats();
    final snapshot = await widget.storage.loadSnapshot();
    if (!mounted) {
      return;
    }
    setState(() {
      _settings = settings;
      _stats = stats;
      _savedSnapshot = snapshot;
      _isLoading = false;
    });
  }

  Future<void> _openDifficultySelect() async {
    final selected = await _navigator.push<Difficulty>(
      MaterialPageRoute<Difficulty>(builder: (_) => const DifficultyScreen()),
    );
    if (selected == null || !mounted) {
      return;
    }
    final updatedStats = _stats.onGameStarted();
    await widget.storage.saveStats(updatedStats);
    setState(() {
      _stats = updatedStats;
    });
    final generated = SudokuGenerator.generate(selected);
    final snapshot = GameSnapshot(
      difficulty: selected,
      board: deepCopyIntGrid(generated.puzzle),
      solution: deepCopyIntGrid(generated.solution),
      givens: deepCopyBoolGrid(generated.givens),
      notes: <int, Set<int>>{},
      elapsedSeconds: 0,
      hintsUsed: 0,
      remainingHints: 3,
      memoMode: false,
    );
    await _openGame(snapshot);
  }

  Future<void> _openGame(GameSnapshot snapshot) async {
    await _navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          initialSnapshot: snapshot,
          settings: _settings,
          onSnapshotChanged: (updated) async {
            await widget.storage.saveSnapshot(updated);
            if (!mounted) {
              return;
            }
            setState(() {
              _savedSnapshot = updated;
            });
          },
          onGameCleared: (difficulty, elapsedSeconds) async {
            final updatedStats = _stats.onGameCleared(
              difficulty,
              elapsedSeconds,
            );
            await widget.storage.saveStats(updatedStats);
            await widget.storage.clearSnapshot();
            if (!mounted) {
              return;
            }
            setState(() {
              _stats = updatedStats;
              _savedSnapshot = null;
            });
          },
          onExitWithoutClear: () async {
            final latest = await widget.storage.loadSnapshot();
            if (!mounted) {
              return;
            }
            setState(() {
              _savedSnapshot = latest;
            });
          },
        ),
      ),
    );
  }

  Future<void> _openRecords() async {
    await _navigator.push(
      MaterialPageRoute<void>(builder: (_) => RecordsScreen(stats: _stats)),
    );
  }

  Future<void> _openSettings() async {
    final nextSettings = await _navigator.push<AppSettings>(
      MaterialPageRoute<AppSettings>(
        builder: (_) => SettingsScreen(settings: _settings),
      ),
    );
    if (nextSettings == null || !mounted) {
      return;
    }
    await widget.storage.saveSettings(nextSettings);
    setState(() {
      _settings = nextSettings;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('ko'), Locale('ja')],
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.dark,
        ),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Sudoku',
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ko'), Locale('ja')],
      themeMode: _settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: HomeScreen(
        hasContinue: _savedSnapshot != null,
        onNewGame: _openDifficultySelect,
        onContinue: _savedSnapshot == null
            ? null
            : () => _openGame(_savedSnapshot!),
        onRecords: _openRecords,
        onSettings: _openSettings,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.hasContinue,
    required this.onNewGame,
    required this.onContinue,
    required this.onRecords,
    required this.onSettings,
  });

  final bool hasContinue;
  final Future<void> Function() onNewGame;
  final Future<void> Function()? onContinue;
  final Future<void> Function() onRecords;
  final Future<void> Function() onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Text(
              l10n.appTitle,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 24),
            _menuButton(context, l10n.newGame, Icons.play_arrow, onNewGame),
            const SizedBox(height: 12),
            _menuButton(context, l10n.continueGame, Icons.replay, onContinue),
            const SizedBox(height: 12),
            _menuButton(context, l10n.records, Icons.bar_chart, onRecords),
            const SizedBox(height: 12),
            _menuButton(context, l10n.settings, Icons.settings, onSettings),
            const Spacer(),
            AdPlaceholder(label: l10n.bannerAd),
          ],
        ),
      ),
    );
  }

  Widget _menuButton(
    BuildContext context,
    String title,
    IconData icon,
    Future<void> Function()? action,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: action == null ? null : () => action(),
          icon: Icon(icon),
          label: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(title, style: const TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }
}

class DifficultyScreen extends StatelessWidget {
  const DifficultyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.selectDifficulty)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: Difficulty.values
            .map(
              (difficulty) => Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: difficulty.color),
                  title: Text(difficulty.label(l10n)),
                  subtitle: Text(
                    l10n.blanksRange(
                      difficulty.minBlanks,
                      difficulty.maxBlanks,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pop(difficulty),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key, required this.stats});

  final AppStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.records)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final d in Difficulty.values)
            Card(
              child: ListTile(
                title: Text(d.label(l10n)),
                trailing: Text(_formatDuration(stats.bestSeconds[d.key] ?? -1)),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: Text(l10n.totalGames),
              trailing: Text('${stats.totalGames}'),
            ),
          ),
          Card(
            child: ListTile(
              title: Text(l10n.totalClears),
              trailing: Text('${stats.totalClears}'),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.settings;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_draft),
            child: Text(l10n.save),
          ),
        ],
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(l10n.errorHighlight),
            value: _draft.errorHighlight,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(errorHighlight: v)),
          ),
          SwitchListTile(
            title: Text(l10n.sameNumberHighlight),
            value: _draft.sameNumberHighlight,
            onChanged: (v) => setState(
              () => _draft = _draft.copyWith(sameNumberHighlight: v),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.darkMode),
            value: _draft.darkMode,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(darkMode: v)),
          ),
          SwitchListTile(
            title: Text(l10n.sound),
            value: _draft.sound,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(sound: v)),
          ),
          SwitchListTile(
            title: Text(l10n.vibration),
            value: _draft.vibration,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(vibration: v)),
          ),
        ],
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.initialSnapshot,
    required this.settings,
    required this.onSnapshotChanged,
    required this.onGameCleared,
    required this.onExitWithoutClear,
  });

  final GameSnapshot initialSnapshot;
  final AppSettings settings;
  final Future<void> Function(GameSnapshot snapshot) onSnapshotChanged;
  final Future<void> Function(Difficulty difficulty, int elapsedSeconds)
  onGameCleared;
  final Future<void> Function() onExitWithoutClear;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late Difficulty _difficulty;
  late List<List<int>> _board;
  late List<List<int>> _solution;
  late List<List<bool>> _givens;
  late Map<int, Set<int>> _notes;
  int _elapsedSeconds = 0;
  int _hintsUsed = 0;
  int _remainingHints = 3;
  bool _memoMode = false;
  bool _paused = false;
  int _selectedRow = -1;
  int _selectedCol = -1;
  final List<MoveAction> _undoStack = <MoveAction>[];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _restore(widget.initialSnapshot);
    _startTimer();
  }

  void _restore(GameSnapshot snapshot) {
    _difficulty = snapshot.difficulty;
    _board = deepCopyIntGrid(snapshot.board);
    _solution = deepCopyIntGrid(snapshot.solution);
    _givens = deepCopyBoolGrid(snapshot.givens);
    _notes = snapshot.notes.map(
      (key, value) => MapEntry<int, Set<int>>(key, Set<int>.from(value)),
    );
    _elapsedSeconds = snapshot.elapsedSeconds;
    _hintsUsed = snapshot.hintsUsed;
    _remainingHints = snapshot.remainingHints;
    _memoMode = snapshot.memoMode;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted || _paused) {
        return;
      }
      setState(() {
        _elapsedSeconds += 1;
      });
      await _persistSnapshot();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int _selectedIndex() => _selectedRow * 9 + _selectedCol;

  bool get _hasSelection => _selectedRow >= 0 && _selectedCol >= 0;

  Future<void> _persistSnapshot() {
    return widget.onSnapshotChanged(
      GameSnapshot(
        difficulty: _difficulty,
        board: deepCopyIntGrid(_board),
        solution: deepCopyIntGrid(_solution),
        givens: deepCopyBoolGrid(_givens),
        notes: _notes.map(
          (key, value) => MapEntry<int, Set<int>>(key, Set<int>.from(value)),
        ),
        elapsedSeconds: _elapsedSeconds,
        hintsUsed: _hintsUsed,
        remainingHints: _remainingHints,
        memoMode: _memoMode,
      ),
    );
  }

  bool _isEditable(int row, int col) => !_givens[row][col];

  Future<void> _tapCell(int row, int col) async {
    if (_paused) {
      return;
    }
    setState(() {
      _selectedRow = row;
      _selectedCol = col;
    });
  }

  Future<void> _inputDigit(int digit) async {
    if (!_hasSelection || _paused) {
      return;
    }
    final row = _selectedRow;
    final col = _selectedCol;
    if (!_isEditable(row, col)) {
      return;
    }

    final idx = _selectedIndex();
    final beforeValue = _board[row][col];
    final beforeNotes = Set<int>.from(_notes[idx] ?? <int>{});
    int afterValue = beforeValue;
    Set<int> afterNotes = Set<int>.from(beforeNotes);

    if (_memoMode) {
      if (_board[row][col] != 0) {
        return;
      }
      if (afterNotes.contains(digit)) {
        afterNotes.remove(digit);
      } else {
        afterNotes.add(digit);
      }
      _notes[idx] = afterNotes;
    } else {
      afterValue = digit;
      _board[row][col] = digit;
      _notes.remove(idx);
      afterNotes = <int>{};
    }

    _undoStack.add(
      MoveAction(
        row: row,
        col: col,
        beforeValue: beforeValue,
        afterValue: afterValue,
        beforeNotes: beforeNotes,
        afterNotes: Set<int>.from(afterNotes),
      ),
    );

    setState(() {});
    await _persistSnapshot();
    if (!_memoMode) {
      await _checkSolved();
    }
  }

  Future<void> _erase() async {
    if (!_hasSelection || _paused) {
      return;
    }
    final row = _selectedRow;
    final col = _selectedCol;
    if (!_isEditable(row, col)) {
      return;
    }
    final idx = _selectedIndex();
    final beforeValue = _board[row][col];
    final beforeNotes = Set<int>.from(_notes[idx] ?? <int>{});

    _board[row][col] = 0;
    _notes.remove(idx);

    _undoStack.add(
      MoveAction(
        row: row,
        col: col,
        beforeValue: beforeValue,
        afterValue: 0,
        beforeNotes: beforeNotes,
        afterNotes: <int>{},
      ),
    );
    setState(() {});
    await _persistSnapshot();
  }

  Future<void> _undo() async {
    if (_undoStack.isEmpty || _paused) {
      return;
    }
    final move = _undoStack.removeLast();
    final idx = move.row * 9 + move.col;
    _board[move.row][move.col] = move.beforeValue;
    if (move.beforeNotes.isEmpty) {
      _notes.remove(idx);
    } else {
      _notes[idx] = Set<int>.from(move.beforeNotes);
    }
    setState(() {
      _selectedRow = move.row;
      _selectedCol = move.col;
    });
    await _persistSnapshot();
  }

  Future<void> _toggleMemo() async {
    setState(() {
      _memoMode = !_memoMode;
    });
    await _persistSnapshot();
  }

  Future<void> _togglePause() async {
    setState(() {
      _paused = !_paused;
    });
    await _persistSnapshot();
  }

  Future<void> _useHint() async {
    if (!_hasSelection || _paused) {
      return;
    }
    if (_remainingHints <= 0) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.noFreeHints)));
      return;
    }
    final row = _selectedRow;
    final col = _selectedCol;
    if (!_isEditable(row, col)) {
      return;
    }
    final idx = _selectedIndex();
    final beforeValue = _board[row][col];
    final beforeNotes = Set<int>.from(_notes[idx] ?? <int>{});
    final solved = _solution[row][col];
    _board[row][col] = solved;
    _notes.remove(idx);
    _remainingHints -= 1;
    _hintsUsed += 1;

    _undoStack.add(
      MoveAction(
        row: row,
        col: col,
        beforeValue: beforeValue,
        afterValue: solved,
        beforeNotes: beforeNotes,
        afterNotes: <int>{},
      ),
    );

    setState(() {});
    await _persistSnapshot();
    await _checkSolved();
  }

  bool _isConflict(int row, int col) {
    final value = _board[row][col];
    if (value == 0) {
      return false;
    }
    for (int c = 0; c < 9; c++) {
      if (c != col && _board[row][c] == value) {
        return true;
      }
    }
    for (int r = 0; r < 9; r++) {
      if (r != row && _board[r][col] == value) {
        return true;
      }
    }
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && _board[r][c] == value) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _checkSolved() async {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (_board[row][col] == 0 || _board[row][col] != _solution[row][col]) {
          return;
        }
      }
    }

    _timer?.cancel();
    await widget.onGameCleared(_difficulty, _elapsedSeconds);
    if (!mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.congratulations),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${l10n.difficulty}: ${_difficulty.label(l10n)}'),
              Text('${l10n.timeSpent}: ${_formatDuration(_elapsedSeconds)}'),
              Text('${l10n.hintsUsed}: $_hintsUsed'),
              const SizedBox(height: 12),
              const Text('Interstitial ad placement point (placeholder).'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.home),
            ),
          ],
        );
      },
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedValue = _hasSelection
        ? _board[_selectedRow][_selectedCol]
        : 0;
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          widget.onExitWithoutClear();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${l10n.time} ${_formatDuration(_elapsedSeconds)}  •  ${_difficulty.label(l10n)}',
          ),
          actions: [
            IconButton(
              onPressed: _togglePause,
              icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      itemCount: 81,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 9,
                          ),
                      itemBuilder: (context, index) {
                        final row = index ~/ 9;
                        final col = index % 9;
                        final isSelected =
                            row == _selectedRow && col == _selectedCol;
                        final value = _board[row][col];
                        final idx = row * 9 + col;
                        final notes = _notes[idx] ?? <int>{};
                        final sameNumber =
                            widget.settings.sameNumberHighlight &&
                            selectedValue != 0 &&
                            value == selectedValue;
                        final conflict =
                            widget.settings.errorHighlight &&
                            _isConflict(row, col);

                        Color background = Theme.of(
                          context,
                        ).colorScheme.surface;
                        if (_givens[row][col]) {
                          background = Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest;
                        }
                        if (sameNumber) {
                          background = Colors.yellow.shade100;
                        }
                        if (isSelected) {
                          background = Colors.lightBlue.shade100;
                        }
                        if (conflict) {
                          background = Colors.red.shade100;
                        }

                        return GestureDetector(
                          onTap: () => _tapCell(row, col),
                          child: Container(
                            decoration: BoxDecoration(
                              color: background,
                              border: Border(
                                left: BorderSide(width: col % 3 == 0 ? 2 : 0.5),
                                top: BorderSide(width: row % 3 == 0 ? 2 : 0.5),
                                right: BorderSide(width: col == 8 ? 2 : 0.5),
                                bottom: BorderSide(width: row == 8 ? 2 : 0.5),
                              ),
                            ),
                            child: Center(
                              child: value != 0
                                  ? Text(
                                      '$value',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: _givens[row][col]
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: conflict
                                            ? Colors.red.shade900
                                            : null,
                                      ),
                                    )
                                  : Text(
                                      _notesToText(notes),
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.75),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List<Widget>.generate(
                    9,
                    (i) => SizedBox(
                      width: 58,
                      height: 48,
                      child: FilledButton(
                        onPressed: () => _inputDigit(i + 1),
                        child: Text('${i + 1}'),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilterChip(
                      label: Text(l10n.memo),
                      selected: _memoMode,
                      onSelected: (_) => _toggleMemo(),
                    ),
                    FilledButton.tonal(
                      onPressed: _undo,
                      child: Text(l10n.undo),
                    ),
                    FilledButton.tonal(
                      onPressed: _erase,
                      child: Text(l10n.erase),
                    ),
                    FilledButton.tonal(
                      onPressed: _useHint,
                      child: Text(l10n.hintCount(_remainingHints)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              AdPlaceholder(label: l10n.bannerAd),
            ],
          ),
        ),
      ),
    );
  }
}

class AdPlaceholder extends StatelessWidget {
  const AdPlaceholder({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: Center(
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
      ),
    );
  }
}

class SudokuGenerator {
  static final Random _rng = Random();

  static GeneratedPuzzle generate(Difficulty difficulty) {
    final solved = _generateSolvedBoard();
    final puzzle = deepCopyIntGrid(solved);
    final targetBlanks =
        difficulty.minBlanks +
        _rng.nextInt(difficulty.maxBlanks - difficulty.minBlanks + 1);
    final cells = List<int>.generate(81, (i) => i)..shuffle(_rng);
    int removed = 0;

    for (final idx in cells) {
      if (removed >= targetBlanks) {
        break;
      }
      final row = idx ~/ 9;
      final col = idx % 9;
      final backup = puzzle[row][col];
      puzzle[row][col] = 0;
      final copy = deepCopyIntGrid(puzzle);
      final solutionCount = _countSolutions(copy, limit: 2);
      if (solutionCount != 1) {
        puzzle[row][col] = backup;
      } else {
        removed += 1;
      }
    }

    final givens = List<List<bool>>.generate(
      9,
      (r) => List<bool>.generate(9, (c) => puzzle[r][c] != 0),
    );
    return GeneratedPuzzle(puzzle: puzzle, solution: solved, givens: givens);
  }

  static List<List<int>> _generateSolvedBoard() {
    final board = List<List<int>>.generate(9, (_) => List<int>.filled(9, 0));
    _fillBoard(board);
    return board;
  }

  static bool _fillBoard(List<List<int>> board) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] != 0) {
          continue;
        }
        final numbers = List<int>.generate(9, (i) => i + 1)..shuffle(_rng);
        for (final n in numbers) {
          if (_isValid(board, row, col, n)) {
            board[row][col] = n;
            if (_fillBoard(board)) {
              return true;
            }
            board[row][col] = 0;
          }
        }
        return false;
      }
    }
    return true;
  }

  static int _countSolutions(List<List<int>> board, {required int limit}) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] != 0) {
          continue;
        }
        int count = 0;
        for (int n = 1; n <= 9; n++) {
          if (_isValid(board, row, col, n)) {
            board[row][col] = n;
            count += _countSolutions(board, limit: limit);
            if (count >= limit) {
              board[row][col] = 0;
              return count;
            }
            board[row][col] = 0;
          }
        }
        return count;
      }
    }
    return 1;
  }

  static bool _isValid(List<List<int>> board, int row, int col, int value) {
    for (int i = 0; i < 9; i++) {
      if (board[row][i] == value || board[i][col] == value) {
        return false;
      }
    }
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if (board[r][c] == value) {
          return false;
        }
      }
    }
    return true;
  }
}

List<List<int>> _intGridFromDynamic(dynamic value) {
  return (value as List)
      .map(
        (row) =>
            (row as List).map((cell) => cell as int).toList(growable: false),
      )
      .toList(growable: false);
}

List<List<bool>> _boolGridFromDynamic(dynamic value) {
  return (value as List)
      .map(
        (row) =>
            (row as List).map((cell) => cell as bool).toList(growable: false),
      )
      .toList(growable: false);
}

List<List<int>> deepCopyIntGrid(List<List<int>> source) {
  return source.map((row) => List<int>.from(row)).toList(growable: false);
}

List<List<bool>> deepCopyBoolGrid(List<List<bool>> source) {
  return source.map((row) => List<bool>.from(row)).toList(growable: false);
}

String _formatDuration(int totalSeconds) {
  if (totalSeconds < 0) {
    return '--:--';
  }
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

String _notesToText(Set<int> notes) {
  if (notes.isEmpty) {
    return '';
  }
  final sorted = notes.toList()..sort();
  return sorted.join(' ');
}
