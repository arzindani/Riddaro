import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riddaro_app/features/games/duelwing/duelwing.dart';
import 'package:riddaro_app/economy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Duelwing image assets are bundled', () async {
    for (final path in [
      'assets/duelwing/background.png',
      'assets/duelwing/puff-small.png',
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
    game.enemies.add(
      SkystrikeEnemy(
        game.player.x,
        game.player.y,
        behavior: SkystrikeEnemyBehavior.pursuit,
      ),
    );

    game.step(0.016);

    expect(game.health, 0);
    expect(game.isGameOver, isTrue);
  });

  test('round clears at target kills and awards credits', () {
    final game = SkystrikeGameState(random: Random(1))..start();

    for (var kill = 0; kill < game.targetKills; kill++) {
      game.shots.add(const SkystrikeShot(0.5, 0.75));
      game.enemies.add(
        SkystrikeEnemy(0.5, 0.75, behavior: SkystrikeEnemyBehavior.pursuit),
      );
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

  test('Duelwing has original pilot and six-part loadout catalogs', () {
    expect(SkystrikePilot.values, hasLength(3));
    for (final type in SkystrikePartType.values) {
      expect(
        skystrikeParts.where((part) => part.type == type).length,
        greaterThanOrEqualTo(6),
        reason: type.name,
      );
    }
  });

  test('dogfight arena uses horizontal enemy entry', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.enemies.clear();
    game.enemies.add(
      SkystrikeEnemy(0.9, 0.55, behavior: SkystrikeEnemyBehavior.pursuit),
    );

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

  test('daily rewards grant Coins and are only claimed once per UTC day', () {
    final state = RiddaroEconomyState();
    final random = Random(1);

    final first = RiddaroEconomy.claimDaily(
      state,
      DateTime.utc(2026, 1, 1, 12),
      random,
    );
    final duplicate = RiddaroEconomy.claimDaily(
      state,
      DateTime.utc(2026, 1, 1, 18),
      random,
    );

    expect(first.claimed, isTrue);
    expect(first.coins, 100);
    expect(state.coins, 100);
    expect(duplicate.claimed, isFalse);
  });

  test('consecutive daily rewards increase streak and coin reward', () {
    final state = RiddaroEconomyState(lastRewardDate: '2026-01-01', streak: 1);

    final reward = RiddaroEconomy.claimDaily(
      state,
      DateTime.utc(2026, 1, 2),
      Random(1),
    );

    expect(reward.streak, 2);
    expect(reward.coins, 125);
  });

  test(
    'provider-neutral purchase adapter remains disabled until configured',
    () async {
      final adapter = DisabledRiddaroPurchaseAdapter();
      final offers = await adapter.getOffers();
      final purchase = await adapter.purchase('gems-100');

      expect(offers, hasLength(3));
      expect(purchase.success, isFalse);
      expect(purchase.message, contains('not enabled'));
    },
  );

  test('held diagonal input accelerates continuously and normalizes speed', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.setInput(SkystrikeInput.right, true);
    game.setInput(SkystrikeInput.down, true);

    for (var i = 0; i < 30; i++) {
      game.step(1 / 60);
    }

    expect(game.player.x, greaterThan(0.22));
    expect(game.player.y, greaterThan(0.55));
    expect(game.velocityX.abs(), closeTo(game.velocityY.abs(), 0.02));
  });

  test('releasing held input eases movement to neutral', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.setInput(SkystrikeInput.right, true);
    for (var i = 0; i < 30; i++) {
      game.step(1 / 60);
    }
    game.setInput(SkystrikeInput.right, false);
    final xAtRelease = game.player.x;
    for (var i = 0; i < 30; i++) {
      game.step(1 / 60);
    }

    expect(game.player.x, greaterThan(xAtRelease));
    expect(game.velocityX, lessThan(0.34));
  });

  test('spread weapon creates three readable projectiles', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.weapon = SkystrikeWeapon.spread;
    game.fire();

    expect(game.shots, hasLength(3));
    expect(
      game.shots.map((shot) => shot.dy).toSet(),
      containsAll([-0.12, 0, 0.12]),
    );
  });

  test('ranged enemy fires a telegraphed projectile toward the player', () {
    final game = SkystrikeGameState(random: Random(1))..start();
    game.enemies.add(
      SkystrikeEnemy(0.8, 0.55, behavior: SkystrikeEnemyBehavior.ranged),
    );

    game.step(0.016);

    expect(game.enemyShots, isNotEmpty);
  });
}
