import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/core/clues.dart';
import 'package:pixel_hunch/core/line_solver.dart';
import 'package:pixel_hunch/core/picture.dart';

const u = Cell.unknown;
const f = Cell.filled;
const e = Cell.empty;

void main() {
  group('lineClue', () {
    test('counts runs of filled cells', () {
      expect(lineClue([true, true, false, true, true, true, false, true]),
          [2, 3, 1]);
    });

    test('an empty line has no clue', () {
      expect(lineClue([false, false, false]), isEmpty);
    });
  });

  group('solveLine', () {
    test('a block longer than half the line fixes its middle', () {
      // 4 in a line of 5: cells 1-3 are filled whatever the placement.
      expect(solveLine([4], [u, u, u, u, u]), [u, f, f, f, u]);
    });

    test('a full clue fills the whole line', () {
      expect(solveLine([2, 2], [u, u, u, u, u]), [f, f, e, f, f]);
    });

    test('an empty clue empties the line', () {
      expect(solveLine([], [u, u, u]), [e, e, e]);
    });

    test('known cells push blocks into place', () {
      // A filled cell at the edge anchors the block of 2.
      expect(solveLine([2], [f, u, u, u]), [f, f, e, e]);
    });

    test('returns null when the clue cannot fit', () {
      expect(solveLine([3], [u, e, u, u]), isNull);
      expect(solveLine([1], [f, u, f]), isNull);
    });

    test('never changes cells that are already known', () {
      final line = [e, u, f, u, e];
      final solved = solveLine([1], line)!;
      expect(solved, [e, e, f, e, e]);
    });
  });

  group('solveByLines', () {
    Picture picture(List<String> rows) =>
        Picture(id: 'test', answers: const ['test'], rows: rows);

    test('solves a picture with a unique solution', () {
      final heart = picture([
        '.#.#.',
        '#####',
        '#####',
        '.###.',
        '..#..',
      ]);
      final result = solveByLines(Clues.of(heart));
      expect(result.isSolved, isTrue);
      for (var r = 0; r < heart.height; r++) {
        for (var c = 0; c < heart.width; c++) {
          expect(result.grid[r][c], heart.isFilled(r, c) ? f : e);
        }
      }
    });

    test('gets stuck on a picture with two solutions', () {
      // A diagonal pair has the same clues as the opposite diagonal.
      final ambiguous = picture(['#.', '.#']);
      final result = solveByLines(Clues.of(ambiguous));
      expect(result.isSolved, isFalse);
      expect(result.unknownCount, 4);
    });
  });
}
