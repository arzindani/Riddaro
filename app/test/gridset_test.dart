import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riddaro_app/features/games/gridset/gridset_game.dart';
import 'package:riddaro_app/features/games/gridset/gridset_patterns.dart';

void main() {
  test('generates deterministic boards and clues', () {
    final date = DateTime.utc(2026, 12, 26);
    final first = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.colored,
    );
    final second = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.colored,
    );

    expect(first.solution, second.solution);
    expect(first.rowClues.length, 7);
    expect(first.columnClues.length, 7);
  });

  test('colored clues preserve colored runs', () {
    final puzzle = generateGridsetPuzzle(
      date: DateTime.utc(2026, 12, 26),
      difficulty: GridsetDifficulty.easy,
      variant: GridsetVariant.colored,
    );

    expect(puzzle.solution.length, 25);
    expect(puzzle.rowClues.length, 5);
    for (var index = 0; index < puzzle.size; index++) {
      final rows = List.generate(
        puzzle.size,
        (offset) => puzzle.solution[index * puzzle.size + offset],
      );
      final columns = List.generate(
        puzzle.size,
        (offset) => puzzle.solution[offset * puzzle.size + index],
      );
      for (final entry in [
        (rows, puzzle.rowClues[index]),
        (columns, puzzle.columnClues[index]),
      ]) {
        final values = entry.$1;
        final expected = <(int, int)>[];
        for (var i = 0; i < values.length;) {
          final color = values[i];
          if (color == 0) {
            i++;
            continue;
          }
          var end = i + 1;
          while (end < values.length && values[end] == color) {
            end++;
          }
          expected.add((end - i, color));
          i = end;
        }
        if (expected.isEmpty) expected.add((0, 0));
        expect(
          entry.$2.map((clue) => (clue.length, clue.color)).toList(),
          expected,
          reason: 'Solution line: $values',
        );
      }
    }
  });

  test('difficulty sizes increase with difficulty', () {
    expect(GridsetDifficulty.easy.size, 5);
    expect(GridsetDifficulty.medium.size, 7);
    expect(GridsetDifficulty.hard.size, 10);
    expect(GridsetDifficulty.expert.size, 15);
  });

  test('easy and medium puzzles retain recognizable silhouettes', () {
    for (final difficulty in [
      GridsetDifficulty.easy,
      GridsetDifficulty.medium,
    ]) {
      final puzzle = generateGridsetPuzzle(
        date: DateTime.utc(2026, 12, 26),
        difficulty: difficulty,
        variant: GridsetVariant.colored,
      );

      final filled = puzzle.solution.where((value) => value != 0).length;
      expect(filled, greaterThan(puzzle.size * 3 ~/ 2));
    }
  });

  test('every difficulty uses a validated recognizable pattern', () {
    for (final difficulty in GridsetDifficulty.values) {
      final size = difficulty.size;
      final patterns = gridsetTwemojiPatterns[size];
      expect(patterns, isNotNull, reason: difficulty.name);
      expect(patterns, isNotEmpty, reason: difficulty.name);

      final puzzle = generateGridsetPuzzle(
        date: DateTime.utc(2026, 12, 26),
        difficulty: difficulty,
        variant: GridsetVariant.colored,
      );
      expect(puzzle.solution.length, size * size);
      expect(
        puzzle.solution.where((value) => value != 0).length,
        inInclusiveRange(size * 3 ~/ 2, size * size),
        reason: difficulty.name,
      );
    }
  });

  testWidgets('picture reveal renders for a solved puzzle', (tester) async {
    final puzzle = generateGridsetPuzzle(
      date: DateTime.utc(2026, 12, 26),
      difficulty: GridsetDifficulty.easy,
      variant: GridsetVariant.colored,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GridsetPictureReveal(
            puzzle: puzzle,
            variant: GridsetVariant.colored,
          ),
        ),
      ),
    );

    expect(find.byType(GridsetPictureReveal), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('daily puzzles select a named deterministic pattern', () {
    final date = DateTime.utc(2026, 12, 26);
    final first = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.colored,
    );
    final second = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.colored,
    );

    expect(first.solution, second.solution);
    expect(first.patternName, isNotEmpty);
    expect(first.patternName, second.patternName);
  });

  test(
    'black-and-white generation remains deterministic compatibility mode',
    () {
      final puzzle = generateGridsetPuzzle(
        date: DateTime.utc(2026, 12, 26),
        difficulty: GridsetDifficulty.medium,
        variant: GridsetVariant.blackAndWhite,
      );

      expect(puzzle.solution, isNotEmpty);
      expect(puzzle.patternName, isNotEmpty);
    },
  );
}
