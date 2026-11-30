import 'package:flutter/material.dart';

import 'core/daily.dart';

void main() => runApp(const PixelHunchApp());

class PixelHunchApp extends StatelessWidget {
  const PixelHunchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixel Hunch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3D5AFE),
        useMaterial3: true,
      ),
      home: const _Placeholder(),
    );
  }
}

/// Shown until the game screens land in the next step.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final number = puzzleNumberFor(DateTime.now());
    return Scaffold(
      body: Center(
        child: Text(
          'Pixel Hunch #$number',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
