/// A small pixel picture hidden behind a puzzle.
///
/// Pictures are stored as rows of text: `#` is a filled cell and `.` is an
/// empty one. Every row must have the same length.
class Picture {
  Picture({
    required this.id,
    required List<String> answers,
    required List<String> rows,
  })  : answers = List.unmodifiable(answers),
        cells = _parse(rows) {
    if (answers.isEmpty) {
      throw FormatException('Picture "$id" needs at least one answer.');
    }
  }

  factory Picture.fromJson(Map<String, dynamic> json) {
    return Picture(
      id: json['id'] as String,
      answers: List<String>.from(json['answers'] as List),
      rows: List<String>.from(json['rows'] as List),
    );
  }

  /// Stable identifier, for example `light-bulb`.
  final String id;

  /// Guesses that count as correct. The first one is shown to the player.
  final List<String> answers;

  /// `cells[row][column]` is true when the cell is filled.
  final List<List<bool>> cells;

  int get height => cells.length;
  int get width => cells.first.length;

  /// The answer shown on the result screen.
  String get displayName => answers.first;

  bool isFilled(int row, int column) => cells[row][column];

  List<bool> row(int index) => cells[index];

  List<bool> column(int index) => [for (final row in cells) row[index]];

  /// Number of filled cells in the whole picture.
  int get filledCount {
    var count = 0;
    for (final row in cells) {
      for (final cell in row) {
        if (cell) count++;
      }
    }
    return count;
  }

  static List<List<bool>> _parse(List<String> rows) {
    if (rows.isEmpty) {
      throw const FormatException('A picture needs at least one row.');
    }
    final width = rows.first.length;
    if (width == 0) {
      throw const FormatException('A picture needs at least one column.');
    }
    final parsed = <List<bool>>[];
    for (final row in rows) {
      if (row.length != width) {
        throw FormatException('Every row must have $width cells: "$row".');
      }
      final cells = <bool>[];
      for (var i = 0; i < row.length; i++) {
        final char = row[i];
        if (char == '#') {
          cells.add(true);
        } else if (char == '.') {
          cells.add(false);
        } else {
          throw FormatException('Unknown cell "$char" in row "$row".');
        }
      }
      parsed.add(List.unmodifiable(cells));
    }
    return List.unmodifiable(parsed);
  }
}
