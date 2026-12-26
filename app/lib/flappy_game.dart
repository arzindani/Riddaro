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

  static const double topBoundary = 0.08;
  static const double bottomBoundary = 0.92;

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

    if (birdY < topBoundary || birdY > bottomBoundary) {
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
        if (birdY < pipe.gapTop - 0.035 ||
            birdY > pipe.gapTop + pipe.gapSize + 0.035) {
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
  final FocusNode focusNode = FocusNode();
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
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF17202A),
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SkyboundMark(size: 28),
            SizedBox(width: 8),
            Text('Skybound'),
          ],
        ),
        backgroundColor: const Color(0xFF17202A),
        foregroundColor: Colors.white,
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
                      ? _startScreen()
                      : null,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _startScreen() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(22),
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
              'SKYBOUND',
              style: TextStyle(
                fontSize: 30,
                height: 1,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                color: Color(0xFF17202A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Thread the glider through every opening.',
              style: TextStyle(color: Color(0xFF425B63)),
            ),
            const SizedBox(height: 18),
            const _InstructionRow(
              icon: Icons.touch_app_rounded,
              title: 'Tap',
              detail: 'Lift the glider',
            ),
            const SizedBox(height: 8),
            const _InstructionRow(
              icon: Icons.space_bar_rounded,
              title: 'Space / W / Up',
              detail: 'Lift from a keyboard',
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF356B64),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _start,
                icon: const Icon(Icons.flight_takeoff_rounded),
                label: const Text('Start flight'),
              ),
            ),
          ],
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

class SkyboundMark extends StatelessWidget {
  const SkyboundMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: SkyboundMarkPainter()),
    );
  }
}

class SkyboundMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = const Color(0xFFF7F2E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.10
      ..strokeCap = StrokeCap.round;
    final accent = Paint()..color = const Color(0xFFD2B36B);

    canvas.drawArc(
      Rect.fromLTWH(
        size.width * 0.10,
        size.height * 0.18,
        size.width * 0.80,
        size.height * 0.64,
      ),
      -2.75,
      2.25,
      false,
      ink,
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.30),
      size.width * 0.10,
      accent,
    );
    final wing = Path()
      ..moveTo(size.width * 0.42, size.height * 0.54)
      ..lineTo(size.width * 0.74, size.height * 0.68)
      ..lineTo(size.width * 0.42, size.height * 0.76)
      ..close();
    canvas.drawPath(wing, Paint()..color = const Color(0xFFF7F2E8));
  }

  @override
  bool shouldRepaint(SkyboundMarkPainter oldDelegate) => false;
}

class _InstructionRow extends StatelessWidget {
  const _InstructionRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE3ECE7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF356B64)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(
                detail,
                style: const TextStyle(color: Color(0xFF65767A), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FlappyBoardPainter extends CustomPainter {
  const FlappyBoardPainter({required this.game});

  final FlappyGameState game;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF78A9A5), Color(0xFFBFD9CD), Color(0xFFE8DDC0)],
          stops: [0.0, 0.72, 1.0],
        ).createShader(Offset.zero & size),
    );

    for (var i = 0; i < 18; i++) {
      final x = (i * 97.0) % size.width;
      final y = 35 + (i * 53) % (size.height * 0.62);
      canvas.drawCircle(
        Offset(x, y),
        i.isEven ? 1.2 : 0.8,
        Paint()..color = const Color(0x66F7F2E8),
      );
    }

    final cloud = Paint()..color = const Color(0xDDF7F2E8);
    for (var i = 0; i < 5; i++) {
      final x = (i * size.width * 0.29 - 20) % (size.width + 100);
      final y = 70.0 + (i % 3) * 72.0;
      canvas.drawCircle(Offset(x, y), 18, cloud);
      canvas.drawCircle(Offset(x - 14, y + 7), 12, cloud);
      canvas.drawCircle(Offset(x + 16, y + 8), 14, cloud);
    }

    final topBoundary = FlappyGameState.topBoundary * size.height;
    final bottomBoundary = FlappyGameState.bottomBoundary * size.height;
    canvas.drawLine(
      Offset(0, topBoundary),
      Offset(size.width, topBoundary),
      Paint()
        ..color = const Color(0x55F7F2E8)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(0, bottomBoundary),
      Offset(size.width, bottomBoundary),
      Paint()
        ..color = const Color(0x55F7F2E8)
        ..strokeWidth = 1,
    );

    final pipePaint = Paint()..color = const Color(0xFF356B64);
    final pipeEdge = Paint()..color = const Color(0xFF5F8F85);
    final pipeShade = Paint()..color = const Color(0xFF1E5353);
    for (final pipe in game.pipes) {
      final x = pipe.x * size.width;
      final gapTop = pipe.gapTop * size.height;
      final gapBottom = (pipe.gapTop + pipe.gapSize) * size.height;
      final width = size.width * 0.10;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, topBoundary, width, gapTop - topBoundary),
          const Radius.circular(10),
        ),
        pipePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 5, gapTop - 18, width + 10, 18),
          const Radius.circular(6),
        ),
        pipeEdge,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, gapBottom, width, bottomBoundary - gapBottom),
          const Radius.circular(10),
        ),
        pipePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 5, gapBottom, width + 10, 18),
          const Radius.circular(6),
        ),
        pipeEdge,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          x + width * 0.68,
          topBoundary,
          width * 0.32,
          gapTop - topBoundary,
        ),
        pipeShade,
      );
      canvas.drawRect(
        Rect.fromLTWH(
          x + width * 0.68,
          gapBottom + 18,
          width * 0.32,
          bottomBoundary - gapBottom - 18,
        ),
        pipeShade,
      );
    }

    final bird = Offset(size.width * 0.22, game.birdY * size.height);
    final glider = Path()
      ..moveTo(bird.dx + 19, bird.dy)
      ..quadraticBezierTo(bird.dx + 3, bird.dy - 16, bird.dx - 18, bird.dy - 6)
      ..lineTo(bird.dx - 8, bird.dy)
      ..quadraticBezierTo(
        bird.dx - 20,
        bird.dy + 12,
        bird.dx - 26,
        bird.dy + 16,
      )
      ..quadraticBezierTo(bird.dx - 2, bird.dy + 14, bird.dx + 19, bird.dy);
    canvas.drawShadow(glider, const Color(0x55000000), 5, true);
    canvas.drawPath(glider, Paint()..color = const Color(0xFFF2C95C));
    canvas.drawCircle(bird, 4, Paint()..color = const Color(0xFFF7F2E8));
  }

  @override
  bool shouldRepaint(FlappyBoardPainter oldDelegate) => true;
}
