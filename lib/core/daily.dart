/// The first day of Pixel Hunch: puzzle #1.
final DateTime launchDay = DateTime.utc(2026, 12, 1);

/// The puzzle number for the player's local calendar day.
///
/// Everyone on the same calendar date gets the same number, like a daily
/// newspaper puzzle. Dates are compared as plain calendar days (in UTC) so a
/// daylight-saving change can never skip or repeat a day.
int puzzleNumberFor(DateTime localNow) {
  final today = DateTime.utc(localNow.year, localNow.month, localNow.day);
  final days = today.difference(launchDay).inDays;
  return days < 0 ? 1 : days + 1;
}

/// Picks the picture for [puzzleNumber] from [pictures], wrapping around when
/// the list runs out.
T pictureForNumber<T>(int puzzleNumber, List<T> pictures) {
  if (pictures.isEmpty) {
    throw StateError('There are no daily pictures.');
  }
  final index = (puzzleNumber - 1) % pictures.length;
  return pictures[index];
}
