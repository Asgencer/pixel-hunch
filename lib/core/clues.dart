import 'picture.dart';

/// The run lengths of filled cells in a line, for example
/// `##..###.#` gives `[2, 3, 1]`. An empty line gives `[]`.
List<int> lineClue(List<bool> line) {
  final clue = <int>[];
  var run = 0;
  for (final filled in line) {
    if (filled) {
      run++;
    } else if (run > 0) {
      clue.add(run);
      run = 0;
    }
  }
  if (run > 0) clue.add(run);
  return clue;
}

/// The numbers shown beside each row and above each column.
class Clues {
  const Clues({required this.rows, required this.columns});

  factory Clues.of(Picture picture) {
    return Clues(
      rows: [
        for (var r = 0; r < picture.height; r++) lineClue(picture.row(r)),
      ],
      columns: [
        for (var c = 0; c < picture.width; c++) lineClue(picture.column(c)),
      ],
    );
  }

  final List<List<int>> rows;
  final List<List<int>> columns;

  int get height => rows.length;
  int get width => columns.length;
}
