import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AerialPoint {
  const AerialPoint(this.x, this.y);
  final double x;
  final double y;
}

enum NovaTheme { solar, nebula, frost }

class NovaGameState {
  NovaGameState({Random? random, this.theme = NovaTheme.solar})
    : _random = random ?? Random();

  final Random _random;
  NovaTheme theme;
  AerialPoint player = const AerialPoint(0.5, 0.82);
  final List<AerialPoint> playerShots = [];
  final List<AerialPoint> enemies = [];
  final List<AerialPoint> powerUps = [];
  int score = 0;
  int health = 100;
  double nitro = 0;
  bool hasStarted = false;
  bool isPaused = false;
  bool isGameOver = false;
  double elapsed = 0;

  void reset() {
    player = const AerialPoint(0.5, 0.82);
    playerShots.clear();
    enemies.clear();
    powerUps.clear();
    score = 0;
    health = 100;
    nitro = 0;
    hasStarted = false;
    isPaused = false;
    isGameOver = false;
    elapsed = 0;
  }

  void start() {
    if (!isGameOver) {
      hasStarted = true;
      isPaused = false;
    }
  }

  void togglePause() {
    if (hasStarted && !isGameOver) isPaused = !isPaused;
  }

  void move(double dx, double dy) {
    if (!hasStarted || isPaused || isGameOver) return;
    player = AerialPoint(
      (player.x + dx).clamp(0.05, 0.95),
      (player.y + dy).clamp(0.12, 0.94),
    );
  }

  void fire(String weapon) {
    if (!hasStarted || isPaused || isGameOver) return;
    final speedOffset = weapon == 'missile' ? -0.018 : -0.026;
    playerShots.add(AerialPoint(player.x, player.y + speedOffset));
  }

  void step(double dt) {
    if (!hasStarted || isPaused || isGameOver) return;
    elapsed += dt;
    nitro = (nitro + dt * 0.12).clamp(0.0, 1.0);

    for (var i = playerShots.length - 1; i >= 0; i--) {
      final shot = playerShots[i];
      playerShots[i] = AerialPoint(shot.x, shot.y - 0.65 * dt);
      if (shot.y < 0) playerShots.removeAt(i);
    }

    if (_random.nextDouble() < dt * 0.9) {
      enemies.add(AerialPoint(_random.nextDouble() * 0.90 + 0.05, -0.08));
    }
    if (_random.nextDouble() < dt * 0.14) {
      powerUps.add(AerialPoint(_random.nextDouble() * 0.90 + 0.05, -0.04));
    }

    for (var i = enemies.length - 1; i >= 0; i--) {
      final enemy = enemies[i];
      final moved = AerialPoint(enemy.x, enemy.y + 0.20 * dt);
      if (moved.y > 1.02) {
        enemies.removeAt(i);
        continue;
      }
      enemies[i] = moved;
      if (_distance(moved, player) < 0.055) {
        enemies.removeAt(i);
        health -= 20;
        if (health <= 0) isGameOver = true;
      }
    }

    for (var i = powerUps.length - 1; i >= 0; i--) {
      final item = powerUps[i];
      final moved = AerialPoint(item.x, item.y + 0.16 * dt);
      if (moved.y > 1.02) {
        powerUps.removeAt(i);
        continue;
      }
      powerUps[i] = moved;
      if (_distance(moved, player) < 0.06) {
        powerUps.removeAt(i);
        health = (health + 15).clamp(0, 100);
        nitro = (nitro + 0.25).clamp(0.0, 1.0);
        score += 25;
      }
    }

    for (var shotIndex = playerShots.length - 1; shotIndex >= 0; shotIndex--) {
      final shot = playerShots[shotIndex];
      for (var enemyIndex = enemies.length - 1; enemyIndex >= 0; enemyIndex--) {
        if (_distance(shot, enemies[enemyIndex]) < 0.045) {
          playerShots.removeAt(shotIndex);
          enemies.removeAt(enemyIndex);
          score += 100;
          break;
        }
      }
    }
  }

  void nitroBoost() {
    if (nitro >= 1.0 && hasStarted && !isPaused && !isGameOver) {
      nitro = 0;
      player = AerialPoint(player.x, (player.y - 0.12).clamp(0.12, 0.94));
    }
  }

  double _distance(AerialPoint a, AerialPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return sqrt(dx * dx + dy * dy);
  }
}

class NovaSquadronPage extends StatefulWidget {
  const NovaSquadronPage({super.key});

  @override
  State<NovaSquadronPage> createState() => _NovaSquadronPageState();
}

