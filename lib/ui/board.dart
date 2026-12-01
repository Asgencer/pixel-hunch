import 'dart:math';

import 'package:flutter/material.dart';

import '../core/picture.dart';
import '../core/puzzle_session.dart';

/// The puzzle grid with its clues: column clues on top, row clues on the
/// left. It sizes itself to the available width.
class Board extends StatelessWidget {
  const Board({
    super.key,
    required this.session,
    this.onTapCell,
    this.onLongPressCell,
    this.showSolution = false,
  });

  final PuzzleSession session;

  /// Called when a cell is tapped. Null makes the board read-only.
  final void Function(int row, int column)? onTapCell;

  /// Called on a long press, used as a shortcut for crossing a cell out.
  final void Function(int row, int column)? onLongPressCell;

  /// Draws the whole picture instead of the player's marks.
  final bool showSolution;

  @override
  Widget build(BuildContext context) {
    final picture = session.picture;
    final clues = session.clues;
    final rowClueCount = clues.rows.map((c) => max(c.length, 1)).reduce(max);
    final columnClueCount =
        clues.columns.map((c) => max(c.length, 1)).reduce(max);

    return LayoutBuilder(
      builder: (context, constraints) {
        // A clue number needs a little more than half a cell of room.
        final rowClueCells = rowClueCount * 0.6 + 0.4;
        final cell =
            min(42.0, constraints.maxWidth / (picture.width + rowClueCells));
        final rowClueWidth = cell * rowClueCells;
        final columnClueHeight = cell * (columnClueCount * 0.62 + 0.3);
        final clueStyle = TextStyle(
          fontSize: cell * 0.42,
          fontWeight: FontWeight.w600,
          height: 1.15,
          color: Theme.of(context).colorScheme.onSurface,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Column clues, read from top to bottom.
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(width: rowClueWidth),
                for (var c = 0; c < picture.width; c++)
                  SizedBox(
                    width: cell,
                    height: columnClueHeight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (final n in _orZero(clues.columns[c]))
                          Text('$n', style: _dimIf(clueStyle, _columnDone(c))),
                      ],
                    ),
                  ),
              ],
            ),
            // Each row: its clue, then its cells.
            for (var r = 0; r < picture.height; r++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: rowClueWidth,
                    height: cell,
                    child: Padding(
                      padding: EdgeInsets.only(right: cell * 0.25),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _orZero(clues.rows[r]).join('  '),
                            style: _dimIf(clueStyle, _rowDone(r)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (var c = 0; c < picture.width; c++)
                    _buildCell(context, r, c, cell),
                ],
              ),
          ],
        );
      },
    );
  }

  bool _rowDone(int row) => showSolution || session.rowDone(row);

  bool _columnDone(int column) => showSolution || session.columnDone(column);

  Widget _buildCell(BuildContext context, int row, int column, double size) {
    final scheme = Theme.of(context).colorScheme;
    final picture = session.picture;
    final mark = showSolution
        ? (picture.isFilled(row, column) ? Mark.filled : Mark.blank)
        : session.markAt(row, column);

    // Thicker lines every five cells make counting easier.
    final thin = BorderSide(color: scheme.outlineVariant, width: 0.5);
    final thick = BorderSide(color: scheme.outline, width: 1.5);
    final border = Border(
      left: column % 5 == 0 ? thick : thin,
      top: row % 5 == 0 ? thick : thin,
      right: column == picture.width - 1 ? thick : BorderSide.none,
      bottom: row == picture.height - 1 ? thick : BorderSide.none,
    );

    final tap = onTapCell;
    final longPress = onLongPressCell;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: tap == null ? null : () => tap(row, column),
      onLongPress: longPress == null ? null : () => longPress(row, column),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          // A correctly painted cell shows the picture's own colour, which
          // makes the picture much easier to recognise early.
          color: mark == Mark.filled
              ? Color(picture.colorAt(row, column) ?? Picture.defaultColor)
              : scheme.surface,
          border: border,
        ),
        child: mark == Mark.crossed
            ? Icon(Icons.close, size: size * 0.55, color: scheme.outline)
            : null,
      ),
    );
  }

  /// An empty line shows a single 0, as in paper puzzles.
  static List<int> _orZero(List<int> clue) => clue.isEmpty ? const [0] : clue;

  static TextStyle _dimIf(TextStyle style, bool done) =>
      done ? style.copyWith(color: style.color?.withValues(alpha: 0.3)) : style;
}
