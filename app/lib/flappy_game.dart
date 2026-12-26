import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlappyPipe {
  const FlappyPipe({
    required this.x,
    required this.gapTop,
    required this.gapSize,
  });

  final double x;
  final double gapTop;
  final double gapSize;
}

class FlappyGameState {
  FlappyGameState({Random? random}) : _random = random ?? Random();

  final Random _random;
  double birdY = 0.5;
  double velocity = 0;
  int score = 0;
  bool hasStarted = false;
  bool isPaused = false;
  bool isGameOver = false;
  List<FlappyPipe> pipes = [];

  void reset() {
    birdY = 0.5;
    velocity = 0;
    score = 0;
    hasStarted = false;
    isPaused = false;
    isGameOver = false;
    pipes = [for (var i = 0; i < 3; i++) _createPipe(1.05 + i * 0.72)];
  }

  void start() {
    if (isGameOver) return;
    hasStarted = true;
    isPaused = false;
  }

  void flap() {
    if (!hasStarted || isPaused || isGameOver) return;
    velocity = -0.48;
  }

  void togglePause() {
    if (hasStarted && !isGameOver) isPaused = !isPaused;
  }

  void step(double dt) {
    if (!hasStarted || isPaused || isGameOver) return;
    velocity += 1.08 * dt;
    birdY += velocity * dt;

    if (birdY < 0.05 || birdY > 0.95) {
      isGameOver = true;
      return;
    }

    for (var i = 0; i < pipes.length; i++) {
      var pipe = pipes[i];
      final previousX = pipe.x;
      pipe = FlappyPipe(
        x: pipe.x - 0.28 * dt,
        gapTop: pipe.gapTop,
        gapSize: pipe.gapSize,
      );

      if (pipe.x < -0.12) {
        final rightmost = pipes
            .map((candidate) => candidate.x)
            .reduce((a, b) => a > b ? a : b);
        pipe = _createPipe(rightmost + 0.72);
      }

      pipes[i] = pipe;
      if (previousX > 0.37 && pipe.x <= 0.37) score++;

      if (pipe.x < 0.30 && pipe.x > 0.10) {
        if (birdY < pipe.gapTop || birdY > pipe.gapTop + pipe.gapSize) {
          isGameOver = true;
          return;
        }
      }
    }
  }

  FlappyPipe _createPipe(double x) {
    return FlappyPipe(
      x: x,
      gapTop: 0.16 + _random.nextDouble() * 0.46,
      gapSize: 0.30,
    );
  }
}

class FlappyGamePage extends StatefulWidget {
  const FlappyGamePage({super.key});

  @override
  State<FlappyGamePage> createState() => _FlappyGamePageState();
}

class _FlappyGamePageState extends State<FlappyGamePage>
    with SingleTickerProviderStateMixin {
  late final FlappyGameState game;
  late final Ticker ticker;
  Duration? previousTick;
  int bestScore = 0;
  List<int> topScores = [];
  bool scoreRecorded = false;

  @override
  void initState() {
    super.initState();
    game = FlappyGameState();
    game.reset();
    ticker = createTicker(_tick);
    ticker.start();
    _loadScores();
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
    if (game.isGameOver && !scoreRecorded) {
      scoreRecorded = true;
      _saveScore();
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> _loadScores() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      bestScore = preferences.getInt('flappy_best_score') ?? 0;
      topScores = (preferences.getStringList('flappy_top_scores') ?? const [])
          .map(int.parse)
          .toList();
    });
  }

  Future<void> _saveScore() async {
    final preferences = await SharedPreferences.getInstance();
    final scores = [...topScores, game.score]..sort((a, b) => b.compareTo(a));
    topScores = scores.take(10).toList(growable: false);
    bestScore = topScores.first;
    await preferences.setInt('flappy_best_score', bestScore);
    await preferences.setStringList(
      'flappy_top_scores',
      topScores.map((score) => score.toString()).toList(),
    );
    if (mounted) setState(() {});
  }

  void _start() {
    setState(game.start);
  }

  void _restart() {
    scoreRecorded = false;
    setState(game.reset);
  }

  void _flap() {
    setState(game.flap);
  }

  void _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.arrowUp ||
        event.logicalKey == LogicalKeyboardKey.keyW) {
      if (!game.hasStarted) {
        _start();
      } else {
        _flap();
      }
    }
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focusNode = FocusNode();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2E8),
      appBar: AppBar(
        title: const Text('Skybound'),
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
                '${game.score}  Best $bestScore',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: KeyboardListener(
        focusNode: focusNode,
        onKeyEvent: _handleKey,
        autofocus: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: game.hasStarted ? _flap : _start,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return CustomPaint(
                painter: FlappyBoardPainter(game: game),
                child: Center(
                  child: game.isGameOver
                      ? _gameOverOverlay()
                      : game.isPaused
                      ? _overlay('Paused', 'Resume', () {
                          setState(game.togglePause);
                        })
                      : !game.hasStarted
                      ? _overlay('Ready?', 'Start', _start)
                      : null,
                ),
              );
            },
          ),
        ),
      ),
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
            'Run complete',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17202A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Score ${game.score}  •  Best $bestScore',
            style: const TextStyle(color: Color(0xFF17202A)),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF356B64),
            ),
            onPressed: _restart,
            child: const Text('Fly again'),
          ),
        ],
      ),
    );
  }
}

class FlappyBoardPainter extends CustomPainter {
  const FlappyBoardPainter({required this.game});

  final FlappyGameState game;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()..color = const Color(0xFF9EC7BE);
    canvas.drawRect(Offset.zero & size, sky);

    final cloud = Paint()..color = const Color(0xFFF7F2E8);
    for (var i = 0; i < 5; i++) {
      final x = (i * size.width * 0.29 - 20) % (size.width + 100);
      canvas.drawCircle(Offset(x, 55 + (i % 2) * 90), 18, cloud);
    }

    final pipePaint = Paint()..color = const Color(0xFF356B64);
    for (final pipe in game.pipes) {
      final x = pipe.x * size.width;
      final gapTop = pipe.gapTop * size.height;
      final gapBottom = (pipe.gapTop + pipe.gapSize) * size.height;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, size.width * 0.10, gapTop),
          const Radius.circular(8),
        ),
        pipePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x,
            gapBottom,
            size.width * 0.10,
            size.height - gapBottom,
          ),
          const Radius.circular(8),
        ),
        pipePaint,
      );
    }

    final bird = Paint()..color = const Color(0xFFD2B36B);
    canvas.drawCircle(
      Offset(size.width * 0.22, game.birdY * size.height),
      16,
      bird,
    );
  }

  @override
  bool shouldRepaint(FlappyBoardPainter oldDelegate) => true;
}
