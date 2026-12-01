import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/core/clues.dart';
import 'package:pixel_hunch/core/guess.dart';
import 'package:pixel_hunch/core/line_solver.dart';
import 'package:pixel_hunch/core/picture.dart';
import 'package:pixel_hunch/core/puzzle_library.dart';

/// Every picture that ships must be fair: solvable by logic alone, with one
/// solution, and with answers that do not clash with other pictures.
void main() {
  final daily = parsePictures(File('assets/puzzles/daily.json').readAsStringSync());
  final arcade =
      parsePictures(File('assets/puzzles/arcade.json').readAsStringSync());

  void checkPool(String name, List<Picture> pictures, int size) {
    group('$name pictures', () {
      test('are not empty', () => expect(pictures, isNotEmpty));

      for (final picture in pictures) {
        test('${picture.id} is ${size}x$size', () {
          expect(picture.height, size);
          expect(picture.width, size);
        });

        test('${picture.id} has one solution reachable by logic', () {
          final result = solveByLines(Clues.of(picture));
          expect(result.contradiction, isFalse);
          expect(result.unknownCount, 0,
              reason: '${picture.id} needs guessing to solve');
        });

        test('${picture.id} colours stand out on a white board', () {
          for (final row in picture.colors) {
            for (final color in row.whereType<int>()) {
              expect(_luminance(color), lessThan(0.6),
                  reason: '${color.toRadixString(16)} is too light to see');
            }
          }
        });

        test('${picture.id} accepts its own answers', () {
          for (final answer in picture.answers) {
            expect(isCorrectGuess(answer, picture.answers), isTrue);
          }
        });
      }

      test('ids are unique', () {
        final ids = pictures.map((p) => p.id).toList();
        expect(ids.toSet().length, ids.length);
      });
    });
  }

  checkPool('daily', daily, 10);
  checkPool('arcade', arcade, 8);

  test('an answer for one picture is never accepted for another', () {
    final all = [...daily, ...arcade];
    for (final picture in all) {
      for (final other in all) {
        if (identical(picture, other)) continue;
        for (final answer in picture.answers) {
          expect(isCorrectGuess(answer, other.answers), isFalse,
              reason: '"$answer" (${picture.id}) would also solve ${other.id}');
        }
      }
    }
  });

  test('no picture appears in both the daily list and the arcade', () {
    final dailyIds = daily.map((p) => p.id).toSet();
    final shared = arcade.where((p) => dailyIds.contains(p.id));
    expect(shared, isEmpty);
  });
}

/// Relative luminance (WCAG), 0 for black and 1 for white.
double _luminance(int argb) {
  double channel(int shift) {
    final v = ((argb >> shift) & 0xFF) / 255;
    return v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0);
}
