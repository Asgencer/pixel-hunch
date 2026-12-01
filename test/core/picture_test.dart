import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/core/picture.dart';

void main() {
  group('Picture', () {
    test('palette letters are filled cells in their own colour', () {
      final picture = Picture(
        id: 'flag',
        answers: const ['flag'],
        rows: const ['rw.', '#..'],
        palette: const {'r': 0xFFE53935, 'w': 0xFF1E88E5},
      );
      expect(picture.isFilled(0, 0), isTrue);
      expect(picture.colorAt(0, 0), 0xFFE53935);
      expect(picture.colorAt(0, 1), 0xFF1E88E5);
      expect(picture.colorAt(0, 2), isNull);
      expect(picture.colorAt(1, 0), Picture.defaultColor);
      expect(picture.filledCount, 3);
    });

    test('a letter without a colour is rejected', () {
      expect(
        () => Picture(id: 'x', answers: const ['x'], rows: const ['q.']),
        throwsFormatException,
      );
    });

    test('rows must all have the same length', () {
      expect(
        () => Picture(id: 'x', answers: const ['x'], rows: const ['##', '#']),
        throwsFormatException,
      );
    });

    test('a picture needs an answer', () {
      expect(
        () => Picture(id: 'x', answers: const [], rows: const ['#']),
        throwsFormatException,
      );
    });

    test('reads colours from JSON', () {
      final picture = Picture.fromJson({
        'id': 'dot',
        'answers': ['dot'],
        'palette': {'r': '#E53935'},
        'rows': ['r.'],
      });
      expect(picture.colorAt(0, 0), 0xFFE53935);
    });
  });

  group('parseHexColor', () {
    test('reads #RRGGBB as an opaque colour', () {
      expect(parseHexColor('#1e88e5'), 0xFF1E88E5);
    });

    test('rejects other formats', () {
      expect(() => parseHexColor('1E88E5'), throwsFormatException);
      expect(() => parseHexColor('#FFF'), throwsFormatException);
    });
  });
}
