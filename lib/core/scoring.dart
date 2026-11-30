/// Rules for turning a solved puzzle into points.
///
/// You start with 100 points. Every percent of the picture you uncover before
/// guessing costs a point, every wrong guess costs ten and every wrongly
/// painted cell costs two. A correct guess is always worth at least one point.
abstract final class Scoring {
  static const int maxPoints = 100;
  static const int wrongGuessPenalty = 10;
  static const int mistakePenalty = 2;
  static const int maxGuesses = 3;

  /// Share of the picture's filled cells the player has uncovered, 0–100.
  static int revealedPercent({required int found, required int total}) {
    if (total <= 0) return 100;
    return _between((found * 100 / total).round(), 0, 100);
  }

  /// Points for a correct guess.
  static int points({
    required int revealedPercent,
    required int wrongGuesses,
    required int mistakes,
  }) {
    final raw = maxPoints -
        revealedPercent -
        wrongGuesses * wrongGuessPenalty -
        mistakes * mistakePenalty;
    return _between(raw, 1, maxPoints);
  }

  static int _between(int value, int low, int high) {
    if (value < low) return low;
    if (value > high) return high;
    return value;
  }
}
