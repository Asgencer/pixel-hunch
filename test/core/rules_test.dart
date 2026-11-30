import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/core/daily.dart';
import 'package:pixel_hunch/core/scoring.dart';
import 'package:pixel_hunch/core/share.dart';

void main() {
  group('Scoring', () {
    test('revealed percent is rounded and bounded', () {
      expect(Scoring.revealedPercent(found: 1, total: 3), 33);
      expect(Scoring.revealedPercent(found: 3, total: 3), 100);
      expect(Scoring.revealedPercent(found: 0, total: 0), 100);
    });

    test('earlier guesses earn more points', () {
      final earlyGuess = Scoring.points(
          revealedPercent: 20, wrongGuesses: 0, mistakes: 0);
      final lateGuess = Scoring.points(
          revealedPercent: 80, wrongGuesses: 0, mistakes: 0);
      expect(earlyGuess, 80);
      expect(lateGuess, 20);
    });

    test('wrong guesses and mistakes cost points', () {
      expect(
          Scoring.points(revealedPercent: 20, wrongGuesses: 1, mistakes: 3),
          64);
    });

    test('a correct guess is always worth at least one point', () {
      expect(
          Scoring.points(revealedPercent: 100, wrongGuesses: 2, mistakes: 9),
          1);
    });
  });

  group('daily puzzle number', () {
    test('launch day is puzzle #1', () {
      expect(puzzleNumberFor(DateTime(2026, 12, 1, 0, 5)), 1);
      expect(puzzleNumberFor(DateTime(2026, 12, 1, 23, 59)), 1);
    });

    test('counts calendar days, not 24-hour periods', () {
      expect(puzzleNumberFor(DateTime(2026, 12, 2)), 2);
      expect(puzzleNumberFor(DateTime(2027, 3, 29)), 119);
      expect(puzzleNumberFor(DateTime(2027, 12, 1)), 366);
    });

    test('dates before launch show puzzle #1', () {
      expect(puzzleNumberFor(DateTime(2026, 11, 20)), 1);
    });

    test('pictures repeat when the list runs out', () {
      const pictures = ['a', 'b', 'c'];
      expect(pictureForNumber(1, pictures), 'a');
      expect(pictureForNumber(3, pictures), 'c');
      expect(pictureForNumber(4, pictures), 'a');
    });
  });

  group('share text', () {
    test('shows the guess without spoiling the picture', () {
      final text = dailyShareText(
        puzzleNumber: 12,
        won: true,
        revealedPercent: 34,
        wrongGuesses: 1,
        points: 54,
      );
      expect(
        text,
        'Pixel Hunch #12\n'
        '🎯 Guessed at 34% · 54 pts\n'
        '🟨🟨🟨⬜⬜⬜⬜⬜⬜⬜\n'
        '❌✅',
      );
    });

    test('a lost puzzle has no tick', () {
      final text = dailyShareText(
        puzzleNumber: 3,
        won: false,
        revealedPercent: 100,
        wrongGuesses: 3,
      );
      expect(text.split('\n').last, '❌❌❌');
      expect(text, contains('Not guessed'));
    });
  });
}
