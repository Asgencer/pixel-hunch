# Pixel Hunch

A daily pixel puzzle. Everyone gets the same hidden picture each day. Paint the grid using the number clues, and guess what the picture is **as early as you can**: the less you uncover, the more points you score.

> Work in progress. The puzzle engine and its tests are done; the game screens, arcade mode and leaderboards are next.

## How to play

- **Clues:** the numbers beside each row and above each column give the lengths of the filled runs in that line, in order. `3 1` means a run of three, a gap, then a single cell.
- **Painting:** paint a cell you think is filled. A correct cell turns the picture's real colour, so a red heart or a green tree starts to show early. A wrong paint is a mistake and the cell is crossed out for you, so the picture you see is always correct.
- **Guessing:** guess at any time. You have three guesses per picture.
- **Sharing:** your result can be shared without spoiling the picture:

```
Pixel Hunch #12
🎯 Guessed at 34% · 54 pts
🟨🟨🟨⬜⬜⬜⬜⬜⬜⬜
❌✅
```

### Scoring

| | Points |
|---|---|
| Start | 100 |
| Each percent of the picture uncovered before the guess | −1 |
| Each wrong guess | −10 |
| Each mistaken cell | −2 |
| A correct guess is always worth at least | 1 |

### Modes

- **Daily:** one picture per calendar day, the same for everyone, with a daily leaderboard.
- **Arcade:** three minutes, pictures one after another, three misses and you are out.

## How it is built

- **Flutter**, one codebase for web, Android, iOS and Linux desktop.
- **Pure Dart core** (`lib/core/`) with no Flutter imports, so the rules are easy to test:
  - `line_solver.dart`: a line-by-line solver, the same reasoning a person uses. For each row or column it finds every cell that is forced by the clue, then repeats over the grid until nothing changes.
  - `puzzle_session.dart`: painting, mistakes, the uncovered percentage and guesses for one picture.
  - `guess.dart`: matching guesses against accepted answers. It forgives case, punctuation, plurals, spaces and one missing or extra letter, but not a swapped letter, so "mouse" never counts as "house".
  - `daily.dart`: maps a calendar date to a puzzle number. It counts calendar days, so a daylight-saving change cannot skip or repeat a puzzle.
  - `arcade.dart`: the timed arcade run.
- **Pictures** live in `assets/puzzles/*.json` as rows of letters with a small colour palette (`.` is empty). A test runs the solver on every picture and fails if any of them would need guessing to finish. That guarantees every shipped puzzle has exactly one solution and can be solved by logic alone. Other tests check that no picture's answer is accepted for a different picture and that every colour is dark enough to see on the white board.

## Running it

```sh
flutter create --platforms=web,android,linux .   # first time only: generates platform folders
flutter pub get
flutter test
flutter run -d chrome
```

Every push runs the analyzer, the tests and a web build on GitHub Actions.

## License

MIT
