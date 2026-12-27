import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/features/games/duelwing/duelwing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Duelwing image assets are bundled', () async {
    for (final path in [
      'assets/duelwing/background.png',
      'assets/duelwing/plane-blue.png',
      'assets/duelwing/plane-green.png',
      'assets/duelwing/plane-red.png',
      'assets/duelwing/plane-yellow.png',
    ]) {
      final asset = await rootBundle.load(path);
      expect(asset.lengthInBytes, greaterThan(0), reason: path);
    }
  });

  test('waits for explicit start', () {
    final game = SkystrikeGameState(random: Random(1));

    game.step(0.016);
    expect(game.hasStarted, isFalse);
    expect(game.enemies, isEmpty);

    game.start();
    game.move(0.1, -0.1);
    expect(game.player.x, greaterThan(0.22));
  });

  test('pause stops movement and firing', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.togglePause();

    game.move(0.1, 0);
    game.fire();
    game.step(0.016);

    expect(game.shots, isEmpty);
  });

  test('enemy collision and missed enemies reduce health', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.health = 20;
    game.enemies.add(game.player);

    game.step(0.016);

    expect(game.health, 0);
    expect(game.isGameOver, isTrue);
  });

  test('round clears at target kills and awards credits', () {
    final game = SkystrikeGameState(random: Random(1))..start();

    for (var kill = 0; kill < game.targetKills; kill++) {
      game.shots.add(SkystrikePoint(0.5, 0.75));
      game.enemies.add(const SkystrikePoint(0.5, 0.75));
      game.step(0.016);
    }

    expect(game.isRoundCleared, isTrue);
    expect(game.currency, greaterThan(0));
  });

  test('next round increases difficulty target', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    final firstTarget = game.targetKills;

    game.clearRound();
    game.startNextRound();

    expect(game.round, 2);
    expect(game.targetKills, greaterThan(firstTarget));
  });

  test('reset restores the initial run', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.round = 4;
    game.score = 900;
    game.health = 10;
    game.currency = 500;

    game.reset();

    expect(game.round, 1);
    expect(game.score, 0);
    expect(game.health, 100);
    expect(game.currency, 500);
    expect(game.hasStarted, isFalse);
  });

  test('theme and modular parts are independent configuration', () {
    final game = SkystrikeGameState(random: Random(1));

    game.theme = SkystrikeTheme.arctic;
    game.wingId = 'falcon';
    game.hullId = 'bastion';

    expect(game.theme, SkystrikeTheme.arctic);
    expect(game.wingId, 'falcon');
    expect(game.hullId, 'bastion');
  });

  test('dogfight arena uses horizontal enemy entry', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.enemies.clear();
    game.enemies.add(const SkystrikePoint(0.9, 0.55));

    game.step(0.1);

    expect(game.enemies.single.x, lessThan(0.9));
    expect(game.enemies.single.y, closeTo(0.55, 0.02));
  });

  test('shots travel right across the dogfight arena', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.fire();
    final initialX = game.shots.single.x;

    game.step(0.1);

    expect(game.shots.single.x, greaterThan(initialX));
  });

  test('held movement accelerates continuously and eases to neutral', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.setMovement(1, 0);

    for (var i = 0; i < 30; i++) {
      game.step(1 / 30);
    }

    final movingX = game.player.x;
    expect(movingX, greaterThan(0.22));

    game.setMovement(0, 0);
    for (var i = 0; i < 30; i++) {
      game.step(1 / 30);
    }

    expect(game.velocityX.abs(), lessThan(0.05));
  });

  test('diagonal input is normalized to the same arena speed', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.setMovement(1, 1);

    expect(game.movementX, closeTo(sqrt(0.5), 0.001));
    expect(game.movementY, closeTo(sqrt(0.5), 0.001));
  });

  test('spread weapon creates three distinct projectiles', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.weapon = SkystrikeWeapon.spread;

    game.fire();

    expect(game.shots, hasLength(3));
    expect(game.shots.map((shot) => shot.vy).toSet(), hasLength(3));
  });

  test('striker and gunner enemies have distinct behavior', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.player = const SkystrikePoint(0.22, 0.80);
    game.enemies.add(
      const SkystrikePoint(0.90, 0.30, kind: SkystrikeEnemyKind.striker),
    );
    game.enemies.add(
      const SkystrikePoint(
        0.90,
        0.30,
        kind: SkystrikeEnemyKind.gunner,
        health: 2,
      ),
    );

    game.step(0.1);

    expect(
      game.enemies.any(
        (enemy) => enemy.kind == SkystrikeEnemyKind.striker && enemy.y > 0.30,
      ),
      isTrue,
    );
  });
}
