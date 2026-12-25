import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum SnakeDirection { up, down, left, right }

class SnakePoint {
  const SnakePoint(this.x, this.y);

  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is SnakePoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

class SnakeGameState {
  SnakeGameState({required this.boardSize, Random? random})
    : _random = random ?? Random() {
    reset();
  }

  final int boardSize;
  final Random _random;

  late List<SnakePoint> snake;
  late SnakePoint food;
  SnakeDirection direction = SnakeDirection.right;
  SnakeDirection? queuedDirection;
  bool isPaused = false;
  bool isGameOver = false;
  int score = 0;

  void reset() {
    final center = boardSize ~/ 2;
    snake = [
      SnakePoint(center - 2, center),
      SnakePoint(center - 1, center),
      SnakePoint(center, center),
    ];
    direction = SnakeDirection.right;
    queuedDirection = null;
    isPaused = false;
    isGameOver = false;
    score = 0;
    _placeFood();
  }

  void setDirection(SnakeDirection next) {
    if (isOpposite(direction, next)) return;
    queuedDirection = next;
  }

  void step() {
    if (isPaused || isGameOver) return;
    if (queuedDirection != null) {
      direction = queuedDirection!;
      queuedDirection = null;
    }

    final head = snake.last;
    final next = switch (direction) {
      SnakeDirection.up => SnakePoint(
        head.x,
        (head.y - 1 + boardSize) % boardSize,
      ),
      SnakeDirection.down => SnakePoint(head.x, (head.y + 1) % boardSize),
      SnakeDirection.left => SnakePoint(
        (head.x - 1 + boardSize) % boardSize,
        head.y,
      ),
      SnakeDirection.right => SnakePoint((head.x + 1) % boardSize, head.y),
    };

    final willEat = next == food;
    if (snake.contains(next) && (!willEat || next != snake.first)) {
      isGameOver = true;
      return;
    }

    snake = [...snake, next];
    if (willEat) {
      score += 100;
      _placeFood();
    } else {
      snake.removeAt(0);
    }
  }

  void togglePause() {
    if (!isGameOver) isPaused = !isPaused;
  }

  void _placeFood() {
    final available = <SnakePoint>[];
    for (var y = 0; y < boardSize; y++) {
      for (var x = 0; x < boardSize; x++) {
        final point = SnakePoint(x, y);
        if (!snake.contains(point)) available.add(point);
      }
    }
    food = available[_random.nextInt(available.length)];
  }

  static bool isOpposite(SnakeDirection a, SnakeDirection b) {
    return (a == SnakeDirection.up && b == SnakeDirection.down) ||
        (a == SnakeDirection.down && b == SnakeDirection.up) ||
        (a == SnakeDirection.left && b == SnakeDirection.right) ||
        (a == SnakeDirection.right && b == SnakeDirection.left);
  }
}

class SnakeGamePage extends StatefulWidget {
  const SnakeGamePage({super.key});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

class _SnakeGamePageState extends State<SnakeGamePage> {
  static const boardSize = 20;

  late final SnakeGameState game;
  Timer? timer;
  Offset? dragStart;
  final FocusNode focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    game = SnakeGameState(boardSize: boardSize);
    timer = Timer.periodic(const Duration(milliseconds: 170), (_) {
      setState(game.step);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    focusNode.dispose();
    super.dispose();
  }

  void handleDirection(SnakeDirection direction) {
    setState(() => game.setDirection(direction));
  }

  void handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final direction = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => SnakeDirection.up,
      LogicalKeyboardKey.keyW => SnakeDirection.up,
      LogicalKeyboardKey.arrowDown => SnakeDirection.down,
      LogicalKeyboardKey.keyS => SnakeDirection.down,
      LogicalKeyboardKey.arrowLeft => SnakeDirection.left,
      LogicalKeyboardKey.keyA => SnakeDirection.left,
      LogicalKeyboardKey.arrowRight => SnakeDirection.right,
      LogicalKeyboardKey.keyD => SnakeDirection.right,
      _ => null,
    };
    if (direction != null) handleDirection(direction);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Snake'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text(
                '${game.score}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: KeyboardListener(
        focusNode: focusNode,
        onKeyEvent: handleKey,
        autofocus: true,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boardExtent = min(
                constraints.maxWidth,
                constraints.maxHeight - 120,
              );
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints.tightFor(
                    width: boardExtent,
                    height: boardExtent,
                  ),
                  child: GestureDetector(
                    onPanStart: (details) => dragStart = details.localPosition,
                    onPanEnd: (details) {
                      final start = dragStart;
                      if (start == null) return;
                      final velocity = details.velocity.pixelsPerSecond;
                      if (velocity.distanceSquared < 2500) return;
                      if (velocity.dx.abs() > velocity.dy.abs()) {
                        handleDirection(
                          velocity.dx > 0
                              ? SnakeDirection.right
                              : SnakeDirection.left,
                        );
                      } else {
                        handleDirection(
                          velocity.dy > 0
                              ? SnakeDirection.down
                              : SnakeDirection.up,
                        );
                      }
                    },
                    child: CustomPaint(
                      painter: SnakeBoardPainter(game: game),
                      child: game.isGameOver
                          ? Center(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7F2E8),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Game over',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Score: ${game.score}'),
                                    const SizedBox(height: 16),
                                    FilledButton(
                                      onPressed: () => setState(game.reset),
                                      child: const Text('Play again'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () => setState(game.togglePause),
            child: Text(game.isPaused ? 'Resume' : 'Pause'),
          ),
        ),
      ),
    );
  }
}

class SnakeBoardPainter extends CustomPainter {
  const SnakeBoardPainter({required this.game});

  final SnakeGameState game;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / game.boardSize;
    final background = Paint()..color = const Color(0xFF17202A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)),
      background,
    );

    final grid = Paint()
      ..color = const Color(0xFF24313E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    for (var i = 0; i <= game.boardSize; i++) {
      final offset = i * cell;
      canvas.drawLine(Offset(offset, 0), Offset(offset, size.height), grid);
      canvas.drawLine(Offset(0, offset), Offset(size.width, offset), grid);
    }

    final foodPaint = Paint()..color = const Color(0xFFD18A70);
    final foodRect = Rect.fromLTWH(
      game.food.x * cell + cell * 0.18,
      game.food.y * cell + cell * 0.18,
      cell * 0.64,
      cell * 0.64,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(foodRect, Radius.circular(cell * 0.2)),
      foodPaint,
    );

    final snakePaint = Paint()..color = const Color(0xFF6D9F96);
    for (final point in game.snake) {
      final rect = Rect.fromLTWH(
        point.x * cell + cell * 0.08,
        point.y * cell + cell * 0.08,
        cell * 0.84,
        cell * 0.84,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.22)),
        snakePaint,
      );
    }

    final head = game.snake.last;
    final headPaint = Paint()..color = const Color(0xFF9EC7BE);
    final headRect = Rect.fromLTWH(
      head.x * cell + cell * 0.05,
      head.y * cell + cell * 0.05,
      cell * 0.9,
      cell * 0.9,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(headRect, Radius.circular(cell * 0.26)),
      headPaint,
    );
  }

  @override
  bool shouldRepaint(SnakeBoardPainter oldDelegate) => true;
}
