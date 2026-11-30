/// The spoiler-free result players paste into chats, for example:
///
/// ```
/// Pixel Hunch #12
/// 🎯 Guessed at 34% · 64 pts
/// 🟨🟨🟨⬜⬜⬜⬜⬜⬜⬜
/// ❌✅
/// ```
///
/// The bar shows how much of the picture was uncovered (yellow) before the
/// guess, so friends can compare without seeing the picture.
String dailyShareText({
  required int puzzleNumber,
  required bool won,
  required int revealedPercent,
  required int wrongGuesses,
  int? points,
}) {
  final lines = <String>['Pixel Hunch #$puzzleNumber'];
  if (won) {
    lines.add('🎯 Guessed at $revealedPercent% · ${points ?? 0} pts');
  } else {
    lines.add('🙈 Not guessed this time');
  }
  final filledBlocks = _tenths(revealedPercent);
  lines.add('🟨' * filledBlocks + '⬜' * (10 - filledBlocks));
  lines.add('❌' * wrongGuesses + (won ? '✅' : ''));
  return lines.join('\n');
}

/// Rounds a percentage to whole tenths, but never shows an empty bar for a
/// guess made after uncovering at least one cell.
int _tenths(int percent) {
  if (percent <= 0) return 0;
  final tenths = (percent / 10).round();
  if (tenths < 1) return 1;
  if (tenths > 10) return 10;
  return tenths;
}
