import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../asset_registry.dart';
import '../../../economy.dart';
import '../../../guest_session.dart';
import '../widgets/game_status_overlay.dart';

enum SkystrikeTheme { dawn, dusk, arctic }

enum SkystrikePartType { nose, hull, wings }

enum SkystrikePilot { comet, ranger, ember }

class SkystrikePart {
  const SkystrikePart({
    required this.id,
    required this.name,
    required this.type,
    required this.cost,
    required this.speed,
    required this.health,
    required this.damage,
  });

  final String id;
  final String name;
  final SkystrikePartType type;
  final int cost;
  final double speed;
  final int health;
  final double damage;
}

const skystrikeParts = [
  SkystrikePart(
    id: 'kite',
    name: 'Kite Nose',
    type: SkystrikePartType.nose,
    cost: 0,
    speed: 0,
    health: 0,
    damage: 0.08,
  ),
  SkystrikePart(
    id: 'falcon',
    name: 'Falcon Wings',
    type: SkystrikePartType.wings,
    cost: 40,
    speed: 0.10,
    health: 0,
    damage: 0,
  ),
  SkystrikePart(
    id: 'bastion',
    name: 'Bastion Hull',
    type: SkystrikePartType.hull,
    cost: 60,
    speed: 0,
    health: 25,
    damage: 0,
  ),
];

class SkystrikePoint {
  const SkystrikePoint(this.x, this.y);

  final double x;
  final double y;
}

enum SkystrikeInput { left, right, up, down }

enum SkystrikeWeapon { pulse, spread }

enum SkystrikeEnemyBehavior { pursuit, dash, ranged }

class SkystrikeShot extends SkystrikePoint {
  const SkystrikeShot(super.x, super.y, {this.dx = 0.78, this.dy = 0});

  final double dx;
  final double dy;
}

class SkystrikeEnemy {
  SkystrikeEnemy(this.x, this.y, {required this.behavior});

  double x;
  double y;
  final SkystrikeEnemyBehavior behavior;
  double attackCooldown = 0;
}

class SkystrikeGameState {
  SkystrikeGameState({Random? random}) : _random = random ?? Random();

  final Random _random;
  SkystrikeTheme theme = SkystrikeTheme.dawn;
  SkystrikePilot pilot = SkystrikePilot.comet;
  String noseId = 'kite';
  String wingId = 'kite';
  String hullId = 'kite';

  SkystrikePoint player = const SkystrikePoint(0.22, 0.55);
  final List<SkystrikeShot> shots = [];
  final List<SkystrikeShot> enemyShots = [];
  final List<SkystrikeEnemy> enemies = [];
  final Set<SkystrikeInput> heldInputs = {};
  SkystrikeWeapon weapon = SkystrikeWeapon.pulse;
  double velocityX = 0;
  double velocityY = 0;
  double fireCooldown = 0;
  bool isFiring = false;
  double elapsed = 0;
  int round = 1;
  int kills = 0;
  int score = 0;
  int currency = 0;
  int coins = 0;
  int gems = 0;
  int health = 100;
  bool hasStarted = false;
  bool isPaused = false;
  bool isGameOver = false;
  bool isRoundCleared = false;

  int get targetKills => 5 + round * 2;

  void reset() {
    player = const SkystrikePoint(0.22, 0.55);
    shots.clear();
    enemyShots.clear();
    enemies.clear();
    heldInputs.clear();
    velocityX = 0;
    velocityY = 0;
    fireCooldown = 0;
    isFiring = false;
    elapsed = 0;
    round = 1;
    kills = 0;
    score = 0;
    health = 100;
    hasStarted = false;
    isPaused = false;
    isGameOver = false;
    isRoundCleared = false;
  }

  void start() {
    if (!isGameOver && !isRoundCleared) {
      hasStarted = true;
      isPaused = false;
    }
  }

  void togglePause() {
    if (hasStarted && !isGameOver && !isRoundCleared) {
      isPaused = !isPaused;
      if (isPaused) {
        heldInputs.clear();
        isFiring = false;
      }
    }
  }

  void move(double dx, double dy) {
    if (!hasStarted || isPaused || isGameOver || isRoundCleared) return;
    player = SkystrikePoint(
      (player.x + dx).clamp(0.08, 0.92),
      (player.y + dy).clamp(0.16, 0.88),
    );
  }

