import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/features/games/skybound/flappy_game.dart';

void main() {
  test('waits for explicit start', () {
    final game = FlappyGameState(random: Random(1));

    final initialY = game.birdY;
    game.step(0.016);
    expect(game.birdY, initialY);

    game.start();
    game.flap();
    game.step(0.016);
    expect(game.birdY, lessThan(initialY));
  });

  test('pause stops physics', () {
    final game = FlappyGameState(random: Random(1));
    game.start();
    game.togglePause();
    final initialY = game.birdY;

    game.flap();
    game.step(0.016);

    expect(game.birdY, initialY);
  });

  test('reset restores ready state', () {
    final game = FlappyGameState(random: Random(1));
    game.start();
    game.score = 20;
    game.isGameOver = true;

    game.reset();

    expect(game.score, 0);
    expect(game.birdY, 0.5);
    expect(game.hasStarted, isFalse);
    expect(game.isPaused, isFalse);
    expect(game.isGameOver, isFalse);
  });

  test('pipe collision ends the game', () {
    final game = FlappyGameState(random: Random(1));
    game.start();
    game.pipes = [const FlappyPipe(x: 0.20, gapTop: 0.20, gapSize: 0.30)];
    game.birdY = 0.05;

    game.step(0.016);

    expect(game.isGameOver, isTrue);
  });

  test('bird radius is considered at pipe edges', () {
    final game = FlappyGameState(random: Random(1))..start();
    game.pipes = [const FlappyPipe(x: 0.20, gapTop: 0.20, gapSize: 0.30)];
    game.birdY = 0.16;

    game.step(0.016);

    expect(game.isGameOver, isTrue);
  });

  test('passing a pipe scores exactly once', () {
    final game = FlappyGameState(random: Random(1))..start();
    game.pipes = [const FlappyPipe(x: 0.38, gapTop: 0.2, gapSize: 0.6)];

    game.step(0.1);
    expect(game.score, 1);
    expect(game.isGameOver, isFalse);
    game.step(0.1);
    expect(game.score, 1);
  });

  for (final boundary in [
    FlappyGameState.topBoundary - 0.001,
    FlappyGameState.bottomBoundary + 0.001,
  ]) {
    test('crossing boundary $boundary ends the game', () {
      final game = FlappyGameState(random: Random(1))..start();
      game.birdY = boundary;
      game.step(0);
      expect(game.isGameOver, isTrue);
    });
  }

  test('seeded pipe generation is deterministic after reset', () {
    final first = FlappyGameState(random: Random(1234));
    final second = FlappyGameState(random: Random(1234));

    first.reset();
    second.reset();

    expect(
      first.pipes.map((pipe) => pipe.gapTop).toList(),
      second.pipes.map((pipe) => pipe.gapTop).toList(),
    );
  });
}
