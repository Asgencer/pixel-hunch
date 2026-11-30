import 'dart:math';

import 'picture.dart';
import 'puzzle_session.dart';

/// A timed arcade run: pictures come one after another, points add up, and
/// the run ends when the clock runs out or three pictures are missed.
class ArcadeRun {
  ArcadeRun(List<Picture> pool, {int? seed})
      : assert(pool.isNotEmpty, 'The arcade needs pictures.'),
        _order = List.of(pool)..shuffle(Random(seed)) {
    _session = PuzzleSession(_order.first);
  }

  static const Duration timeLimit = Duration(minutes: 3);
  static const int lives = 3;

  final List<Picture> _order;
  late PuzzleSession _session;
  int _index = 0;
  int _score = 0;
  int _solved = 0;
  int _missed = 0;
  bool _timeUp = false;

  PuzzleSession get session => _session;
  int get score => _score;
  int get solved => _solved;
  int get livesLeft => lives - _missed;
  bool get isOver => _timeUp || _missed >= lives;

  /// Call when the clock reaches zero.
  void timeUp() => _timeUp = true;

  /// Passes a guess to the current picture and moves on when it is decided.
  GuessResult guess(String text) {
    if (isOver) return GuessResult.notAllowed;
    final result = _session.guess(text);
    switch (result) {
      case GuessResult.correct:
        _score += _session.points ?? 0;
        _solved++;
        _next();
      case GuessResult.gameOver:
        _missed++;
        if (!isOver) _next();
      case GuessResult.wrong:
      case GuessResult.notAllowed:
        break;
    }
    return result;
  }

  /// Gives up on the current picture; it counts as a miss.
  void skip() {
    if (isOver) return;
    _missed++;
    if (!isOver) _next();
  }

  void _next() {
    _index++;
    if (_index == _order.length) {
      _index = 0;
      _order.shuffle();
    }
    _session = PuzzleSession(_order[_index]);
  }
}
