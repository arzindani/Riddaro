import 'package:riddaro_app/main.dart';
import 'package:riddaro_app/aerial_dogfight.dart';
import 'package:riddaro_app/flappy_game.dart';
import 'package:riddaro_app/snake_game.dart';
import 'package:riddaro_app/gridset_game.dart';
import 'package:riddaro_app/legal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('privacy and terms documents open', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LegalDocumentPage(document: LegalDocument.privacy),
      ),
    );
    await tester.pump();
    expect(find.text('Privacy Policy'), findsOneWidget);
  });

  test('Gridset generates deterministic boards and clues', () {
    final date = DateTime.utc(2026, 12, 26);
    final first = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.blackAndWhite,
    );
    final second = generateGridsetPuzzle(
      date: date,
      difficulty: GridsetDifficulty.medium,
      variant: GridsetVariant.blackAndWhite,
    );

    expect(first.solution, second.solution);
    expect(first.rowClues.length, 7);
    expect(first.columnClues.length, 7);
  });

  test('Gridset colored clues preserve colored runs', () {
    final puzzle = generateGridsetPuzzle(
      date: DateTime.utc(2026, 12, 26),
      difficulty: GridsetDifficulty.easy,
      variant: GridsetVariant.colored,
    );

    expect(puzzle.solution.length, 25);
    expect(puzzle.rowClues.length, 5);
    expect(puzzle.rowClues.expand((clues) => clues).isNotEmpty, isTrue);
  });

  test('aerial game waits for explicit start', () {
    final game = AerialGameState();
    game.reset();
    game.step(0.016);
    expect(game.enemies, isEmpty);
    game.start();
    game.move(0.1, -0.1);
    expect(game.player.x, greaterThan(0.5));
  });

  test('flappy game waits for explicit start', () {
    final game = FlappyGameState();
    game.reset();
    final initialY = game.birdY;
    game.step(0.016);
    expect(game.birdY, initialY);
    game.start();
    game.flap();
    game.step(0.016);
    expect(game.birdY, lessThan(initialY));
  });

  test('snake game waits for an explicit start', () {
    final game = SnakeGameState(boardSize: 10);

    expect(game.hasStarted, isFalse);
    game.step();
    expect(game.snake.last, const SnakePoint(5, 5));

    game.start();
    game.step();
    expect(game.snake.last, isNot(const SnakePoint(5, 5)));
  });

  test('snake state grows and scores after eating', () {
    final game = SnakeGameState(boardSize: 10);
    game.food = const SnakePoint(6, 5);
    final initialLength = game.snake.length;
    game.start();

    game.step();

    expect(game.snake.length, initialLength + 1);
    expect(game.score, 100);
  });

  test('snake state detects a body collision as game over', () {
    final game = SnakeGameState(boardSize: 4);
    game.snake = const [
      SnakePoint(1, 1),
      SnakePoint(1, 2),
      SnakePoint(2, 2),
      SnakePoint(2, 1),
    ];
    game.direction = SnakeDirection.right;
    game.queuedDirection = SnakeDirection.down;
    game.start();

    game.step();

    expect(game.isGameOver, isTrue);
  });

  test('hard mode stops at walls instead of wrapping', () {
    final game = SnakeGameState(boardSize: 4);
    game.start();
    game.wrapWalls = false;
    game.snake = const [SnakePoint(3, 1), SnakePoint(2, 1), SnakePoint(1, 1)];
    game.direction = SnakeDirection.right;
    game.step();

    expect(game.isGameOver, isTrue);
  });

  test('hard mode remains no-wrap after reset', () {
    final game = SnakeGameState(boardSize: 4);
    game.wrapWalls = false;
    game.isGameOver = true;

    game.reset();

    expect(game.wrapWalls, isFalse);

    game.start();
    game.snake = const [SnakePoint(3, 1), SnakePoint(2, 1), SnakePoint(1, 1)];
    game.direction = SnakeDirection.right;
    game.step();

    expect(game.isGameOver, isTrue);
  });

  test('easy and medium wrapping remains enabled after reset', () {
    final game = SnakeGameState(boardSize: 4);
    game.wrapWalls = true;
    game.isGameOver = true;

    game.reset();

    expect(game.wrapWalls, isTrue);
  });

  test('managed catalog supports every lifecycle status', () {
    const statuses = [
      'draft',
      'internal',
      'beta',
      'scheduled',
      'live',
      'paused',
      'archived',
    ];

    for (final status in statuses) {
      final game = ManagedGame.fromMap('test', {
        'title': 'Test',
        'status': status,
        'schedule': {},
        'platform': ['web'],
        'minimumAppVersion': '1.0.0',
        'featured': false,
        'rollout': 100,
        'premium': false,
      });
      expect(game.status.name, status);
    }
  });

  testWidgets('Riddaro home renders the catalog', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      RiddaroApp(
        catalogStream: Stream.value(const [
          ManagedGame(
            id: 'gridset',
            title: 'Gridset',
            status: ManagedGameStatus.live,
            schedule: {},
            platform: ['android', 'ios', 'web'],
            minimumAppVersion: '1.0.0',
            featured: true,
            rollout: 100,
            premium: false,
          ),
          ManagedGame(
            id: 'letterline',
            title: 'Letterline',
            status: ManagedGameStatus.live,
            schedule: {},
            platform: ['android', 'ios', 'web'],
            minimumAppVersion: '1.0.0',
            featured: false,
            rollout: 100,
            premium: false,
          ),
          ManagedGame(
            id: 'switchback',
            title: 'Switchback',
            status: ManagedGameStatus.live,
            schedule: {},
            platform: ['android', 'ios', 'web'],
            minimumAppVersion: '1.0.0',
            featured: false,
            rollout: 100,
            premium: false,
          ),
        ]),
      ),
    );
    await tester.pump();
    expect(find.text('A little challenge\nevery day.'), findsOneWidget);
    expect(find.text('Gridset'), findsOneWidget);
    expect(find.text('Letterline'), findsOneWidget);
    expect(find.text('Switchback'), findsOneWidget);
  });

  testWidgets('tapping Snake opens the game', (tester) async {
    await tester.pumpWidget(
      RiddaroApp(
        catalogStream: Stream.value(const [
          ManagedGame(
            id: 'snake',
            title: 'Snake',
            status: ManagedGameStatus.live,
            schedule: {},
            platform: ['web'],
            minimumAppVersion: '1.0.0',
            featured: true,
            rollout: 100,
            premium: false,
          ),
        ]),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Snake'));
    await tester.pumpAndSettle();

    expect(find.byType(SnakeGamePage), findsOneWidget);
  });

  testWidgets('tapping Gridset opens both variants', (tester) async {
    await tester.pumpWidget(
      RiddaroApp(
        catalogStream: Stream.value(const [
          ManagedGame(
            id: 'gridset',
            title: 'Gridset',
            status: ManagedGameStatus.live,
            schedule: {},
            platform: ['web'],
            minimumAppVersion: '1.0.0',
            featured: true,
            rollout: 100,
            premium: false,
          ),
        ]),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Gridset'));
    await tester.pumpAndSettle();

    expect(find.byType(GridsetGamePage), findsOneWidget);
    expect(find.text('Black & white'), findsOneWidget);
    expect(find.text('Colored'), findsOneWidget);
  });
}
