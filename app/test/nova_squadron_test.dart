import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/features/games/nova-squadron/nova_squadron.dart';

void main() {
  test('waits for explicit start', () {
    final game = NovaGameState(random: Random(1));

    game.step(0.016);

    expect(game.hasStarted, isFalse);
    expect(game.enemies, isEmpty);

    game.start();
    game.move(0.1, -0.1);

    expect(game.player.x, greaterThan(0.5));
  });

  test('pause stops movement and controls', () {
    final game = NovaGameState(random: Random(1));
    game.start();
    game.togglePause();
    final player = game.player;

    game.move(0.1, -0.1);
    game.fire('cannon');
    game.step(0.016);

    expect(game.player, player);
    expect(game.playerShots, isEmpty);
  });

  test('shots destroy enemies and increase score', () {
    final game = NovaGameState(random: Random(1))..start();
    game.fire('cannon');
    game.enemies.add(const AerialPoint(0.5, 0.75));

    game.step(0.016);

    expect(game.playerShots, isEmpty);
    expect(game.enemies, isEmpty);
    expect(game.score, 100);
    expect(game.health, 100);
  });

  test('enemy collisions deplete health and end the game', () {
    final game = NovaGameState(random: Random(1))..start();
    for (var hit = 1; hit <= 5; hit++) {
      game.enemies.add(game.player);
      game.step(0.016);
      expect(game.health, 100 - 20 * hit);
      expect(game.isGameOver, hit == 5);
    }
    game.enemies.add(game.player);
    game.step(0.016);
    expect(game.health, 0);
  });

  test('reset restores initial state', () {
    final game = NovaGameState(random: Random(1));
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
    final game = NovaGameState(random: Random(1));
    final initialY = game.player.y;
    game.nitro = 1;

    game.nitroBoost();
    expect(game.player.y, initialY);

    game.start();
    game.nitroBoost();
    expect(game.nitro, 0);
    expect(game.player.y, lessThan(initialY));
  });

  test('movement stays inside screen boundaries', () {
    final game = NovaGameState(random: Random(1))..start();

    game.move(-10, -10);
    expect(game.player.x, 0.05);
    expect(game.player.y, 0.12);

    game.move(10, 10);
    expect(game.player.x, 0.95);
    expect(game.player.y, 0.94);
  });

  test('missile shots use the missile movement offset', () {
    final game = NovaGameState(random: Random(1))..start();

    game.fire('missile');

    expect(game.playerShots, isNotEmpty);
    expect(game.playerShots.single.y, closeTo(game.player.y - 0.018, 0.001));
  });
}
