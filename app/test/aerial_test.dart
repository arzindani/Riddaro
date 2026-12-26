import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/aerial_dogfight.dart';

void main() {
  test('waits for explicit start', () {
    final game = AerialGameState(random: Random(1));

    game.step(0.016);

    expect(game.hasStarted, isFalse);
    expect(game.enemies, isEmpty);

    game.start();
    game.move(0.1, -0.1);

    expect(game.player.x, greaterThan(0.5));
  });

  test('pause stops movement and controls', () {
    final game = AerialGameState(random: Random(1));
    game.start();
    game.togglePause();
    final player = game.player;

    game.move(0.1, -0.1);
    game.fire('cannon');
    game.step(0.016);

    expect(game.player, player);
    expect(game.playerShots, isEmpty);
  });

  test('reset restores initial state', () {
    final game = AerialGameState(random: Random(1));
    game.start();
    game.score = 500;
    game.health = 20;
    game.nitro = 1;

    game.reset();

    expect(game.score, 0);
    expect(game.health, 100);
    expect(game.nitro, 0);
    expect(game.hasStarted, isFalse);
    expect(game.isGameOver, isFalse);
  });

  test('nitro boost requires full charge and active start', () {
    final game = AerialGameState(random: Random(1));
    final initialY = game.player.y;
    game.nitro = 1;

    game.nitroBoost();
    expect(game.player.y, initialY);

    game.start();
    game.nitroBoost();
    expect(game.nitro, 0);
    expect(game.player.y, lessThan(initialY));
  });
}
