import 'clues.dart';
import 'guess.dart';
import 'picture.dart';
import 'scoring.dart';

/// What the player sees in a cell.
enum Mark { blank, filled, crossed }

/// How a guess turned out.
enum GuessResult { correct, wrong, gameOver, notAllowed }

/// One play-through of one picture.
///
/// Painting is checked straight away: painting a cell that should stay empty
/// counts as a mistake and the cell is crossed out for you. That keeps the
/// "revealed" percentage honest, so an early guess really is early.
class PuzzleSession {
  PuzzleSession(this.picture)
      : clues = Clues.of(picture),
        _marks = List.generate(
          picture.height,
          (_) => List.filled(picture.width, Mark.blank),
        ),
        _totalFilled = picture.filledCount;

  final Picture picture;
  final Clues clues;
  final List<List<Mark>> _marks;
  final int _totalFilled;

  int _found = 0;
  int _mistakes = 0;
  int _wrongGuesses = 0;
  bool _guessed = false;
  int? _points;

  Mark markAt(int row, int column) => _marks[row][column];

  int get mistakes => _mistakes;
  int get wrongGuesses => _wrongGuesses;
  int get guessesLeft => Scoring.maxGuesses - _wrongGuesses;

  /// Percentage of the picture uncovered so far.
  int get revealedPercent =>
      Scoring.revealedPercent(found: _found, total: _totalFilled);

  /// True once every filled cell has been painted.
  bool get isComplete => _found == _totalFilled;

  bool get isWon => _guessed;
  bool get isLost => _wrongGuesses >= Scoring.maxGuesses;
  bool get isOver => isWon || isLost;

  /// Points earned, or null until the picture is guessed.
  int? get points => _points;

  /// True when every picture cell in [row] has been painted, so its clue
  /// can be dimmed.
  bool rowDone(int row) {
    for (var c = 0; c < picture.width; c++) {
      if (picture.isFilled(row, c) && _marks[row][c] != Mark.filled) {
        return false;
      }
    }
    return true;
  }

  /// Same as [rowDone], for a column.
  bool columnDone(int column) {
    for (var r = 0; r < picture.height; r++) {
      if (picture.isFilled(r, column) && _marks[r][column] != Mark.filled) {
        return false;
      }
    }
    return true;
  }

  /// Paints a cell. Returns true when the paint was correct.
  bool paint(int row, int column) {
    if (isOver || _marks[row][column] != Mark.blank) return false;
    if (picture.isFilled(row, column)) {
      _marks[row][column] = Mark.filled;
      _found++;
      return true;
    }
    _marks[row][column] = Mark.crossed;
    _mistakes++;
    return false;
  }

  /// Crosses a cell out as "surely empty". Crossing a cell that belongs to
  /// the picture is a mistake and paints it instead.
  bool cross(int row, int column) {
    if (isOver || _marks[row][column] != Mark.blank) return false;
    if (!picture.isFilled(row, column)) {
      _marks[row][column] = Mark.crossed;
      return true;
    }
    _marks[row][column] = Mark.filled;
    _found++;
    _mistakes++;
    return false;
  }

  /// Checks a guess and updates the score.
  GuessResult guess(String text) {
    if (isOver) return GuessResult.notAllowed;
    if (normalizeGuess(text).isEmpty) return GuessResult.notAllowed;
    if (isCorrectGuess(text, picture.answers)) {
      _guessed = true;
      _points = Scoring.points(
        revealedPercent: revealedPercent,
        wrongGuesses: _wrongGuesses,
        mistakes: _mistakes,
      );
      return GuessResult.correct;
    }
    _wrongGuesses++;
    return isLost ? GuessResult.gameOver : GuessResult.wrong;
  }
}
