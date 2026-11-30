import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/core/arcade.dart';
import 'package:pixel_hunch/core/picture.dart';
import 'package:pixel_hunch/core/puzzle_session.dart';

Picture _picture(String id, List<String> rows) =>
    Picture(id: id, answers: [id], rows: rows);

void main() {
  // Four filled cells: each correct paint uncovers 25%.
  final plus = _picture('plus', ['.#.', '###', '...']);

  group('PuzzleSession', () {
    test('painting a picture cell uncovers it', () {
      final session = PuzzleSession(plus);
      expect(session.paint(0, 1), isTrue);
      expect(session.markAt(0, 1), Mark.filled);
      expect(session.revealedPercent, 25);
      expect(session.mistakes, 0);
    });

    test('painting an empty cell is a mistake and crosses it out', () {
      final session = PuzzleSession(plus);
      expect(session.paint(0, 0), isFalse);
      expect(session.markAt(0, 0), Mark.crossed);
      expect(session.mistakes, 1);
      expect(session.revealedPercent, 0);
    });

    test('crossing a picture cell is a mistake and paints it', () {
      final session = PuzzleSession(plus);
      expect(session.cross(1, 1), isFalse);
      expect(session.markAt(1, 1), Mark.filled);
      expect(session.mistakes, 1);
      expect(session.revealedPercent, 25);
    });

    test('a marked cell cannot be marked again', () {
      final session = PuzzleSession(plus);
      session.paint(1, 0);
      expect(session.paint(1, 0), isFalse);
      expect(session.cross(1, 0), isFalse);
      expect(session.revealedPercent, 25);
    });

    test('an early correct guess scores high', () {
      final session = PuzzleSession(plus)..paint(1, 1);
      expect(session.guess('Plus'), GuessResult.correct);
      expect(session.isWon, isTrue);
      expect(session.points, 75);
    });

    test('three wrong guesses end the puzzle', () {
      final session = PuzzleSession(plus);
      expect(session.guess('cross'), GuessResult.wrong);
      expect(session.guess('star'), GuessResult.wrong);
      expect(session.guessesLeft, 1);
      expect(session.guess('sword'), GuessResult.gameOver);
      expect(session.isLost, isTrue);
      expect(session.guess('plus'), GuessResult.notAllowed);
      expect(session.points, isNull);
    });

    test('a row or column is done once all its picture cells are painted', () {
      final session = PuzzleSession(plus);
      expect(session.rowDone(2), isTrue, reason: 'row 2 has no picture cells');
      expect(session.rowDone(0), isFalse);
      session.paint(0, 1);
      expect(session.rowDone(0), isTrue);
      expect(session.columnDone(1), isFalse);
      session.paint(1, 1);
      expect(session.columnDone(1), isTrue);
    });

    test('blank guesses are ignored', () {
      final session = PuzzleSession(plus);
      expect(session.guess('  '), GuessResult.notAllowed);
      expect(session.wrongGuesses, 0);
    });
  });

  group('ArcadeRun', () {
    final pool = [
      _picture('dot', ['#.', '..']),
      _picture('bar', ['##', '..']),
    ];

    test('a correct guess adds points and moves to the next picture', () {
      final run = ArcadeRun(pool, seed: 1);
      final first = run.session.picture.id;
      expect(run.guess(first), GuessResult.correct);
      expect(run.score, 100);
      expect(run.solved, 1);
      expect(run.session.picture.id, isNot(first));
    });

    test('missing three pictures ends the run', () {
      final run = ArcadeRun(pool, seed: 1);
      run.skip();
      run.skip();
      expect(run.livesLeft, 1);
      expect(run.isOver, isFalse);
      run.skip();
      expect(run.isOver, isTrue);
      expect(run.guess('dot'), GuessResult.notAllowed);
    });

    test('the run ends when time is up', () {
      final run = ArcadeRun(pool, seed: 1)..timeUp();
      expect(run.isOver, isTrue);
    });
  });
}
