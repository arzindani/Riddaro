import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/features/games/snake/snake_game.dart';

void main() {
  test('waits for explicit start', () {
    final game = SnakeGameState(boardSize: 10);

    expect(game.hasStarted, isFalse);
    game.step();
    expect(game.snake.last, const SnakePoint(5, 5));

    game.start();
    game.step();
    expect(game.snake.last, isNot(const SnakePoint(5, 5)));
  });

  test('grows and scores after eating', () {
    final game = SnakeGameState(boardSize: 10);
    game.food = const SnakePoint(6, 5);
    final initialLength = game.snake.length;
    game.start();

    game.step();

    expect(game.snake.length, initialLength + 1);
    expect(game.score, 100);
  });

  test('detects body collision', () {
    final game = SnakeGameState(boardSize: 4);
    game.snake = const [
      SnakePoint(1, 1),
      SnakePoint(1, 2),
      SnakePoint(2, 2),
      SnakePoint(2, 1),
    ];
    game.direction = SnakeDirection.right;
    game.queuedDirection = SnakeDirection.down;
    game.start();

    game.step();

    expect(game.isGameOver, isTrue);
  });

  test('hard mode stops at walls and preserves mode after reset', () {
    final game = SnakeGameState(boardSize: 4);
    game.wrapWalls = false;
    game.reset();
    game.start();
    game.snake = const [SnakePoint(3, 1), SnakePoint(2, 1), SnakePoint(1, 1)];
    game.direction = SnakeDirection.right;

    game.step();

    expect(game.wrapWalls, isFalse);
    expect(game.isGameOver, isTrue);
  });

  test('easy and medium wrapping remain enabled after reset', () {
    final game = SnakeGameState(boardSize: 4);
    game.wrapWalls = true;

    game.reset();

    expect(game.wrapWalls, isTrue);
  });

  test('seeded food generation is deterministic', () {
    final first = SnakeGameState(boardSize: 10);
    first.useSeed(1234);
    final second = SnakeGameState(boardSize: 10);
    second.useSeed(1234);

    expect(first.food, second.food);
  });

  test('pause and restart reset transient game state', () {
    final game = SnakeGameState(boardSize: 10);
    game.start();
    game.togglePause();

    expect(game.isPaused, isTrue);

    game.reset();

    expect(game.hasStarted, isFalse);
    expect(game.isPaused, isFalse);
    expect(game.isGameOver, isFalse);
  });

  test('easy and medium walls wrap to the opposite side', () {
    final game = SnakeGameState(boardSize: 4);
    game.wrapWalls = true;
    game.start();
    game.snake = const [SnakePoint(1, 3), SnakePoint(2, 3), SnakePoint(0, 3)];
    game.direction = SnakeDirection.left;
    game.queuedDirection = SnakeDirection.left;

    game.step();

    expect(game.snake.last, const SnakePoint(3, 3));
  });
}
