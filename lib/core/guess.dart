const _articles = {'a', 'an', 'the'};

/// Lower-cases, drops punctuation and articles, and turns simple plurals into
/// singulars, so "The Cats!" and "cat" compare equal.
String normalizeGuess(String input) {
  final lettersOnly = input.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
  final words = lettersOnly
      .split(' ')
      .where((word) => word.isNotEmpty && !_articles.contains(word))
      .map(_singular);
  return words.join(' ');
}

String _singular(String word) {
  if (word.length > 3 && word.endsWith('s') && !word.endsWith('ss')) {
    return word.substring(0, word.length - 1);
  }
  return word;
}

/// True when [guess] matches one of [answers].
///
/// Spaces are ignored ("lightbulb" matches "light bulb") and, for answers of
/// five letters or more, one missing or extra letter is forgiven ("umbrela"
/// matches "umbrella"). A swapped letter is not, because that is often a
/// different word: "mouse" must not count as "house".
bool isCorrectGuess(String guess, Iterable<String> answers) {
  final typed = _compact(guess);
  if (typed.isEmpty) return false;
  for (final answer in answers) {
    final expected = _compact(answer);
    if (typed == expected) return true;
    if (expected.length >= 5 && _oneLetterApart(typed, expected)) return true;
  }
  return false;
}

String _compact(String text) => normalizeGuess(text).replaceAll(' ', '');

/// True when [a] and [b] differ by exactly one inserted or deleted letter.
bool _oneLetterApart(String a, String b) {
  if ((a.length - b.length).abs() != 1) return false;
  final longer = a.length > b.length ? a : b;
  final shorter = a.length > b.length ? b : a;
  var i = 0;
  while (i < shorter.length && shorter[i] == longer[i]) {
    i++;
  }
  // Skip one letter of the longer word; the rest must match exactly.
  return shorter.substring(i) == longer.substring(i + 1);
}