  void setInput(SkystrikeInput input, bool pressed) {
    if (pressed) {
      heldInputs.add(input);
    } else {
      heldInputs.remove(input);
    }
  }

  void setFiring(bool pressed) {
    isFiring = pressed;
  }

  void fire() {
    if (!hasStarted || isPaused || isGameOver || isRoundCleared) return;
    if (fireCooldown > 0) return;
    if (weapon == SkystrikeWeapon.pulse) {
      shots.add(SkystrikeShot(player.x + 0.055, player.y));
      fireCooldown = 0.16;
    } else {
      shots.add(SkystrikeShot(player.x + 0.055, player.y, dy: -0.12));
      shots.add(SkystrikeShot(player.x + 0.055, player.y));
      shots.add(SkystrikeShot(player.x + 0.055, player.y, dy: 0.12));
      fireCooldown = 0.34;
    }
  }

  void step(double dt) {
    if (!hasStarted || isPaused || isGameOver || isRoundCleared) return;
    elapsed += dt;
    fireCooldown = (fireCooldown - dt).clamp(0, 10).toDouble();
    if (isFiring) fire();

    double inputX = 0;
    double inputY = 0;
    if (heldInputs.contains(SkystrikeInput.left)) inputX -= 1;
    if (heldInputs.contains(SkystrikeInput.right)) inputX += 1;
    if (heldInputs.contains(SkystrikeInput.up)) inputY -= 1;
    if (heldInputs.contains(SkystrikeInput.down)) inputY += 1;
    if (inputX != 0 || inputY != 0) {
      final length = sqrt(inputX * inputX + inputY * inputY);
      inputX /= length;
      inputY /= length;
    }

    final acceleration = 0.78;
    final deceleration = 2.2;
    velocityX +=
        (inputX * 0.34 - velocityX) *
        (inputX == 0 ? deceleration : acceleration) *
        dt;
    velocityY +=
        (inputY * 0.34 - velocityY) *
        (inputY == 0 ? deceleration : acceleration) *
        dt;
    if (inputX == 0 && velocityX.abs() < 0.002) velocityX = 0;
    if (inputY == 0 && velocityY.abs() < 0.002) velocityY = 0;
    player = SkystrikePoint(
      (player.x + velocityX * dt).clamp(0.08, 0.92),
      (player.y + velocityY * dt).clamp(0.16, 0.88),
    );

    for (var i = shots.length - 1; i >= 0; i--) {
      final shot = shots[i];
      final moved = SkystrikeShot(
        shot.x + shot.dx * dt,
        shot.y + shot.dy * dt,
        dx: shot.dx,
        dy: shot.dy,
      );
      if (moved.x > 1.05 || moved.y < 0.12 || moved.y > 0.92) {
        shots.removeAt(i);
      } else {
        shots[i] = moved;
      }
    }

    for (var i = enemyShots.length - 1; i >= 0; i--) {
      final shot = enemyShots[i];
      final moved = SkystrikeShot(
        shot.x + shot.dx * dt,
        shot.y + shot.dy * dt,
        dx: shot.dx,
        dy: shot.dy,
      );
      if (moved.x < -0.05 ||
          moved.x > 1.05 ||
          moved.y < 0.12 ||
          moved.y > 0.92) {
        enemyShots.removeAt(i);
      } else {
        enemyShots[i] = moved;
      }
    }

    final spawnChance = (0.24 + round * 0.08) * dt;
    if (_random.nextDouble() < spawnChance) {
      final behaviorRoll = _random.nextInt(round >= 2 ? 3 : 2);
      final behavior = switch (behaviorRoll) {
        0 => SkystrikeEnemyBehavior.pursuit,
        1 => SkystrikeEnemyBehavior.dash,
        _ => SkystrikeEnemyBehavior.ranged,
      };
      enemies.add(
        SkystrikeEnemy(
          1.05,
          0.18 + _random.nextDouble() * 0.62,
          behavior: behavior,
        ),
      );
    }

    for (var i = enemies.length - 1; i >= 0; i--) {
      final enemy = enemies[i];
      enemy.attackCooldown = (enemy.attackCooldown - dt)
          .clamp(0, 10)
          .toDouble();
      double moveX = -(0.12 + round * 0.018) * dt;
      double moveY = sin(elapsed * 2.4 + i) * 0.002;
      if (enemy.behavior == SkystrikeEnemyBehavior.pursuit) {
        final dx = player.x - enemy.x;
        final dy = player.y - enemy.y;
        final length = sqrt(dx * dx + dy * dy);
        if (length > 0) {
          moveX += dx / length * 0.08 * dt;
          moveY += dy / length * 0.10 * dt;
        }
      } else if (enemy.behavior == SkystrikeEnemyBehavior.dash) {
        moveX -= (0.10 + (elapsed % 1.2 < 0.25 ? 0.32 : 0)) * dt;
      } else if (enemy.behavior == SkystrikeEnemyBehavior.ranged &&
          enemy.x < 0.82 &&
          enemy.attackCooldown == 0) {
        enemy.attackCooldown = 1.8;
        final dx = player.x - enemy.x;
        final dy = player.y - enemy.y;
        final length = sqrt(dx * dx + dy * dy);
        if (length > 0) {
          enemyShots.add(
            SkystrikeShot(
              enemy.x - 0.04,
              enemy.y,
              dx: dx / length * 0.28,
              dy: dy / length * 0.28,
            ),
          );
        }
      }
      enemy.x = (enemy.x + moveX).clamp(-0.06, 1.05);
      enemy.y = (enemy.y + moveY).clamp(0.16, 0.88);
      if (enemy.x < -0.06) {
        enemies.removeAt(i);
        health = (health - 15).clamp(0, 100);
        if (health == 0) isGameOver = true;
      }
    }

    for (var shotIndex = shots.length - 1; shotIndex >= 0; shotIndex--) {
      for (var enemyIndex = enemies.length - 1; enemyIndex >= 0; enemyIndex--) {
        if (_distanceCoordinates(
              shots[shotIndex].x,
              shots[shotIndex].y,
              enemies[enemyIndex].x,
              enemies[enemyIndex].y,
            ) <
            0.075) {
          shots.removeAt(shotIndex);
          enemies.removeAt(enemyIndex);
          kills++;
          score += 100 * round;
          break;
        }
      }
      if (kills >= targetKills) {
        clearRound();
        break;
      }
    }

    for (final enemy in List<SkystrikeEnemy>.from(enemies)) {
      if (_distanceCoordinates(enemy.x, enemy.y, player.x, player.y) < 0.06) {
        enemies.remove(enemy);
        health = (health - 20).clamp(0, 100);
        if (health == 0) isGameOver = true;
      }
    }

    for (var i = enemyShots.length - 1; i >= 0; i--) {
      final shot = enemyShots[i];
      if (_distanceCoordinates(shot.x, shot.y, player.x, player.y) < 0.055) {
        enemyShots.removeAt(i);
        health = (health - 12).clamp(0, 100);
        if (health == 0) isGameOver = true;
      }
    }
  }

