import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// How a daily puzzle ended. Saved so the day cannot be replayed for a
/// better score, and so the result is still there after a reload.
class DailyResult {
  const DailyResult({
    required this.won,
    required this.revealedPercent,
    required this.wrongGuesses,
    this.points,
  });

  factory DailyResult.fromJson(Map<String, dynamic> json) {
    return DailyResult(
      won: json['won'] as bool,
      revealedPercent: json['revealed'] as int,
      wrongGuesses: json['wrong'] as int,
      points: json['points'] as int?,
    );
  }

  final bool won;
  final int revealedPercent;
  final int wrongGuesses;
  final int? points;

  Map<String, Object?> toJson() => {
        'won': won,
        'revealed': revealedPercent,
        'wrong': wrongGuesses,
        'points': points,
      };
}

/// Small key-value storage on the device (browser storage on the web).
class ResultStore {
  static const _seenHowToPlayKey = 'seen-how-to-play';

  static String _dailyKey(int puzzleNumber) => 'daily-$puzzleNumber';

  static Future<DailyResult?> load(int puzzleNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dailyKey(puzzleNumber));
    if (raw == null) return null;
    try {
      return DailyResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // A damaged entry should not lock the player out of today's puzzle.
      return null;
    }
  }

  static Future<void> save(int puzzleNumber, DailyResult result) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dailyKey(puzzleNumber), jsonEncode(result.toJson()));
  }

  /// True only the first time it is called on this device.
  static Future<bool> isFirstVisit() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(_seenHowToPlayKey) ?? false;
    if (!seen) await prefs.setBool(_seenHowToPlayKey, true);
    return !seen;
  }
}
