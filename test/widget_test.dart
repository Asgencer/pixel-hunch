import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads the real puzzle file from disk, so the test needs no asset loading.
Future<String> _readDailyPuzzles() async =>
    File('assets/puzzles/daily.json').readAsStringSync();

Future<void> _startApp(WidgetTester tester, DateTime day) async {
  // A phone-sized screen, so the whole puzzle fits without scrolling.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PixelHunchApp(today: day, loadPuzzleFile: _readDailyPuzzles),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    // Skip the first-visit rules dialog.
    SharedPreferences.setMockInitialValues({'seen-how-to-play': true});
  });

  testWidgets("shows today's puzzle number and the guess box", (tester) async {
    await _startApp(tester, DateTime(2026, 12, 1));
    expect(find.text('Pixel Hunch #1'), findsOneWidget);
    expect(find.text('Revealed 0%'), findsOneWidget);
    expect(find.text('Guess'), findsOneWidget);
  });

  testWidgets('a correct first guess scores 100 and locks the day',
      (tester) async {
    // Puzzle #1 is the heart.
    await _startApp(tester, DateTime(2026, 12, 1));
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'heart');
    await tester.ensureVisible(find.text('Guess'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guess'));
    await tester.pumpAndSettle();

    expect(find.text('You got it!'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text('🎯 100 points'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
