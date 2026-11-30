import 'clues.dart';

/// What the solver knows about a cell.
enum Cell { unknown, filled, empty }

/// Deduces every cell of [line] that is forced by [clue].
///
/// It looks at all the ways the blocks of the clue can be placed without
/// contradicting the cells already known. A cell that is filled in every
/// placement becomes [Cell.filled]; a cell that is empty in every placement
/// becomes [Cell.empty]. Returns `null` when no placement fits at all.
///
/// `fits(i, j)` answers "can blocks j.. still be placed in cells i..?" and is
/// memoised, so a line of length n with k blocks costs about O(n² · k).
List<Cell>? solveLine(List<int> clue, List<Cell> line) {
  final n = line.length;
  final k = clue.length;
  final memo = List.generate(n + 1, (_) => List<bool?>.filled(k + 1, null));

  bool noEmptyBetween(int from, int to) {
    for (var t = from; t < to; t++) {
      if (line[t] == Cell.empty) return false;
    }
    return true;
  }

  bool fits(int i, int j) {
    final cached = memo[i][j];
    if (cached != null) return cached;
    var result = false;
    if (j == k) {
      // No blocks left: every remaining cell must be allowed to be empty.
      result = true;
      for (var t = i; t < n; t++) {
        if (line[t] == Cell.filled) {
          result = false;
          break;
        }
      }
    } else if (i < n) {
      // Option 1: leave cell i empty and place the blocks later.
      if (line[i] != Cell.filled && fits(i + 1, j)) {
        result = true;
      } else {
        // Option 2: block j starts at cell i.
        final end = i + clue[j];
        if (end <= n && noEmptyBetween(i, end)) {
          if (end == n) {
            result = fits(n, j + 1);
          } else if (line[end] != Cell.filled) {
            result = fits(end + 1, j + 1);
          }
        }
      }
    }
    memo[i][j] = result;
    return result;
  }

  if (!fits(0, 0)) return null;

  // Walk every placement that fits and note which values each cell can take.
  final canFill = List<bool>.filled(n, false);
  final canEmpty = List<bool>.filled(n, false);
  final visited = <int>{};
  final pending = <(int, int)>[(0, 0)];
  while (pending.isNotEmpty) {
    final (i, j) = pending.removeLast();
    if (!visited.add(i * (k + 1) + j)) continue;
    if (j == k) {
      for (var t = i; t < n; t++) {
        canEmpty[t] = true;
      }
      continue;
    }
    if (i >= n) continue;
    if (line[i] != Cell.filled && fits(i + 1, j)) {
      canEmpty[i] = true;
      pending.add((i + 1, j));
    }
    final end = i + clue[j];
    if (end <= n && noEmptyBetween(i, end)) {
      if (end == n) {
        if (fits(n, j + 1)) {
          for (var t = i; t < n; t++) {
            canFill[t] = true;
          }
          pending.add((n, j + 1));
        }
      } else if (line[end] != Cell.filled && fits(end + 1, j + 1)) {
        for (var t = i; t < end; t++) {
          canFill[t] = true;
        }
        canEmpty[end] = true;
        pending.add((end + 1, j + 1));
      }
    }
  }

  return [
    for (var t = 0; t < n; t++)
      if (line[t] != Cell.unknown)
        line[t]
      else if (canFill[t] && !canEmpty[t])
        Cell.filled
      else if (canEmpty[t] && !canFill[t])
        Cell.empty
      else
        Cell.unknown,
  ];
}

/// The outcome of solving a whole puzzle with [solveByLines].
class SolveResult {
  const SolveResult(this.grid, {this.contradiction = false});

  final List<List<Cell>> grid;

  /// True when some row or column could not be satisfied at all.
  final bool contradiction;

  int get unknownCount {
    var count = 0;
    for (final row in grid) {
      for (final cell in row) {
        if (cell == Cell.unknown) count++;
      }
    }
    return count;
  }

  /// True when line-by-line logic alone fixed every cell, which also proves
  /// that the puzzle has exactly one solution.
  bool get isSolved => !contradiction && unknownCount == 0;
}

/// Solves a puzzle the way a person does: one row or column at a time,
/// repeating until nothing changes. No guessing and no backtracking, so a
/// picture that passes here can be solved by logic alone.
SolveResult solveByLines(Clues clues) {
  final height = clues.height;
  final width = clues.width;
  final grid = List.generate(height, (_) => List.filled(width, Cell.unknown));
  var changed = true;
  while (changed) {
    changed = false;
    for (var r = 0; r < height; r++) {
      final next = solveLine(clues.rows[r], grid[r]);
      if (next == null) return SolveResult(grid, contradiction: true);
      for (var c = 0; c < width; c++) {
        if (next[c] != grid[r][c]) {
          grid[r][c] = next[c];
          changed = true;
        }
      }
    }
    for (var c = 0; c < width; c++) {
      final column = [for (var r = 0; r < height; r++) grid[r][c]];
      final next = solveLine(clues.columns[c], column);
      if (next == null) return SolveResult(grid, contradiction: true);
      for (var r = 0; r < height; r++) {
        if (next[r] != grid[r][c]) {
          grid[r][c] = next[r];
          changed = true;
        }
      }
    }
  }
  return SolveResult(grid);
}
