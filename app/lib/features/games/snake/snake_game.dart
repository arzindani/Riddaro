import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../guest_session.dart';

enum SnakeDirection { up, down, left, right }

enum SnakeDifficulty { easy, medium, hard }

extension SnakeDifficultyDetails on SnakeDifficulty {
  String get label => switch (this) {
    SnakeDifficulty.easy => 'Easy',
    SnakeDifficulty.medium => 'Medium',
    SnakeDifficulty.hard => 'Hard',
  };

  Duration get tick => switch (this) {
    SnakeDifficulty.easy => const Duration(milliseconds: 220),
    SnakeDifficulty.medium => const Duration(milliseconds: 170),
    SnakeDifficulty.hard => const Duration(milliseconds: 110),
  };
}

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
  Random _random;

  late List<SnakePoint> snake;
  late SnakePoint food;
  SnakeDirection direction = SnakeDirection.right;
  SnakeDirection? queuedDirection;
  bool isPaused = false;
  bool hasStarted = false;
  bool isGameOver = false;
  int score = 0;
  bool wrapWalls = true;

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
    hasStarted = false;
    isGameOver = false;
    score = 0;
    _placeFood();
  }

  void setDirection(SnakeDirection next) {
    if (isOpposite(direction, next)) return;
    queuedDirection = next;
  }

  void step() {
    if (!hasStarted || isPaused || isGameOver) return;
    if (queuedDirection != null) {
      direction = queuedDirection!;
      queuedDirection = null;
    }

    final head = snake.last;
    final rawNext = switch (direction) {
      SnakeDirection.up => SnakePoint(head.x, head.y - 1),
      SnakeDirection.down => SnakePoint(head.x, head.y + 1),
      SnakeDirection.left => SnakePoint(head.x - 1, head.y),
      SnakeDirection.right => SnakePoint(head.x + 1, head.y),
    };
    if (!wrapWalls &&
        (rawNext.x < 0 ||
            rawNext.y < 0 ||
            rawNext.x >= boardSize ||
            rawNext.y >= boardSize)) {
      isGameOver = true;
      return;
    }
    final next = SnakePoint(
      (rawNext.x + boardSize) % boardSize,
      (rawNext.y + boardSize) % boardSize,
    );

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

  void start() {
    if (!isGameOver) {
      hasStarted = true;
      isPaused = false;
    }
  }

  void useSeed(int seed) {
    _random = Random(seed);
    _placeFood();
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
  SnakeDifficulty difficulty = SnakeDifficulty.medium;
  int bestScore = 0;
  List<int> topScores = [];
  bool gameOverRecorded = false;
  bool hapticsEnabled = true;
  bool soundEnabled = false;
  bool dailyChallenge = false;
  int runsPlayed = 0;
  int bestStreak = 0;
  int currentStreak = 0;
  List<Map<String, dynamic>> globalScores = [];

  @override
  void initState() {
    super.initState();
    game = SnakeGameState(boardSize: boardSize);
    _loadBestScore();
    _startTimer();
  }

  Future<void> _loadBestScore() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      bestScore = preferences.getInt(_bestScoreKey) ?? 0;
      hapticsEnabled =
          preferences.getBool('snake_haptics_enabled') ??
          preferences.getBool('preference_haptics') ??
          true;
      soundEnabled =
          preferences.getBool('snake_sound_enabled') ??
          preferences.getBool('preference_sound') ??
          false;
      runsPlayed = preferences.getInt('snake_runs_played') ?? 0;
      bestStreak = preferences.getInt('snake_best_streak') ?? 0;
      topScores =
          (jsonDecode(preferences.getString(_topScoresKey) ?? '[]')
                  as List<dynamic>)
              .map((value) => value as int)
              .toList();
    });
  }

  void _startTimer() {
    timer?.cancel();
    timer = Timer.periodic(difficulty.tick, (_) {
      if (!mounted) return;
      final previousScore = game.score;
      setState(game.step);
      if (game.score > previousScore) {
        if (hapticsEnabled) HapticFeedback.selectionClick();
        if (soundEnabled) SystemSound.play(SystemSoundType.click);
      }
      if (game.isGameOver && !gameOverRecorded) {
        gameOverRecorded = true;
        _saveBestScore();
      }
    });
  }

  String get _bestScoreKey => 'snake_best_score_${difficulty.name}';
  String get _topScoresKey => 'snake_top_scores_${difficulty.name}';

  Future<void> _saveBestScore() async {
    final preferences = await SharedPreferences.getInstance();
    final scores = [...topScores, game.score]..sort((a, b) => b.compareTo(a));
    topScores = scores.take(10).toList(growable: false);
    bestScore = topScores.first;
    runsPlayed++;
    if (game.score > 0) {
      currentStreak++;
      if (currentStreak > bestStreak) bestStreak = currentStreak;
    } else {
      currentStreak = 0;
    }
    await preferences.setInt(_bestScoreKey, bestScore);
    await preferences.setString(_topScoresKey, jsonEncode(topScores));
    await preferences.setInt('snake_runs_played', runsPlayed);
    await preferences.setInt('snake_best_streak', bestStreak);
    await _submitGlobalScore();
    if (hapticsEnabled) {
      await HapticFeedback.heavyImpact();
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _submitGlobalScore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || game.score <= 0) return;
    await FirebaseFirestore.instance
        .collection('leaderboards')
        .doc('snake')
        .collection(difficulty.name)
        .doc('scores')
        .collection('entries')
        .doc(user.uid)
        .set({
          'uid': user.uid,
          'score': game.score,
          'difficulty': difficulty.name,
          'dailyKey': dailyChallenge
              ? '${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}'
              : null,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  Future<List<Map<String, dynamic>>> _loadGlobalScores() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('leaderboards')
        .doc('snake')
        .collection(difficulty.name)
        .doc('scores')
        .collection('entries')
        .orderBy('score', descending: true)
        .limit(10)
        .get();
    return snapshot.docs.map((document) => document.data()).toList();
  }

  void _chooseDifficulty(SnakeDifficulty next) {
    if (game.hasStarted) return;
    setState(() {
      difficulty = next;
      bestScore = 0;
      topScores = [];
      gameOverRecorded = false;
      game.wrapWalls = next != SnakeDifficulty.hard;
      game.reset();
      game.wrapWalls = next != SnakeDifficulty.hard;
    });
    _loadBestScore();
    _startTimer();
  }

  void _startGame() {
    if (dailyChallenge) {
      final now = DateTime.now();
      final seed = now.year * 10000 + now.month * 100 + now.day;
      game.useSeed(seed);
    }
    setState(game.start);
  }

  void _restart() {
    gameOverRecorded = false;
    setState(game.reset);
  }

  Future<void> _toggleHaptics(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('snake_haptics_enabled', value);
    await preferences.setBool('preference_haptics', value);
    await GuestSession.instance.savePreference('haptics', value);
    setState(() => hapticsEnabled = value);
  }

  Future<void> _toggleSound(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('snake_sound_enabled', value);
    await preferences.setBool('preference_sound', value);
    await GuestSession.instance.savePreference('sound', value);
    setState(() => soundEnabled = value);
  }

  void _toggleDailyChallenge(bool value) {
    if (game.hasStarted) return;
    setState(() => dailyChallenge = value);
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
    if (!game.hasStarted && event.logicalKey == LogicalKeyboardKey.enter) {
      _startGame();
      return;
    }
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

  Future<void> _showLocalLeaderboard() async {
    final global = await _loadGlobalScores();
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFF7F2E8),
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${difficulty.label} • Local top 10',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17202A),
                  ),
                ),
                const SizedBox(height: 12),
                if (topScores.isEmpty)
                  const Text('Complete a run to set a local score.')
                else
                  ...topScores.asMap().entries.map(
                    (entry) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: entry.key == 0
                            ? const Color(0xFFD2B36B)
                            : const Color(0xFF6D9F96),
                        foregroundColor: const Color(0xFF17202A),
                        child: Text('${entry.key + 1}'),
                      ),
                      title: Text(
                        '${entry.value}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                const Text(
                  'Global top 10',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17220A),
                  ),
                ),
                const SizedBox(height: 8),
                if (global.isEmpty)
                  const Text('No global scores yet.')
                else
                  ...global.asMap().entries.map(
                    (entry) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${entry.key + 1}'),
                      title: Text('${entry.value['score']}'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2E8),
      appBar: AppBar(
        title: const Text('Snake'),
        backgroundColor: const Color(0xFFF7F2E8),
        foregroundColor: const Color(0xFF17202A),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Snake settings',
            icon: const Icon(Icons.tune_rounded),
            onSelected: (value) {
              if (value == 'haptics') {
                _toggleHaptics(!hapticsEnabled);
              } else if (value == 'sound') {
                _toggleSound(!soundEnabled);
              } else if (value == 'daily') {
                _toggleDailyChallenge(!dailyChallenge);
              }
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: 'haptics',
                checked: hapticsEnabled,
                child: const Text('Haptic feedback'),
              ),
              CheckedPopupMenuItem(
                value: 'sound',
                checked: soundEnabled,
                child: const Text('Sound effects'),
              ),
              CheckedPopupMenuItem(
                value: 'daily',
                checked: dailyChallenge,
                child: const Text('Daily challenge'),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Local top 10',
            onPressed: _showLocalLeaderboard,
            icon: const Icon(Icons.emoji_events_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${game.score}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  Text('Best $bestScore', style: const TextStyle(fontSize: 11)),
                ],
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
                constraints.maxHeight - 188,
              );
              return Column(
                children: [
                  const SizedBox(height: 12),
                  Text(
                    difficulty.label,
                    style: const TextStyle(
                      color: Color(0xFF356B64),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints.tightFor(
                        width: boardExtent,
                        height: boardExtent,
                      ),
                      child: GestureDetector(
                        onPanStart: (details) =>
                            dragStart = details.localPosition,
                        onPanUpdate: (details) {
                          final start = dragStart;
                          if (start == null) return;
                          final delta = details.localPosition - start;
                          if (delta.distance < 18) return;
                          if (delta.dx.abs() > delta.dy.abs()) {
                            handleDirection(
                              delta.dx > 0
                                  ? SnakeDirection.right
                                  : SnakeDirection.left,
                            );
                          } else {
                            handleDirection(
                              delta.dy > 0
                                  ? SnakeDirection.down
                                  : SnakeDirection.up,
                            );
                          }
                          dragStart = details.localPosition;
                        },
                        child: CustomPaint(
                          painter: SnakeBoardPainter(game: game),
                          child: _buildBoardOverlay(context),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _buildControls(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBoardOverlay(BuildContext context) {
    if (game.isGameOver) {
      return Center(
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
                  color: Color(0xFF17202A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Score: ${game.score}  •  Best: $bestScore\nRuns: $runsPlayed  •  Streak: $bestStreak',
                style: const TextStyle(color: Color(0xFF17202A)),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF356B64),
                ),
                onPressed: _restart,
                child: const Text('Play again'),
              ),
            ],
          ),
        ),
      );
    }

    if (game.isPaused) {
      return _buildOverlayCard(
        title: 'Paused',
        actionLabel: 'Resume',
        onAction: () => setState(game.togglePause),
      );
    }

    if (!game.hasStarted) {
      return _buildOverlayCard(
        title: 'Ready?',
        actionLabel: 'Start',
        onAction: _startGame,
        difficultySelector: true,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildOverlayCard({
    required String title,
    required String actionLabel,
    required VoidCallback onAction,
    bool difficultySelector = false,
  }) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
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
            if (difficultySelector) ...[
              const SizedBox(height: 12),
              SegmentedButton<SnakeDifficulty>(
                segments: SnakeDifficulty.values
                    .map(
                      (value) =>
                          ButtonSegment(value: value, label: Text(value.label)),
                    )
                    .toList(),
                selected: {difficulty},
                onSelectionChanged: (values) => _chooseDifficulty(values.first),
              ),
              const SizedBox(height: 14),
              const Text(
                'Move: arrows/WASD or swipe',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 4),
              const Text(
                'Enter to start',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF356B64),
              ),
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    Widget directionButton(IconData icon, SnakeDirection direction) {
      return IconButton.filled(
        iconSize: 28,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF356B64),
          foregroundColor: Colors.white,
        ),
        onPressed: () => handleDirection(direction),
        icon: Icon(icon),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 160,
              height: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 0,
                    child: directionButton(
                      Icons.keyboard_arrow_up_rounded,
                      SnakeDirection.up,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    child: directionButton(
                      Icons.keyboard_arrow_down_rounded,
                      SnakeDirection.down,
                    ),
                  ),
                  Positioned(
                    left: 18,
                    child: directionButton(
                      Icons.keyboard_arrow_left_rounded,
                      SnakeDirection.left,
                    ),
                  ),
                  Positioned(
                    right: 18,
                    child: directionButton(
                      Icons.keyboard_arrow_right_rounded,
                      SnakeDirection.right,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD18A70),
                foregroundColor: const Color(0xFF17202A),
              ),
              onPressed: game.hasStarted
                  ? () => setState(game.togglePause)
                  : null,
              icon: Icon(
                game.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              ),
              label: Text(game.isPaused ? 'Resume' : 'Pause'),
            ),
          ],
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
    final background = Paint()..color = const Color(0xFF356B64);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)),
      background,
    );

    final grid = Paint()
      ..color = const Color(0xFF6D9F96)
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
