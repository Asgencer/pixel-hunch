import 'package:flutter/material.dart';

import 'ui/daily_screen.dart';

void main() => runApp(const PixelHunchApp());

class PixelHunchApp extends StatelessWidget {
  const PixelHunchApp({super.key, this.today, this.loadPuzzleFile});

  /// The date to play; tests pass a fixed one.
  final DateTime? today;

  /// Overrides how the daily puzzle file is read; used by tests.
  final Future<String> Function()? loadPuzzleFile;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixel Hunch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3D5AFE),
        useMaterial3: true,
      ),
      home: DailyScreen(today: today, loadPuzzleFile: loadPuzzleFile),
    );
  }
}
