import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/flappy_game.dart';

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
}