  void clearRound() {
    isRoundCleared = true;
    hasStarted = true;
    shots.clear();
    enemyShots.clear();
    enemies.clear();
    final reward = 20 + round * 10;
    currency += reward;
  }

  void startNextRound() {
    if (!isRoundCleared) return;
    round++;
    kills = 0;
    enemyShots.clear();
    heldInputs.clear();
    isFiring = false;
    isRoundCleared = false;
    hasStarted = true;
    isPaused = false;
  }

  double _distanceCoordinates(double ax, double ay, double bx, double by) {
    final dx = ax - bx;
    final dy = ay - by;
    return sqrt(dx * dx + dy * dy);
  }
}

class SkystrikePage extends StatefulWidget {
  const SkystrikePage({super.key});

  @override
  State<SkystrikePage> createState() => _SkystrikePageState();
}

class _SkystrikePageState extends State<SkystrikePage>
    with SingleTickerProviderStateMixin {
  late final SkystrikeGameState game;
  RiddaroEconomyState economy = RiddaroEconomyState();
  late final Ticker ticker;
  Duration? previousTick;
  final FocusNode focusNode = FocusNode();
  Set<String> unlocked = {'kite'};
  int bestScore = 0;

  @override
  void initState() {
    super.initState();
    game = SkystrikeGameState();
    ticker = createTicker(_tick)..start();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final preferences = await SharedPreferences.getInstance();
    final account = await GuestSession.instance.loadPreferences();
    if (!mounted) return;
    setState(() {
      bestScore = preferences.getInt('skystrike_best_score') ?? 0;
      unlocked = (preferences.getStringList('skystrike_unlocked') ?? ['kite'])
          .toSet();
      game.currency = preferences.getInt('skystrike_currency') ?? 0;
      economy = RiddaroEconomyState(
        coins:
            account['duelwing_coins'] as int? ??
            preferences.getInt('duelwing_coins') ??
            0,
        gems:
            account['duelwing_gems'] as int? ??
            preferences.getInt('duelwing_gems') ??
            0,
        streak:
            account['duelwing_daily_streak'] as int? ??
            preferences.getInt('duelwing_daily_streak') ??
            0,
        lastRewardDate:
            account['duelwing_last_reward_date'] as String? ??
            preferences.getString('duelwing_last_reward_date'),
      );
      final daily = RiddaroEconomy.claimDaily(
        economy,
        DateTime.now(),
        Random.secure(),
      );
      game.coins = economy.coins;
      game.gems = economy.gems;
      if (daily.claimed) {
        preferences.setInt('duelwing_coins', economy.coins);
        preferences.setInt('duelwing_gems', economy.gems);
        preferences.setInt('duelwing_daily_streak', economy.streak);
        preferences.setString(
          'duelwing_last_reward_date',
          economy.lastRewardDate!,
        );
        GuestSession.instance.savePreference('duelwing_coins', economy.coins);
        GuestSession.instance.savePreference('duelwing_gems', economy.gems);
        GuestSession.instance.savePreference(
          'duelwing_daily_streak',
          economy.streak,
        );
        GuestSession.instance.savePreference(
          'duelwing_last_reward_date',
          economy.lastRewardDate!,
        );
      }
      final weaponName = preferences.getString('skystrike_weapon');
      game.weapon = SkystrikeWeapon.values.firstWhere(
        (weapon) => weapon.name == weaponName,
        orElse: () => SkystrikeWeapon.pulse,
      );
      final pilotName =
          preferences.getString('skystrike_pilot') ?? SkystrikePilot.comet.name;
      game.pilot = SkystrikePilot.values.firstWhere(
        (pilot) => pilot.name == pilotName,
        orElse: () => SkystrikePilot.comet,
      );
      final themeName =
          preferences.getString('skystrike_theme') ?? SkystrikeTheme.dawn.name;
      game.theme = SkystrikeTheme.values.firstWhere(
        (theme) => theme.name == themeName,
        orElse: () => SkystrikeTheme.dawn,
      );
    });
  }

  Future<void> _saveProgress() async {
    final preferences = await SharedPreferences.getInstance();
    if (game.score > bestScore) {
      bestScore = game.score;
      await preferences.setInt('skystrike_best_score', bestScore);
    }
    await preferences.setInt('skystrike_currency', game.currency);
    await preferences.setString('skystrike_weapon', game.weapon.name);
    await preferences.setStringList('skystrike_unlocked', unlocked.toList());
    await preferences.setString('skystrike_theme', game.theme.name);
    await preferences.setString('skystrike_pilot', game.pilot.name);
    await preferences.setInt('duelwing_coins', game.coins);
    await preferences.setInt('duelwing_gems', game.gems);
    await GuestSession.instance.savePreference('duelwing_coins', game.coins);
    await GuestSession.instance.savePreference('duelwing_gems', game.gems);
  }

  void _tick(Duration elapsed) {
    if (!mounted) return;
    if (previousTick == null) {
      previousTick = elapsed;
      return;
    }
    final dt = ((elapsed - previousTick!).inMicroseconds / 1000000)
        .clamp(0.0, 0.034)
        .toDouble();
    previousTick = elapsed;
    setState(() {
      game.step(dt);
      if (game.isRoundCleared || game.isGameOver) _saveProgress();
    });
  }

  void _handleKey(KeyEvent event) {
    final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
    final isUp = event is KeyUpEvent;
    if (!isDown && !isUp) return;
    if (isDown &&
        !game.hasStarted &&
        event.logicalKey == LogicalKeyboardKey.enter) {
      setState(game.start);
      return;
    }

    SkystrikeInput? input;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.keyA) {
      input = SkystrikeInput.left;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.keyD) {
      input = SkystrikeInput.right;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
        event.logicalKey == LogicalKeyboardKey.keyW) {
      input = SkystrikeInput.up;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.keyS) {
      input = SkystrikeInput.down;
    }
    if (input != null) {
      game.setInput(input, isDown);
      return;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyC ||
        event.logicalKey == LogicalKeyboardKey.space) {
      game.setFiring(isDown);
    }
  }

  @override
  void dispose() {
    ticker.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10212B),
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DuelwingMark(size: 30),
            SizedBox(width: 8),
            Text('Duelwing'),
          ],
        ),
        backgroundColor: const Color(0xFF10212B),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Controls',
            onPressed: _showControls,
            icon: const Icon(Icons.keyboard_rounded),
          ),
          IconButton(
            tooltip: 'Stats and loadout',
            onPressed: _showStats,
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: 'Pause',
            onPressed: game.hasStarted
                ? () => setState(game.togglePause)
                : null,
            icon: Icon(
              game.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            ),
          ),
        ],
      ),
      body: KeyboardListener(
        focusNode: focusNode,
        autofocus: true,
        onKeyEvent: _handleKey,
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        AppAssets.duelwingBackground,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.expand(),
                      ),
                      CustomPaint(painter: SkystrikePainter(game: game)),
                      Positioned(
                        left: game.player.x * constraints.maxWidth - 44,
                        top: game.player.y * constraints.maxHeight - 36,
                        width: 88,
                        height: 73,
                        child: Image.asset(
                          _playerAsset(),
                          errorBuilder: (context, error, stackTrace) =>
                              const _DuelwingPlaneFallback(),
                        ),
                      ),
                      for (final enemy in game.enemies)
                        Positioned(
                          left: enemy.x * constraints.maxWidth - 44,
                          top: enemy.y * constraints.maxHeight - 36,
                          width: 88,
                          height: 73,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.diagonal3Values(-1.0, 1.0, 1.0),
                            child: Image.asset(
                              AppAssets.duelwingRed,
                              errorBuilder: (context, error, stackTrace) =>
                                  const _DuelwingEnemyFallback(),
                            ),
                          ),
                        ),
                      for (final shot in game.enemyShots)
                        Positioned(
                          left: shot.x * constraints.maxWidth - 5,
                          top: shot.y * constraints.maxHeight - 5,
                          width: 10,
                          height: 10,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFFECA35A),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFFF1BD),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _hud(
                'Round ${game.round}',
                '${game.kills}/${game.targetKills} • ${game.weapon.name}',
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: _hud(
                '${game.health} HP',
                '${game.coins} Coins • ${game.gems} Gems',
              ),
            ),
            if (!game.hasStarted) Center(child: _startScreen()),
            if (game.isPaused)
              _overlay('Paused', 'Resume', () => setState(game.togglePause)),
            if (game.isRoundCleared)
              _overlay(
                'Round ${game.round} clear!',
                'Next round',
                () => setState(() {
                  game.startNextRound();
                  _saveProgress();
                }),
              ),
            if (game.isGameOver)
              _overlay(
                'Flight ended',
                'Fly again',
                () => setState(() {
                  game.reset();
                  _saveProgress();
                }),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _touchButton(
                        Icons.arrow_left_rounded,
                        SkystrikeInput.left,
                      ),
                      _touchButton(
                        Icons.arrow_upward_rounded,
                        SkystrikeInput.up,
                      ),
                      _touchButton(
                        Icons.arrow_downward_rounded,
                        SkystrikeInput.down,
                      ),
                      _touchButton(
                        Icons.arrow_right_rounded,
                        SkystrikeInput.right,
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTapDown: (_) => game.setFiring(true),
                        onTapUp: (_) => game.setFiring(false),
                        onTapCancel: () => game.setFiring(false),
                        child: FilledButton(
                          onPressed: null,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.my_location),
                              SizedBox(width: 8),
                              Text('Fire'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _startScreen() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 390),
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2E8),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DUELWING',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Color(0xFF17202A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Dogfight left to right. Intercept enemy aces and clear each round.',
            style: TextStyle(color: Color(0xFF425B63)),
          ),
          const SizedBox(height: 14),
          const _SkystrikeInstructionRow('Move', 'Arrows or W A S D'),
          const _SkystrikeInstructionRow('Fire', 'C or Space'),
          const _SkystrikeInstructionRow('Touch', 'Arrow and Fire buttons'),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => setState(game.start),
              child: const Text('Start round  •  Enter'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hud(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xCC10212B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(value, style: const TextStyle(color: Color(0xFFBFD7D2))),
        ],
      ),
    );
  }

  Widget _touchButton(IconData icon, SkystrikeInput input) {
    return GestureDetector(
      onTapDown: (_) => game.setInput(input, true),
      onTapUp: (_) => game.setInput(input, false),
      onTapCancel: () => game.setInput(input, false),
      child: IconButton.filled(
        onPressed: null,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF356B64),
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _overlay(String title, String action, VoidCallback onAction) {
    return GameStatusOverlay(
      title: title,
      actionLabel: action,
      onAction: onAction,
    );
  }

  String _playerAsset() {
    return switch (game.pilot) {
      SkystrikePilot.comet => AppAssets.duelwingBlue,
      SkystrikePilot.ranger => AppAssets.duelwingGreen,
      SkystrikePilot.ember => AppAssets.duelwingYellow,
    };
  }

  void _showControls() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Controls',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 12),
              Text('Keyboard: Arrows/WASD to move, C or Space to fire'),
              SizedBox(height: 8),
              Text('Touch: Use directional and Fire buttons'),
            ],
          ),
        ),
      ),
    );
  }

  void _showStats() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Loadout and stats',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Round ${game.round}  •  Score ${game.score}  •  Best $bestScore',
                  ),
                  Text('Credits ${game.currency}'),
                  const SizedBox(height: 16),
                  const Text(
                    'Weapon',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Wrap(
                    spacing: 8,
                    children: SkystrikeWeapon.values.map((weapon) {
                      final label = weapon == SkystrikeWeapon.pulse
                          ? 'Pulse'
                          : 'Spread';
                      return ChoiceChip(
                        label: Text(label),
                        selected: game.weapon == weapon,
                        onSelected: (_) => setSheetState(() {
                          setState(() => game.weapon = weapon);
                          _saveProgress();
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pilot',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Wrap(
                    spacing: 8,
                    children: SkystrikePilot.values.map((pilot) {
                      final label = switch (pilot) {
                        SkystrikePilot.comet => 'Comet',
                        SkystrikePilot.ranger => 'Ranger',
                        SkystrikePilot.ember => 'Ember',
                      };
                      return ChoiceChip(
                        label: Text(label),
                        selected: game.pilot == pilot,
                        onSelected: (_) => setSheetState(() {
                          setState(() => game.pilot = pilot);
                          _saveProgress();
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Theme',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Wrap(
                    spacing: 8,
                    children: SkystrikeTheme.values.map((theme) {
                      return ChoiceChip(
                        label: Text(theme.name),
                        selected: game.theme == theme,
                        onSelected: (_) => setSheetState(() {
                          setState(() => game.theme = theme);
                          _saveProgress();
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Parts',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  for (final part in skystrikeParts)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(part.name),
                      subtitle: Text(
                        '+${part.health} hull  +${part.speed.toStringAsFixed(2)} speed  +${part.damage.toStringAsFixed(2)} damage',
                      ),
                      trailing: unlocked.contains(part.id)
                          ? const Text('Owned')
                          : Text('${part.cost}'),
                      onTap: unlocked.contains(part.id)
                          ? null
                          : () {
                              if (game.currency < part.cost) return;
                              setSheetState(() {
                                setState(() {
                                  game.currency -= part.cost;
                                  unlocked.add(part.id);
                                  if (part.type == SkystrikePartType.nose) {
                                    game.noseId = part.id;
                                  }
                                  if (part.type == SkystrikePartType.wings) {
                                    game.wingId = part.id;
                                  }
                                  if (part.type == SkystrikePartType.hull) {
                                    game.hullId = part.id;
                                  }
                                });
                                _saveProgress();
                              });
                            },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DuelwingPlaneFallback extends StatelessWidget {
  const _DuelwingPlaneFallback();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DuelwingPlaneFallbackPainter());
  }
}

class _DuelwingEnemyFallback extends StatelessWidget {
  const _DuelwingEnemyFallback();

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(-1.0, 1.0, 1.0),
      child: CustomPaint(painter: _DuelwingPlaneFallbackPainter(enemy: true)),
    );
  }
}

class _DuelwingPlaneFallbackPainter extends CustomPainter {
  const _DuelwingPlaneFallbackPainter({this.enemy = false});

  final bool enemy;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.50, size.height * 0.50);
    final paint = Paint()
      ..color = enemy ? const Color(0xFFD18A70) : const Color(0xFF6D9F96)
      ..style = PaintingStyle.fill;
    final plane = Path()
      ..moveTo(size.width * 0.92, center.dy)
      ..lineTo(size.width * 0.20, size.height * 0.16)
      ..lineTo(size.width * 0.34, center.dy)
      ..lineTo(size.width * 0.20, size.height * 0.84)
      ..close();
    canvas.drawPath(plane, paint);
    canvas.drawCircle(
      center,
      size.width * 0.055,
      Paint()..color = const Color(0xFFF7F2E8),
    );
  }

  @override
  bool shouldRepaint(_DuelwingPlaneFallbackPainter oldDelegate) =>
      oldDelegate.enemy != enemy;
}

class DuelwingMark extends StatelessWidget {
  const DuelwingMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: DuelwingMarkPainter()),
    );
  }
}

class DuelwingMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = const Color(0xFFF7F2E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final accent = Paint()..color = const Color(0xFFD2B36B);

    final left = Path()
      ..moveTo(size.width * 0.48, size.height * 0.50)
      ..lineTo(size.width * 0.10, size.height * 0.24)
      ..lineTo(size.width * 0.30, size.height * 0.72)
      ..close();
    final right = Path()
      ..moveTo(size.width * 0.52, size.height * 0.50)
      ..lineTo(size.width * 0.90, size.height * 0.24)
      ..lineTo(size.width * 0.70, size.height * 0.72)
      ..close();
    canvas.drawPath(left, ink..style = PaintingStyle.fill);
    canvas.drawPath(right, ink..style = PaintingStyle.fill);
    canvas.drawCircle(
      Offset(size.width * 0.50, size.height * 0.50),
      size.width * 0.10,
      accent,
    );
  }

  @override
  bool shouldRepaint(DuelwingMarkPainter oldDelegate) => false;
}

class _SkystrikeInstructionRow extends StatelessWidget {
  const _SkystrikeInstructionRow(this.label, this.shortcut);

  final String label;
  final String shortcut;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Text(shortcut, style: const TextStyle(color: Color(0xFF65767A))),
        ],
      ),
    );
  }
}

class SkystrikePainter extends CustomPainter {
  const SkystrikePainter({required this.game});

  final SkystrikeGameState game;

  @override
  void paint(Canvas canvas, Size size) {
    final themeColors = switch (game.theme) {
      SkystrikeTheme.dawn => const [
        Color(0xFF10212B),
        Color(0xFF356B64),
        Color(0xFFD2B36B),
      ],
      SkystrikeTheme.dusk => const [
        Color(0xFF241B35),
        Color(0xFF6D3F67),
        Color(0xFFE39A6A),
      ],
      SkystrikeTheme.arctic => const [
        Color(0xFF17324D),
        Color(0xFF72A7C8),
        Color(0xFFDCEFF4),
      ],
    };
    for (var i = 0; i < 9; i++) {
      final y = ((i * 0.13 + 0.04) * size.height) % size.height;
      final start = ((game.elapsed * 0.22 + i * 0.11) % 1.0) * size.width;
      canvas.drawLine(
        Offset(start, y),
        Offset((start + size.width * 0.12) % size.width, y),
        Paint()
          ..color = themeColors[2].withValues(alpha: 0.32)
          ..strokeWidth = 2,
      );
    }

    for (final shot in game.shots) {
      final x = shot.x * size.width;
      final y = shot.y * size.height;
      canvas.drawLine(
        Offset(x - 10, y),
        Offset(x + 4, y),
        Paint()
          ..color = themeColors[2]
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(SkystrikePainter oldDelegate) => true;
}
