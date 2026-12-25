import 'package:riddaro_app/main.dart';
import 'package:riddaro_app/flappy_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
