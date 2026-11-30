import 'dart:convert';

import 'picture.dart';

/// Reads a puzzle file (`assets/puzzles/*.json`).
///
/// ```json
/// {"version": 1, "pictures": [{"id": "heart", "answers": ["heart"],
///   "rows": ["..##..", "..."]}]}
/// ```
List<Picture> parsePictures(String json) {
  final data = jsonDecode(json) as Map<String, dynamic>;
  final version = data['version'];
  if (version != 1) {
    throw FormatException('Unsupported puzzle file version: $version');
  }
  final pictures = data['pictures'] as List;
  return [
    for (final entry in pictures) Picture.fromJson(entry as Map<String, dynamic>),
  ];
}
