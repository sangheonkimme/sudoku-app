import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/main.dart';
import 'package:app/l10n/app_localizations.dart';

Widget _wrapWithLocalizations(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('ko'), Locale('ja')],
    home: child,
  );
}

void main() {
  testWidgets('Home menu renders expected actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithLocalizations(
        const HomeScreen(
          hasContinue: false,
          onNewGame: _noop,
          onContinue: null,
          onRecords: _noop,
          onSettings: _noop,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Check for localized strings (English)
    expect(find.text('SUDOKU'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Records'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('New Game navigates to difficulty screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = AppStorage();
    await storage.init();

    await tester.pumpWidget(SudokuApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Game'));
    await tester.pumpAndSettle();

    expect(find.text('Select Difficulty'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
  });
}

Future<void> _noop() async {}
