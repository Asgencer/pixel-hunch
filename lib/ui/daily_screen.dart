import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/daily.dart';
import '../core/puzzle_library.dart';
import '../core/puzzle_session.dart';
import '../core/scoring.dart';
import '../core/share.dart';
import '../data/result_store.dart';
import 'board.dart';
import 'how_to_play.dart';

/// Today's puzzle: the same picture for everyone on the same date.
class DailyScreen extends StatefulWidget {
  const DailyScreen({super.key, this.today, this.loadPuzzleFile});

  /// The date to play. Defaults to now; tests pass a fixed date.
  final DateTime? today;

  /// Reads the daily puzzle file. Defaults to the bundled asset; tests read
  /// the file from disk instead.
  final Future<String> Function()? loadPuzzleFile;

  @override
  State<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends State<DailyScreen> {
  late final int _number = puzzleNumberFor(widget.today ?? DateTime.now());
  final _guessController = TextEditingController();

  PuzzleSession? _session;
  DailyResult? _result;
  bool _crossMode = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _guessController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final json = await (widget.loadPuzzleFile ?? _loadBundledPuzzles)();
      final picture = pictureForNumber(_number, parsePictures(json));
      final saved = await ResultStore.load(_number);
      final firstVisit = await ResultStore.isFirstVisit();
      if (!mounted) return;
      setState(() {
        _session = PuzzleSession(picture);
        _result = saved;
      });
      if (firstVisit) await showHowToPlay(context);
    } catch (error, stack) {
      debugPrint('Loading the daily puzzle failed: $error\n$stack');
      if (!mounted) return;
      setState(() => _loadError = "Could not load today's picture.");
    }
  }

  static Future<String> _loadBundledPuzzles() =>
      rootBundle.loadString('assets/puzzles/daily.json');

  void _tapCell(int row, int column) {
    final session = _session;
    if (session == null) return;
    setState(() {
      if (_crossMode) {
        session.cross(row, column);
      } else {
        session.paint(row, column);
      }
    });
  }

  void _longPressCell(int row, int column) {
    final session = _session;
    if (session == null) return;
    HapticFeedback.selectionClick();
    setState(() => session.cross(row, column));
  }

  Future<void> _submitGuess() async {
    final session = _session;
    if (session == null || _result != null) return;
    final outcome = session.guess(_guessController.text);
    switch (outcome) {
      case GuessResult.notAllowed:
        return;
      case GuessResult.wrong:
        _guessController.clear();
        setState(() {});
        final left = session.guessesLeft;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Not quite. $left ${left == 1 ? 'guess' : 'guesses'} left.'),
          ),
        );
      case GuessResult.correct:
      case GuessResult.gameOver:
        final result = DailyResult(
          won: outcome == GuessResult.correct,
          revealedPercent: session.revealedPercent,
          wrongGuesses: session.wrongGuesses,
          points: session.points,
        );
        _guessController.clear();
        FocusScope.of(context).unfocus();
        setState(() => _result = result);
        await ResultStore.save(_number, result);
        if (!mounted) return;
        await _showResultDialog(session, result);
    }
  }

  Future<void> _share(DailyResult result) async {
    final text = dailyShareText(
      puzzleNumber: _number,
      won: result.won,
      revealedPercent: result.revealedPercent,
      wrongGuesses: result.wrongGuesses,
      points: result.points,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Result copied. Paste it anywhere.')),
    );
  }

  Future<void> _showResultDialog(PuzzleSession session, DailyResult result) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(result.won ? 'You got it!' : 'Out of guesses'),
        content: Text(
          result.won
              ? 'It was ${_withArticle(session.picture.displayName)}. '
                  'You guessed at ${result.revealedPercent}% and scored '
                  '${result.points} points.'
              : 'It was ${_withArticle(session.picture.displayName)}. '
                  'Better luck tomorrow!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _share(result);
            },
            icon: const Icon(Icons.share),
            label: const Text('Share'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final error = _loadError;
    return Scaffold(
      appBar: AppBar(
        title: Text('Pixel Hunch #$_number'),
        actions: [
          IconButton(
            tooltip: 'How to play',
            icon: const Icon(Icons.help_outline),
            onPressed: () => showHowToPlay(context),
          ),
        ],
      ),
      body: SafeArea(
        child: error != null
            ? Center(child: Text(error))
            : session == null
                ? const Center(child: CircularProgressIndicator())
                : _buildGame(context, session),
      ),
    );
  }

  Widget _buildGame(BuildContext context, PuzzleSession session) {
    final result = _result;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StatusRow(
                revealedPercent: result != null
                    ? result.revealedPercent
                    : session.revealedPercent,
                guessesLeft: result != null
                    ? Scoring.maxGuesses - result.wrongGuesses
                    : session.guessesLeft,
                mistakes: session.mistakes,
              ),
              const SizedBox(height: 16),
              Board(
                session: session,
                showSolution: result != null,
                onTapCell: result != null ? null : _tapCell,
                onLongPressCell: result != null ? null : _longPressCell,
              ),
              const SizedBox(height: 20),
              if (result != null)
                _FinishedPanel(
                  answer: session.picture.displayName,
                  result: result,
                  nextNumber: _number + 1,
                  onShare: () => _share(result),
                )
              else
                ..._buildControls(session),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildControls(PuzzleSession session) {
    return [
      Center(
        child: SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              icon: Icon(Icons.brush),
              label: Text('Paint'),
            ),
            ButtonSegment(
              value: true,
              icon: Icon(Icons.close),
              label: Text('Cross'),
            ),
          ],
          selected: {_crossMode},
          onSelectionChanged: (selection) =>
              setState(() => _crossMode = selection.first),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _guessController,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submitGuess(),
              decoration: const InputDecoration(
                hintText: 'What is it?',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _submitGuess,
            child: const Text('Guess'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        session.isComplete
            ? 'The picture is complete. What is it?'
            : 'Guess any time. The earlier you guess, the more points you get.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ];
  }
}

/// "a cat", "an umbrella".
String _withArticle(String noun) {
  final startsWithVowel = 'aeiou'.contains(noun.isEmpty ? 'x' : noun[0]);
  return '${startsWithVowel ? 'an' : 'a'} $noun';
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.revealedPercent,
    required this.guessesLeft,
    required this.mistakes,
  });

  final int revealedPercent;
  final int guessesLeft;
  final int mistakes;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    // Each item shrinks to fit on narrow phones instead of overflowing.
    Widget fit(Widget child) => Flexible(
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        fit(Text('Revealed $revealedPercent%', style: style)),
        const SizedBox(width: 8),
        fit(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Guesses ', style: style),
              for (var i = 0; i < Scoring.maxGuesses; i++)
                Icon(
                  i < guessesLeft ? Icons.circle : Icons.circle_outlined,
                  size: 12,
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        fit(Text('Mistakes $mistakes', style: style)),
      ],
    );
  }
}

class _FinishedPanel extends StatelessWidget {
  const _FinishedPanel({
    required this.answer,
    required this.result,
    required this.nextNumber,
    required this.onShare,
  });

  final String answer;
  final DailyResult result;
  final int nextNumber;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              result.won ? '🎯 ${result.points} points' : '🙈 Not guessed',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text('It was ${_withArticle(answer)}.', style: textTheme.bodyLarge),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onShare,
              icon: const Icon(Icons.share),
              label: const Text('Share result'),
            ),
            const SizedBox(height: 8),
            Text(
              'Come back tomorrow for Pixel Hunch #$nextNumber.',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
