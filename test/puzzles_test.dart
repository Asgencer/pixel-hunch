import 'dart:io';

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
