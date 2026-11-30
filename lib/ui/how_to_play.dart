import 'package:flutter/material.dart';

/// The rules, shown on the first visit and from the help button.
Future<void> showHowToPlay(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('How to play'),
      content: const SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Rule(
              icon: Icons.grid_on,
              text: 'A picture is hidden in the grid. The numbers next to each '
                  'row and above each column are the lengths of its filled '
                  'runs, in order. "3 1" means three in a row, a gap, then one.',
            ),
            _Rule(
              icon: Icons.brush,
              text: 'Tap a cell to paint it. Painting a cell that should stay '
                  'empty is a mistake; it gets crossed out for you.',
            ),
            _Rule(
              icon: Icons.close,
              text: 'Switch to Cross, or long-press, to mark a cell you know is '
                  'empty.',
            ),
            _Rule(
              icon: Icons.lightbulb_outline,
              text: 'Guess what the picture is whenever you like. You have '
                  'three guesses. The less you uncover first, the more points '
                  'you get.',
            ),
            _Rule(
              icon: Icons.today,
              text: 'Everyone gets the same picture each day. Come back '
                  'tomorrow for a new one.',
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Let's play"),
        ),
      ],
    ),
  );
}

class _Rule extends StatelessWidget {
  const _Rule({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
