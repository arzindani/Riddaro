import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../ranking_service.dart';
import '../../achievements/achievement_service.dart';
import '../widgets/game_star_rating.dart';

enum GridsetDifficulty { easy, medium, hard, expert }

extension GridsetDifficultyDetails on GridsetDifficulty {
  String get label => switch (this) {
    GridsetDifficulty.easy => 'Easy',
    GridsetDifficulty.medium => 'Medium',
    GridsetDifficulty.hard => 'Hard',
    GridsetDifficulty.expert => 'Expert',
  };

  int get size => switch (this) {
    GridsetDifficulty.easy => 5,
    GridsetDifficulty.medium => 7,
    GridsetDifficulty.hard => 10,
    GridsetDifficulty.expert => 15,
  };

  int get baseScore => switch (this) {
    GridsetDifficulty.easy => 500,
    GridsetDifficulty.medium => 1000,
    GridsetDifficulty.hard => 2000,
    GridsetDifficulty.expert => 3500,
  };

  int get parSeconds => switch (this) {
    GridsetDifficulty.easy => 180,
    GridsetDifficulty.medium => 420,
    GridsetDifficulty.hard => 780,
    GridsetDifficulty.expert => 1500,
  };
}

enum GridsetVariant { blackAndWhite, colored }

class GridsetClue {
  const GridsetClue(this.length, this.color);

  final int length;
  final int color;
}

class GridsetPuzzle {
  const GridsetPuzzle({
    required this.size,
    required this.solution,
    required this.rowClues,
    required this.columnClues,
  });

  final int size;
  final List<int> solution;
  final List<List<GridsetClue>> rowClues;
  final List<List<GridsetClue>> columnClues;

  List<int> generatePuzzle(
    DateTime date,
    GridsetDifficulty difficulty,
    GridsetVariant variant,
  ) {
    return solution;
  }
}

class GridsetPictureReveal extends StatelessWidget {
  const GridsetPictureReveal({
    super.key,
    required this.puzzle,
    required this.variant,
  });

  final GridsetPuzzle puzzle;
  final GridsetVariant variant;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2A17202A),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: CustomPaint(painter: _GridsetPicturePainter(puzzle, variant)),
        ),
      ),
    );
  }
}

class _GridsetPicturePainter extends CustomPainter {
  _GridsetPicturePainter(this.puzzle, this.variant);

  final GridsetPuzzle puzzle;
  final GridsetVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF7F2E8),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.68, size.width, size.height * 0.32),
      Paint()..color = const Color(0xFFA5C9A1),
    );

    final cellWidth = size.width / puzzle.size;
    final cellHeight = size.height / puzzle.size;
    const palette = [
      Color(0xFFE45756),
      Color(0xFFF4A261),
      Color(0xFF2A9D8F),
      Color(0xFF6C63FF),
    ];

    for (var row = 0; row < puzzle.size; row++) {
      for (var column = 0; column < puzzle.size; column++) {
        final value = puzzle.solution[row * puzzle.size + column];
        if (value == 0) continue;
        final rect = Rect.fromLTWH(
          column * cellWidth + 1,
          row * cellHeight + 1,
          cellWidth - 2,
          cellHeight - 2,
        );
        final color = variant == GridsetVariant.colored
            ? palette[(value - 1) % palette.length]
            : const Color(0xFF17202A);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(cellWidth * 0.18)),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridsetPicturePainter oldDelegate) =>
      oldDelegate.puzzle != puzzle || oldDelegate.variant != variant;
}

int _seedFor(String value) {
  var hash = 2166136261;
  for (final byte in utf8.encode(value)) {
    hash ^= byte;
    hash = (hash * 16777619) & 0xffffffff;
  }
  return hash;
}

class _SeededRandom {
  _SeededRandom(this.seed);

  int seed;

  int nextInt(int max) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return seed % max;
  }

  double nextDouble() => nextInt(1000000) / 1000000;
}

