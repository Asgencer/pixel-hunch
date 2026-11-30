import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Waits for the puzzle file to load (real asynchronous work in tests).
Future<void> _startApp(WidgetTester tester, DateTime day) async {
  await tester.pumpWidget(PixelHunchApp(today: day));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    // Skip the first-visit rules dialog.
    SharedPreferences.setMockInitialValues({'seen-how-to-play': true});
  });

  testWidgets('shows today\'s puzzle number and the guess box', (tester) async {
    await _startApp(tester, DateTime(2026, 12, 1));
    expect(find.text('Pixel Hunch #1'), findsOneWidget);
    expect(find.text('Guess'), findsOneWidget);
    expect(find.text('Revealed 0%'), findsOneWidget);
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
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(find.text('You got it!'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text('🎯 100 points'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
