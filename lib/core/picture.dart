/// A small pixel picture hidden behind a puzzle.
///
/// Pictures are stored as rows of text. `.` is an empty cell; any other
/// character is a filled cell whose colour comes from the picture's palette,
/// for example `{"r": "#E53935"}` makes every `r` red. A plain `#` is a
/// filled cell in the default dark colour, so simple pictures need no palette.
class Picture {
  factory Picture({
    required String id,
    required List<String> answers,
    required List<String> rows,
    Map<String, int> palette = const {},
  }) {
    return Picture._(id, answers, _parse(rows, palette));
  }

  Picture._(this.id, List<String> answers, this.colors)
      : answers = List.unmodifiable(answers),
        cells = List.unmodifiable([
          for (final row in colors)
            List<bool>.unmodifiable([for (final color in row) color != null]),
        ]) {
    if (answers.isEmpty) {
      throw FormatException('Picture "$id" needs at least one answer.');
    }
  }

  factory Picture.fromJson(Map<String, dynamic> json) {
    final palette = <String, int>{};
    final rawPalette = json['palette'] as Map<String, dynamic>? ?? const {};
    rawPalette.forEach((key, value) {
      palette[key] = parseHexColor(value as String);
    });
    return Picture(
      id: json['id'] as String,
      answers: List<String>.from(json['answers'] as List),
      rows: List<String>.from(json['rows'] as List),
      palette: palette,
    );
  }

  /// Colour of a filled cell written as `#`.
  static const int defaultColor = 0xFF37474F;

  /// Stable identifier, for example `light-bulb`.
  final String id;

  /// Guesses that count as correct. The first one is shown to the player.
  final List<String> answers;

  /// `colors[row][column]` is the cell's colour as 0xAARRGGBB, or null when
  /// the cell is empty.
  final List<List<int?>> colors;

  /// `cells[row][column]` is true when the cell is filled.
  final List<List<bool>> cells;

  int get height => cells.length;
  int get width => cells.first.length;

  /// The answer shown on the result screen.
  String get displayName => answers.first;

  bool isFilled(int row, int column) => cells[row][column];

  /// The colour of a filled cell, or null for an empty one.
  int? colorAt(int row, int column) => colors[row][column];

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

  static List<List<int?>> _parse(List<String> rows, Map<String, int> palette) {
    if (rows.isEmpty) {
      throw const FormatException('A picture needs at least one row.');
    }
    final width = rows.first.length;
    if (width == 0) {
      throw const FormatException('A picture needs at least one column.');
    }
    final parsed = <List<int?>>[];
    for (final row in rows) {
      if (row.length != width) {
        throw FormatException('Every row must have $width cells: "$row".');
      }
      final colors = <int?>[];
      for (var i = 0; i < row.length; i++) {
        final char = row[i];
        if (char == '.') {
          colors.add(null);
        } else if (char == '#') {
          colors.add(defaultColor);
        } else {
          final color = palette[char];
          if (color == null) {
            throw FormatException('"$char" in row "$row" has no colour.');
          }
          colors.add(color);
        }
      }
      parsed.add(List.unmodifiable(colors));
    }
    return List.unmodifiable(parsed);
  }
}

/// Reads `#RRGGBB` into an opaque 0xFFRRGGBB colour value.
int parseHexColor(String text) {
  final match = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(text);
  if (match == null) {
    throw FormatException('Colours are written as #RRGGBB, not "$text".');
  }
  return 0xFF000000 | int.parse(match.group(1)!, radix: 16);
}
