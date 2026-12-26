import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/gridset_game.dart';

void main() {
  test('generates deterministic boards and clues', () {
    final date = DateTime.utc(2026, 12, 26);
    final first = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.blackAndWhite,
    );
    final second = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.blackAndWhite,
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
    expect(puzzle.rowClues.expand((clues) => clues).isNotEmpty, isTrue);
  });

  test('difficulty sizes increase with difficulty', () {
    expect(GridsetDifficulty.easy.size, 5);
    expect(GridsetDifficulty.medium.size, 7);
    expect(GridsetDifficulty.hard.size, 10);
    expect(GridsetDifficulty.expert.size, 15);
  });
}