void _applyRecognizablePicture(
  int size,
  List<int> solution,
  GridsetVariant variant,
) {
  if (size == 5) {
    const pattern = ['01110', '11111', '11111', '01110', '00100'];
    for (var row = 0; row < size; row++) {
      for (var column = 0; column < size; column++) {
        if (pattern[row][column] == '1') {
          solution[row * size + column] = variant == GridsetVariant.colored
              ? (row < 2 ? 1 : 2)
              : 1;
        }
      }
    }
  } else if (size == 7) {
    const pattern = [
      '0011100',
      '0111110',
      '1111111',
      '1101011',
      '1111111',
      '1101011',
      '1111111',
    ];
    for (var row = 0; row < size; row++) {
      for (var column = 0; column < size; column++) {
        if (pattern[row][column] == '1') {
          solution[row * size + column] = variant == GridsetVariant.colored
              ? (row < 3 ? 1 : 3)
              : 1;
        }
      }
    }
  }
}

List<List<GridsetClue>> _makeClues(
  int size,
  List<int> solution,
  bool byRows,
  bool colored,
) {
  final result = <List<GridsetClue>>[];
  for (var line = 0; line < size; line++) {
    final values = <int>[];
    for (var offset = 0; offset < size; offset++) {
      values.add(
        byRows
            ? solution[line * size + offset]
            : solution[offset * size + line],
      );
    }

    final clues = <GridsetClue>[];
    var run = 0;
    var runColor = 0;
    for (final value in [...values, 0]) {
      if (value != 0) {
        if (run > 0 && colored && value != runColor) {
          clues.add(GridsetClue(run, runColor));
          run = 0;
        }
        run++;
        runColor = value;
      } else if (run > 0) {
        clues.add(GridsetClue(run, runColor));
        run = 0;
        runColor = 0;
      }
    }
    if (clues.isEmpty) clues.add(const GridsetClue(0, 0));
    result.add(clues);
  }
  return result;
}

List<GridsetClue> _makeLineClues(List<int> values, bool colored) {
  final clues = <GridsetClue>[];
  var run = 0;
  var runColor = 0;
  for (final value in [...values, 0]) {
    if (value != 0) {
      if (run > 0 && colored && value != runColor) {
        clues.add(GridsetClue(run, runColor));
        run = 0;
      }
      run++;
      runColor = value;
    } else if (run > 0) {
      clues.add(GridsetClue(run, runColor));
      run = 0;
      runColor = 0;
    }
  }
  if (clues.isEmpty) clues.add(const GridsetClue(0, 0));
  return clues;
}

bool _lineMatchesShape(List<int> values, List<GridsetClue> clues) {
  var runs = <int>[];
  var run = 0;
  for (final value in [...values, 0]) {
    if (value != 0) {
      run++;
    } else if (run > 0) {
      runs.add(run);
      run = 0;
    }
  }
  if (runs.length != clues.length) return false;
  for (var index = 0; index < runs.length; index++) {
    if (runs[index] != clues[index].length) return false;
  }
  return true;
}

bool gridsetPuzzleHasUniqueShape(GridsetPuzzle puzzle) {
  final size = puzzle.size;
  final rowCandidates = <List<int>>[];
  final columnCandidates = <List<int>>[];

  for (var row = 0; row < size; row++) {
    final candidates = <int>[];
    for (var mask = 0; mask < (1 << size); mask++) {
      final values = List.generate(size, (column) => ((mask >> column) & 1));
      if (_lineMatchesShape(values, puzzle.rowClues[row])) {
        candidates.add(mask);
      }
    }
    rowCandidates.add(candidates);
  }
  for (var column = 0; column < size; column++) {
    final candidates = <int>[];
    for (var mask = 0; mask < (1 << size); mask++) {
      final values = List.generate(size, (row) => ((mask >> row) & 1));
      if (_lineMatchesShape(values, puzzle.columnClues[column])) {
        candidates.add(mask);
      }
    }
    columnCandidates.add(candidates);
  }

  var solutions = 0;
  final board = List<int>.filled(size, 0);
  void search(int row) {
    if (solutions >= 2) return;
    if (row == size) {
      solutions++;
      return;
    }
    for (final mask in rowCandidates[row]) {
      board[row] = mask;
      var prefixValid = true;
      for (var column = 0; column < size && prefixValid; column++) {
        final prefixBit = (mask >> column) & 1;
        var candidateExists = false;
        for (final columnMask in columnCandidates[column]) {
          var matchesPrefix = true;
          for (var previousRow = 0; previousRow < row; previousRow++) {
            if (((columnMask >> previousRow) & 1) !=
                ((board[previousRow] >> column) & 1)) {
              matchesPrefix = false;
              break;
            }
          }
          if (matchesPrefix && ((columnMask >> row) & 1) == prefixBit) {
            candidateExists = true;
            break;
          }
        }
        if (!candidateExists) prefixValid = false;
      }
      if (prefixValid) search(row + 1);
    }
  }

  search(0);
  return solutions == 1;
}