class _NovaSquadronPageState extends State<NovaSquadronPage>
    with SingleTickerProviderStateMixin {
  late final NovaGameState game;
  late final Ticker ticker;
  Duration? previousTick;
  int bestScore = 0;
  final FocusNode focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    game = NovaGameState();
    game.reset();
    ticker = createTicker(_tick);
    ticker.start();
    _loadBestScore();
  }

  Future<void> _loadBestScore() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      bestScore = preferences.getInt('frightflight_best_score') ?? 0;
    });
  }

  Future<void> _saveBestScore() async {
    if (game.score <= bestScore) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('frightflight_best_score', game.score);
    if (!mounted) return;
    setState(() => bestScore = game.score);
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
    setState(() => game.step(dt));
    if (game.isGameOver) _saveBestScore();
  }

  void _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (!game.hasStarted && event.logicalKey == LogicalKeyboardKey.enter) {
      setState(game.start);
      return;
    }
    const step = 0.055;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.keyA) {
      setState(() => game.move(-step, 0));
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.keyD) {
      setState(() => game.move(step, 0));
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
        event.logicalKey == LogicalKeyboardKey.keyW) {
      setState(() => game.move(0, -step));
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.keyS) {
      setState(() => game.move(0, step));
    } else if (event.logicalKey == LogicalKeyboardKey.keyZ) {
      setState(() => game.fire('mine'));
    } else if (event.logicalKey == LogicalKeyboardKey.keyX) {
      setState(() => game.fire('missile'));
    } else if (event.logicalKey == LogicalKeyboardKey.keyC) {
      setState(() => game.fire('cannon'));
    } else if (event.logicalKey == LogicalKeyboardKey.space) {
      setState(game.nitroBoost);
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
      backgroundColor: const Color(0xFFF7F2E8),
      appBar: AppBar(
        title: const Text('Nova Squadron'),
        backgroundColor: const Color(0xFFF7F2E8),
        foregroundColor: const Color(0xFF17202A),
        actions: [
          IconButton(
            tooltip: 'Pause',
            onPressed: game.hasStarted
                ? () => setState(game.togglePause)
                : null,
            icon: Icon(
              game.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${game.score}  •  ${game.health} HP',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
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
              child: CustomPaint(painter: NovaBoardPainter(game: game)),
            ),
            if (!game.hasStarted) Center(child: _startScreen()),
            if (game.isPaused)
              Center(
                child: _overlay('Paused', 'Resume', () {
                  setState(game.togglePause);
                }),
              ),
            if (game.isGameOver) Center(child: _gameOverOverlay()),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _directionButton(Icons.arrow_back_rounded, -0.055, 0),
                      _directionButton(Icons.arrow_upward_rounded, 0, -0.055),
                      _directionButton(Icons.arrow_downward_rounded, 0, 0.055),
                      _directionButton(Icons.arrow_forward_rounded, 0.055, 0),
                      _weaponButton('Mine', 'mine', Icons.blur_circular),
                      _weaponButton('Missile', 'missile', Icons.rocket_launch),
                      _weaponButton('Cannon', 'cannon', Icons.my_location),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD18A70),
                          foregroundColor: const Color(0xFF17202A),
                        ),
                        onPressed: () => setState(game.nitroBoost),
                        child: const Text('Nitro'),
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

  Widget _directionButton(IconData icon, double dx, double dy) {
    return IconButton.filled(
      onPressed: () => setState(() => game.move(dx, dy)),
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFF356B64),
        foregroundColor: Colors.white,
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
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nova Squadron',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Color(0xFF17202A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Clear the swarm and collect power-ups.',
            style: TextStyle(color: Color(0xFF425B63)),
          ),
          const SizedBox(height: 14),
          const _NovaInstructionRow('Move', 'Arrows or W A S D'),
          const _NovaInstructionRow('Mine', 'Z'),
          const _NovaInstructionRow('Missile', 'X'),
          const _NovaInstructionRow('Cannon', 'C'),
          const _NovaInstructionRow('Nitro', 'Space'),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF356B64),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => setState(game.start),
              child: const Text('Start flight  •  Enter'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _weaponButton(String label, String weapon, IconData icon) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF356B64)),
      onPressed: () => setState(() => game.fire(weapon)),
      icon: Icon(icon),
      label: Text(label),
    );
  }

  Widget _overlay(String title, String action, VoidCallback onAction) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2E8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17202A),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF356B64),
            ),
            onPressed: onAction,
            child: Text(action),
          ),
        ],
      ),
    );
  }

  Widget _gameOverOverlay() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2E8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Flight ended',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17202A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Score ${game.score} • Best $bestScore',
            style: const TextStyle(color: Color(0xFF17202A)),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF356B64),
            ),
            onPressed: () => setState(() {
              game.reset();
            }),
            child: const Text('Fly again'),
          ),
        ],
      ),
    );
  }
}

class _NovaInstructionRow extends StatelessWidget {
  const _NovaInstructionRow(this.label, this.shortcut);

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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE3ECE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(shortcut),
          ),
        ],
      ),
    );
  }
}

class NovaBoardPainter extends CustomPainter {
  const NovaBoardPainter({required this.game});

  final NovaGameState game;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF9EC7BE),
    );

    final enemyPaint = Paint()..color = const Color(0xFFD18A70);
    for (final enemy in game.enemies) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(enemy.x * size.width, enemy.y * size.height),
            width: 28,
            height: 18,
          ),
          const Radius.circular(6),
        ),
        enemyPaint,
      );
    }

    final shotPaint = Paint()..color = const Color(0xFFD2B36B);
    for (final shot in game.playerShots) {
      canvas.drawCircle(
        Offset(shot.x * size.width, shot.y * size.height),
        4,
        shotPaint,
      );
    }

    final powerPaint = Paint()..color = const Color(0xFFF7F2E8);
    for (final item in game.powerUps) {
      canvas.drawCircle(
        Offset(item.x * size.width, item.y * size.height),
        7,
        powerPaint,
      );
    }

    final playerPaint = Paint()..color = const Color(0xFF356B64);
    final player = Offset(
      game.player.x * size.width,
      game.player.y * size.height,
    );
    final path = Path()
      ..moveTo(player.dx, player.dy - 20)
      ..lineTo(player.dx - 24, player.dy + 18)
      ..lineTo(player.dx, player.dy + 10)
      ..lineTo(player.dx + 24, player.dy + 18)
      ..close();
    canvas.drawPath(path, playerPaint);
  }

  @override
  bool shouldRepaint(NovaBoardPainter oldDelegate) => true;
}
