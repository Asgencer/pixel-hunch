import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_hunch/core/guess.dart';

void main() {
  group('normalizeGuess', () {
    test('ignores case, punctuation, articles and simple plurals', () {
      expect(normalizeGuess('  The Cats!! '), 'cat');
      expect(normalizeGuess('a T-Shirt'), 't shirt');
    });

    test('keeps words ending in double s', () {
      expect(normalizeGuess('glass'), 'glass');
    });
  });

  group('isCorrectGuess', () {
    const umbrella = ['umbrella', 'parasol'];

    test('accepts any listed answer', () {
      expect(isCorrectGuess('Parasol', umbrella), isTrue);
    });

    test('ignores spaces between words', () {
      expect(isCorrectGuess('lightbulb', ['light bulb']), isTrue);
      expect(isCorrectGuess('light bulb', ['lightbulb']), isTrue);
    });

    test('forgives one typo in longer words', () {
      expect(isCorrectGuess('umbrela', umbrella), isTrue);
      expect(isCorrectGuess('umbrellla', umbrella), isTrue);
    });

    test('does not forgive typos in short words', () {
      expect(isCorrectGuess('car', ['cat']), isFalse);
      expect(isCorrectGuess('ca', ['cat']), isFalse);
    });

    test('a swapped letter is a different word', () {
      expect(isCorrectGuess('mouse', ['house']), isFalse);
      expect(isCorrectGuess('pocket', ['rocket']), isFalse);
    });

    test('rejects wrong and empty guesses', () {
      expect(isCorrectGuess('rain', umbrella), isFalse);
      expect(isCorrectGuess('   ', umbrella), isFalse);
      expect(isCorrectGuess('the', umbrella), isFalse);
    });
  });
}