GridsetPuzzle generateGridsetPuzzle({
  required DateTime date,
  required GridsetDifficulty difficulty,
  required GridsetVariant variant,
}) {
  final size = difficulty.size;
  final dateKey =
      '${date.toUtc().year}-${date.toUtc().month.toString().padLeft(2, '0')}-${date.toUtc().day.toString().padLeft(2, '0')}';
  GridsetPuzzle? fallback;

  for (var attempt = 0; attempt < 8; attempt++) {
    final random = _SeededRandom(
      _seedFor(
        'gridset|$dateKey|${difficulty.name}|${variant.name}|revision-$attempt',
      ),
    );
    final solution = List<int>.filled(size * size, 0);
    final density = switch (difficulty) {
      GridsetDifficulty.easy => 0.42,
      GridsetDifficulty.medium => 0.46,
      GridsetDifficulty.hard => 0.50,
      GridsetDifficulty.expert => 0.53,
    };

    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        if (solution[y * size + x] != 0) continue;
        final mirrorY = size - 1 - y;
        final mirrorX = size - 1 - x;
        final centerBias =
            1 -
            ((x - (size - 1) / 2).abs() + (y - (size - 1) / 2).abs()) /
                (size * 1.25);
        final filled =
            random.nextDouble() < (density + centerBias.clamp(-0.12, 0.12));
        final value = filled
            ? (variant == GridsetVariant.colored ? 1 + random.nextInt(4) : 1)
            : 0;
        solution[y * size + x] = value;
        if (random.nextInt(100) < 65) {
          solution[mirrorY * size + mirrorX] = value;
        }
        if (random.nextInt(100) < 30) {
          solution[y * size + mirrorX] = value;
        }
      }
    }

    _applyRecognizablePicture(size, solution, variant);

    final center = size ~/ 2;
    if (solution[center * size + center] == 0) {
      solution[center * size + center] = 1;
    }

    final rowClues = _makeClues(
      size,
      solution,
      true,
      variant == GridsetVariant.colored,
    );
    final columnClues = _makeClues(
      size,
      solution,
      false,
      variant == GridsetVariant.colored,
    );
    final puzzle = GridsetPuzzle(
      size: size,
      solution: solution,
      rowClues: rowClues,
      columnClues: columnClues,
    );
    fallback ??= puzzle;
    if (variant == GridsetVariant.blackAndWhite &&
        gridsetPuzzleHasUniqueShape(puzzle)) {
      return puzzle;
    }
    if (variant == GridsetVariant.colored) return puzzle;
  }

  return fallback!;
}

class GridsetGamePage extends StatefulWidget {
  const GridsetGamePage({
    super.key,
    this.initialDifficulty = GridsetDifficulty.medium,
    this.initialArchiveMode = false,
    this.initialDailyMode = true,
    this.initialDate,
  });

  final GridsetDifficulty initialDifficulty;
  final bool initialArchiveMode;
  final bool initialDailyMode;
  final DateTime? initialDate;

  @override
  State<GridsetGamePage> createState() => _GridsetGamePageState();
}

class _GridsetGamePageState extends State<GridsetGamePage> {
  late final FocusNode _boardFocusNode;
  GridsetDifficulty difficulty = GridsetDifficulty.medium;
  GridsetVariant variant = GridsetVariant.blackAndWhite;
  bool dailyMode = true;
  DateTime selectedDate = DateTime.now().toUtc();
  late GridsetPuzzle puzzle;
  late List<int> player;
  int selectedColor = 1;
  bool markMode = false;
  bool paused = false;
  bool completed = false;
  bool gaveUp = false;
  int elapsedSeconds = 0;
  int hintsUsed = 0;
  int wrongChecks = 0;
  int bestScore = 0;
  int focusedIndex = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    _boardFocusNode = FocusNode();
    difficulty = widget.initialDifficulty;
    dailyMode = widget.initialArchiveMode ? false : widget.initialDailyMode;
    final date = widget.initialDate?.toUtc();
    selectedDate = date == null
        ? DateTime.utc(
            DateTime.now().toUtc().year,
            DateTime.now().toUtc().month,
            DateTime.now().toUtc().day,
          )
        : DateTime.utc(date.year, date.month, date.day);
    _newPuzzle();
    _loadBestScore();
  }

  @override
  void dispose() {
    timer?.cancel();
    _boardFocusNode.dispose();
    super.dispose();
  }

  String get _boardKey =>
      'gridset_${dailyMode ? 'daily' : 'archive'}_${selectedDate.toIso8601String().substring(0, 10)}_${difficulty.name}_${variant.name}';

  Future<void> _loadBestScore() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      bestScore =
          preferences.getInt(
            'gridset_best_${difficulty.name}_${variant.name}',
          ) ??
          0;
    });
  }

  Future<void> _loadProgress() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_boardKey);
    if (encoded == null || !mounted) return;
    try {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      setState(() {
        player = (data['player'] as List<dynamic>)
            .map((value) => value as int)
            .toList();
        elapsedSeconds = data['elapsedSeconds'] as int? ?? 0;
        hintsUsed = data['hintsUsed'] as int? ?? 0;
        wrongChecks = data['wrongChecks'] as int? ?? 0;
        completed = data['completed'] as bool? ?? false;
      });
      if (completed) timer?.cancel();
    } catch (_) {}
  }

  Future<void> _saveProgress() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _boardKey,
      jsonEncode({
        'player': player,
        'elapsedSeconds': elapsedSeconds,
        'hintsUsed': hintsUsed,
        'wrongChecks': wrongChecks,
        'completed': completed,
      }),
    );
  }

  void _newPuzzle() {
    timer?.cancel();
    puzzle = generateGridsetPuzzle(
      date: selectedDate,
      difficulty: difficulty,
      variant: variant,
    );
    player = List<int>.filled(puzzle.size * puzzle.size, 0);
    elapsedSeconds = 0;
    hintsUsed = 0;
    wrongChecks = 0;
    paused = false;
    completed = false;
    gaveUp = false;
    markMode = false;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!paused && !completed && !gaveUp && mounted) {
        setState(() {
          elapsedSeconds++;
        });
        if (elapsedSeconds % 5 == 0) _saveProgress();
      }
    });
    _loadProgress();
  }

  int get _hintPenalty => switch (difficulty) {
    GridsetDifficulty.easy => 30,
    GridsetDifficulty.medium => 60,
    GridsetDifficulty.hard => 90,
    GridsetDifficulty.expert => 120,
  };

  int get finalScore {
    final timeBonus = max(0, difficulty.parSeconds - elapsedSeconds);
    return max(
      0,
      difficulty.baseScore +
          timeBonus -
          hintsUsed * _hintPenalty -
          wrongChecks * 50,
    );
  }

  int get stars {
    if (gaveUp) return 0;
    if (!completed) return 0;
    if (elapsedSeconds <= difficulty.parSeconds && hintsUsed == 0) return 3;
    if (elapsedSeconds <= difficulty.parSeconds * 1.5 || hintsUsed <= 1) {
      return 2;
    }
    return 1;
  }

  String get _elapsedText {
    final minutes = elapsedSeconds ~/ 60;
    final seconds = elapsedSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _changeDifficulty(GridsetDifficulty next) {
    setState(() {
      difficulty = next;
    });
    _newPuzzle();
    _loadBestScore();
  }

  void _changeVariant(GridsetVariant next) {
    setState(() {
      variant = next;
    });
    _newPuzzle();
    _loadBestScore();
  }

  void _cycleCell(int index) {
    if (paused || completed || gaveUp) return;
    setState(() {
      if (markMode) {
        player[index] = player[index] == -1 ? 0 : -1;
      } else {
        if (variant == GridsetVariant.blackAndWhite) {
          player[index] = player[index] == 1 ? 0 : 1;
        } else {
          if (player[index] == selectedColor) {
            player[index] = 0;
          } else {
            player[index] = selectedColor;
          }
        }
      }
    });
    _saveProgress();
  }

  void _toggleMark(int index) {
    if (paused || completed || gaveUp) return;
    setState(() {
      player[index] = player[index] == -1 ? 0 : -1;
    });
    _saveProgress();
  }

  bool _rowComplete(int row) {
    final line = player
        .sublist(row * puzzle.size, (row + 1) * puzzle.size)
        .map((value) => value > 0 ? value : 0)
        .toList();
    final clues = _makeLineClues(line, variant == GridsetVariant.colored);
    return clues.length == puzzle.rowClues[row].length &&
        clues.asMap().entries.every(
          (entry) =>
              entry.value.length == puzzle.rowClues[row][entry.key].length &&
              (variant == GridsetVariant.blackAndWhite ||
                  entry.value.color == puzzle.rowClues[row][entry.key].color),
        );
  }

  bool _columnComplete(int column) {
    final line = <int>[
      for (var row = 0; row < puzzle.size; row++)
        player[row * puzzle.size + column] > 0
            ? player[row * puzzle.size + column]
            : 0,
    ];
    final clues = _makeLineClues(line, variant == GridsetVariant.colored);
    return clues.length == puzzle.columnClues[column].length &&
        clues.asMap().entries.every(
          (entry) =>
              entry.value.length ==
                  puzzle.columnClues[column][entry.key].length &&
              (variant == GridsetVariant.blackAndWhite ||
                  entry.value.color ==
                      puzzle.columnClues[column][entry.key].color),
        );
  }

  void _checkPuzzle() {
    if (paused || completed || gaveUp) return;
    final solved = player.asMap().entries.every(
      (entry) => entry.value == puzzle.solution[entry.key],
    );
    if (solved) {
      setState(() => completed = true);
      timer?.cancel();
      _saveScore();
      _submitGlobalScore();
      _saveProgress();
      _showCompletion();
      return;
    }
    setState(() => wrongChecks++);
    if (!MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.mediumImpact();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Not complete yet. Check your clues and try again.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _saveScore() async {
    final preferences = await SharedPreferences.getInstance();
    final key = 'gridset_best_${difficulty.name}_${variant.name}';
    if (finalScore > bestScore) {
      await preferences.setInt(key, finalScore);
      if (mounted) setState(() => bestScore = finalScore);
    }
  }

  Future<void> _submitGlobalScore() async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || finalScore <= 0) return;
    await RankingService.submitScore(
      game: 'gridset',
      difficulty: difficulty.name,
      score: finalScore,
      dailyKey:
          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
    );
    final preferences = await SharedPreferences.getInstance();
    var completed = 0;
    for (final key in preferences.getKeys()) {
      if (!key.startsWith('gridset_')) continue;
      final value = preferences.getString(key);
      if (value == null) continue;
      try {
        final data = jsonDecode(value) as Map<String, dynamic>;
        if (data['completed'] == true) completed++;
      } catch (_) {}
    }
    await AchievementProgress(
      snakeRuns: preferences.getInt('snake_runs_played') ?? 0,
      snakeBest:
          preferences.getInt('snake_best_score_hard') ??
          preferences.getInt('snake_best_score_medium') ??
          preferences.getInt('snake_best_score_easy') ??
          0,
      gridsetCompleted: completed > 0 ? completed : 1,
    ).persist();
  }

  void _useHint() {
    if (paused || completed || gaveUp || hintsUsed >= 3) return;
    final candidates = <int>[];
    for (var index = 0; index < player.length; index++) {
      if (player[index] != puzzle.solution[index]) candidates.add(index);
    }
    if (candidates.isEmpty) {
      _checkPuzzle();
      return;
    }
    candidates.shuffle(Random(elapsedSeconds + hintsUsed));
    setState(() {
      final index = candidates.first;
      player[index] = puzzle.solution[index];
      hintsUsed++;
    });
    if (!MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.selectionClick();
    }
    _saveProgress();
  }

  void _showCompletion() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        backgroundColor: const Color(0xFFF7F2E8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Picture complete',
                  style: TextStyle(
                    color: Color(0xFF17202A),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_elapsedText  •  $finalScore points',
                  style: const TextStyle(
                    color: Color(0xFF60706E),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                GridsetPictureReveal(puzzle: puzzle, variant: variant),
                const SizedBox(height: 12),
                GameStarRating(stars: stars, trailing: '$hintsUsed hints'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Review board'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _newPuzzle();
                        },
                        child: const Text('New board'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.keyX) {
      setState(() => markMode = !markMode);
      return;
    }
    if (key == LogicalKeyboardKey.keyH) {
      _useHint();
      return;
    }
    var next = focusedIndex;
    if (key == LogicalKeyboardKey.arrowLeft) {
      next = focusedIndex % puzzle.size == 0 ? focusedIndex : focusedIndex - 1;
    } else if (key == LogicalKeyboardKey.arrowRight) {
      next = (focusedIndex + 1) % puzzle.size == 0
          ? focusedIndex
          : focusedIndex + 1;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      next = focusedIndex >= puzzle.size
          ? focusedIndex - puzzle.size
          : focusedIndex;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      next = focusedIndex + puzzle.size < player.length
          ? focusedIndex + puzzle.size
          : focusedIndex;
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space) {
      _cycleCell(focusedIndex);
      return;
    } else {
      return;
    }
    setState(() => focusedIndex = next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = const [
      Color(0xFF17202A),
      Color(0xFFE45756),
      Color(0xFF2A9D8F),
      Color(0xFFF4A261),
      Color(0xFF6C63FF),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF17202A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Gridset'),
        actions: [
          IconButton(
            tooltip: paused ? 'Resume' : 'Pause',
            onPressed: () => setState(() => paused = !paused),
            icon: Icon(paused ? Icons.play_arrow : Icons.pause),
          ),
        ],
      ),
      body: KeyboardListener(
        autofocus: true,
        focusNode: _boardFocusNode,
        onKeyEvent: _handleKey,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 700;
              final controls = Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE3DDD2)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Black & white'),
                          selected: variant == GridsetVariant.blackAndWhite,
                          onSelected: (_) =>
                              _changeVariant(GridsetVariant.blackAndWhite),
                        ),
                        ChoiceChip(
                          label: const Text('Colored'),
                          selected: variant == GridsetVariant.colored,
                          onSelected: (_) =>
                              _changeVariant(GridsetVariant.colored),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: GridsetDifficulty.values
                          .map(
                            (item) => ChoiceChip(
                              label: Text(item.label),
                              selected: difficulty == item,
                              onSelected: (_) => _changeDifficulty(item),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Keyboard: Arrows move  •  Space/Enter fills  •  X marks  •  H hints',
                      style: TextStyle(color: Color(0xFF65767A), fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: [
                        ChoiceChip(
                          label: const Text('Daily'),
                          selected: dailyMode,
                          onSelected: (_) {
                            setState(() {
                              dailyMode = true;
                              selectedDate = DateTime.utc(
                                DateTime.now().toUtc().year,
                                DateTime.now().toUtc().month,
                                DateTime.now().toUtc().day,
                              );
                            });
                            _newPuzzle();
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Archive'),
                          selected: !dailyMode,
                          onSelected: (_) => setState(() => dailyMode = false),
                        ),
                      ],
                    ),
                    if (!dailyMode) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Previous day',
                            onPressed: () {
                              setState(() {
                                selectedDate = selectedDate.subtract(
                                  const Duration(days: 1),
                                );
                              });
                              _newPuzzle();
                            },
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Next day',
                            onPressed:
                                selectedDate.isBefore(
                                  DateTime.now().toUtc().subtract(
                                    const Duration(days: 1),
                                  ),
                                )
                                ? () {
                                    setState(() {
                                      selectedDate = selectedDate.add(
                                        const Duration(days: 1),
                                      );
                                    });
                                    _newPuzzle();
                                  }
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('$_elapsedText  •  $finalScore pts'),
                        ),
                        Text('Best $bestScore'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _useHint,
                          icon: const Icon(Icons.lightbulb_outline),
                          label: Text('Hint (${3 - hintsUsed})'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => setState(() => markMode = !markMode),
                          icon: Icon(
                            markMode ? Icons.close : Icons.close_outlined,
                          ),
                          label: Text(markMode ? 'Marking' : 'Mark X'),
                        ),
                        FilledButton(
                          onPressed: _checkPuzzle,
                          child: const Text('Check'),
                        ),
                      ],
                    ),
                    if (variant == GridsetVariant.colored) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: List.generate(4, (index) {
                          final color = index + 1;
                          return GestureDetector(
                            onTap: () => setState(() => selectedColor = color),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: palette[color],
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedColor == color
                                      ? Colors.black
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ],
                ),
              );

              final board = AspectRatio(
                aspectRatio: 1,
                child: _GridsetBoard(
                  puzzle: puzzle,
                  player: player,
                  variant: variant,
                  markMode: markMode,
                  focusedIndex: focusedIndex,
                  completed: completed,
                  rowComplete: _rowComplete,
                  columnComplete: _columnComplete,
                  onTap: _cycleCell,
                  onLongPress: _toggleMark,
                  palette: palette,
                  obscured: paused,
                ),
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: compact
                    ? Column(
                        children: [controls, const SizedBox(height: 16), board],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 260, child: controls),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 720,
                                ),
                                child: board,
                              ),
                            ),
                          ),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GridsetBoard extends StatelessWidget {
  const _GridsetBoard({
    required this.puzzle,
    required this.player,
    required this.variant,
    required this.markMode,
    required this.focusedIndex,
    required this.completed,
    required this.rowComplete,
    required this.columnComplete,
    required this.onTap,
    required this.onLongPress,
    required this.palette,
    required this.obscured,
  });

  final GridsetPuzzle puzzle;
  final List<int> player;
  final GridsetVariant variant;
  final bool markMode;
  final int focusedIndex;
  final bool completed;
  final bool Function(int) rowComplete;
  final bool Function(int) columnComplete;
  final void Function(int) onTap;
  final void Function(int) onLongPress;
  final List<Color> palette;
  final bool obscured;

  @override
  Widget build(BuildContext context) {
    if (completed) {
      return GridsetPictureReveal(puzzle: puzzle, variant: variant);
    }
    final clueWidth = puzzle.size >= 15 ? 46.0 : 38.0;
    final topHeight = puzzle.size >= 15 ? 56.0 : 52.0;
    return Column(
      children: [
        SizedBox(
          height: topHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: clueWidth),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(puzzle.size, (column) {
                    final complete = columnComplete(column);
                    return Expanded(
                      child: Container(
                        alignment: Alignment.bottomCenter,
                        padding: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: complete
                              ? const Color(0x3345A6A1)
                              : Colors.transparent,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: puzzle.columnClues[column]
                              .map(
                                (clue) => Text(
                                  clue.length == 0 ? '0' : '${clue.length}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: variant == GridsetVariant.colored
                                        ? palette[clue.color]
                                        : const Color(0xFF17202A),
                                    fontSize: puzzle.size >= 15 ? 8 : 11,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: clueWidth,
                child: Column(
                  children: List.generate(puzzle.size, (row) {
                    final complete = rowComplete(row);
                    return Expanded(
                      child: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: complete
                              ? const Color(0x3345A6A1)
                              : Colors.transparent,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 2,
                          children: puzzle.rowClues[row]
                              .map(
                                (clue) => Text(
                                  clue.length == 0 ? '0' : '${clue.length}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: variant == GridsetVariant.colored
                                        ? palette[clue.color]
                                        : const Color(0xFF17202A),
                                    fontSize: puzzle.size >= 15 ? 8 : 11,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: puzzle.size,
                      ),
                      itemCount: player.length,
                      itemBuilder: (context, index) {
                        final value = player[index];
                        Color? fill;
                        if (value > 0) {
                          fill = variant == GridsetVariant.colored
                              ? palette[value]
                              : const Color(0xFF17202A);
                        }
                        final row = index ~/ puzzle.size;
                        final column = index % puzzle.size;
                        final state = value == -1
                            ? 'marked'
                            : value > 0
                            ? 'filled'
                            : 'empty';
                        return Semantics(
                          button: true,
                          label: 'Row ${row + 1}, column ${column + 1}, $state',
                          onTap: () => onTap(index),
                          onLongPress: () => onLongPress(index),
                          child: GestureDetector(
                            onTap: () => onTap(index),
                            onLongPress: () => onLongPress(index),
                            child: Container(
                              margin: const EdgeInsets.all(0.8),
                              decoration: BoxDecoration(
                                color: fill ?? const Color(0xFFFDFBF6),
                                borderRadius: BorderRadius.circular(
                                  puzzle.size >= 15 ? 2 : 4,
                                ),
                                border: Border.all(
                                  color: index == focusedIndex
                                      ? const Color(0xFF6C63FF)
                                      : const Color(0xFF9AABAA),
                                  width: index == focusedIndex ? 2 : 0.7,
                                ),
                              ),
                              child: value == -1
                                  ? const Center(
                                      child: Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Color(0xFF73817F),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                    if (obscured)
                      Container(
                        color: const Color(0xFF17202A).withValues(alpha: 0.92),
                        alignment: Alignment.center,
                        child: const Text(
                          'Paused',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
