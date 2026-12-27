import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:riddaro_app/nova_squadron.dart';
import 'package:riddaro_app/duelwing.dart';
import 'package:riddaro_app/flappy_game.dart';
import 'package:riddaro_app/gridset_game.dart';
import 'package:riddaro_app/guest_session.dart';
import 'package:riddaro_app/legal.dart';
import 'package:riddaro_app/main.dart';
import 'package:riddaro_app/snake_game.dart';
import 'package:riddaro_app/features/auth/sign_in_page.dart';
import 'package:riddaro_app/features/auth/sign_up_page.dart';
import 'package:riddaro_app/features/archive/archive_page.dart';
import 'package:riddaro_app/features/rankings/rankings_page.dart';
import 'package:riddaro_app/features/settings/settings_page.dart';
import 'package:riddaro_app/features/onboarding/onboarding_page.dart';
import 'package:riddaro_app/archive_rankings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
    });
  });

  test('game glyph assets are bundled', () async {
    for (final path in [
      'assets/games/gridset-128.png',
      'assets/games/nova-squadron-128.png',
      'assets/games/duelwing-128.png',
      'assets/games/skybound-128.png',
      'assets/games/snake-128.png',
      'assets/games/archive-128.png',
      'assets/games/rankings-128.png',
    ]) {
      final asset = await rootBundle.load(path);
      expect(asset.lengthInBytes, greaterThan(0), reason: path);
    }
  });

  testWidgets('privacy and terms documents open', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LegalDocumentPage(document: LegalDocument.privacy),
      ),
    );

    expect(find.text('Privacy Policy'), findsOneWidget);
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

  test('managed catalog fallback behavior remains playable', () {
    for (final game in RiddaroHome.fallbackGames) {
      expect(game.isPlayableAt(DateTime.utc(2026, 12, 26)), isTrue);
    }
  });

  test('guest session safely initializes without Firebase', () async {
    SharedPreferences.setMockInitialValues({});
    await GuestSession.instance.ensureInitialized();
    await GuestSession.instance.saveProgress('offline', {'score': 10});

    expect(await GuestSession.instance.loadProgress('offline'), {'score': 10});
  });

  testWidgets('narrow layout renders the catalog in one column', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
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

    expect(tester.takeException(), isNull);
    expect(find.text('Gridset'), findsOneWidget);
  });

  testWidgets('account sheet remains usable when Firebase is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Save your progress'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign-in page links to dedicated sign-up page', (tester) async {
    SharedPreferences.setMockInitialValues({
      'cached_enabled_sign_in_providers': ['password', 'google', 'anonymous'],
    });
    await tester.pumpWidget(const MaterialApp(home: SignInPage()));
    await tester.pump();

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.byType(SignUpPage), findsOneWidget);
    expect(find.text('Join Riddaro'), findsOneWidget);
  });

  testWidgets('archive and rankings navigation opens dedicated pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
    );
    await tester.pump();

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.byType(ArchivePage), findsOneWidget);
    await tester.tap(find.text('Gridset'));
    await tester.pumpAndSettle();
    expect(find.byType(GridsetGamePage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rankings'));
    await tester.pumpAndSettle();
    expect(find.byType(RankingsPage), findsOneWidget);
  });

  test('scheduled catalog entries use their configured window', () {
    final game = ManagedGame.fromMap('daily', {
      'title': 'Daily',
      'status': 'scheduled',
      'schedule': {
        'startsAt': '2026-12-26T00:00:00Z',
        'endsAt': '2026-12-26T23:59:59Z',
      },
      'platform': ['web'],
      'minimumAppVersion': '1.0.0',
      'featured': false,
      'rollout': 100,
      'premium': false,
    });

    expect(game.isPlayableAt(DateTime.utc(2026, 12, 26, 12)), isTrue);
    expect(game.isPlayableAt(DateTime.utc(2026, 12, 27)), isFalse);
  });

  test('local progress preferences can be saved and loaded', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = {
      'score': 100,
      'levels': [1, 2],
      'settings': {'hard': true},
    };
    await GuestSession.instance.saveProgress('snake', progress);

    expect(await GuestSession.instance.loadProgress('snake'), progress);
    expect(await GuestSession.instance.loadProgress('unknown'), isNull);
  });

  testWidgets('shared settings update game preference keys', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(SwitchListTile, 'Haptic feedback'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Sound effects'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Reduce motion'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('snake_haptics_enabled'), false);
    expect(preferences.getBool('snake_sound_enabled'), true);
    expect(preferences.getBool('preference_reduced_motion'), true);
  });

  test('onboarding completion is persisted', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(OnboardingPage.completedPreferenceKey, true);
    expect(preferences.getBool(OnboardingPage.completedPreferenceKey), true);
  });

  testWidgets('every fallback catalog game opens its page', (tester) async {
    final pages = <String, Type>{
      'gridset': GridsetGamePage,
      'snake': SnakeGamePage,
      'skybound': FlappyGamePage,
      'nova-squadron': NovaSquadronPage,
      'duelwing': SkystrikePage,
    };
    expect(
      RiddaroHome.fallbackGames.map((game) => game.id).toSet(),
      pages.keys.toSet(),
    );
    for (final game in RiddaroHome.fallbackGames) {
      await tester.pumpWidget(RiddaroApp(catalogStream: Stream.value([game])));
      await tester.pump();
      await tester.tap(find.text(game.title));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(pages[game.id]!), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('unsupported remotely seeded games are not displayed', (
    tester,
  ) async {
    final games = [
      ...RiddaroHome.fallbackGames,
      ManagedGame.fromMap('letterline', {
        'title': 'Letterline',
        'status': 'live',
      }),
      ManagedGame.fromMap('switchback', {
        'title': 'Switchback',
        'status': 'live',
      }),
    ];
    await tester.pumpWidget(RiddaroApp(catalogStream: Stream.value(games)));
    await tester.pump();
    expect(find.text('Letterline'), findsNothing);
    expect(find.text('Switchback'), findsNothing);
  });

  testWidgets('catalog merge restores Nova Squadron and Duelwing', (
    tester,
  ) async {
    const gridset = ManagedGame(
      id: 'gridset',
      title: 'Gridset',
      status: ManagedGameStatus.live,
      schedule: {},
      platform: ['web'],
      minimumAppVersion: '1.0.0',
      featured: true,
      rollout: 100,
      premium: false,
    );
    final merged = RiddaroHome.mergeCatalogWithFallback(const [gridset]);

    expect(merged.map((game) => game.id).toSet(), {
      'gridset',
      'nova-squadron',
      'duelwing',
    });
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

    expect(find.text('A little challenge\nevery day.'), findsOneWidget);
    expect(find.text('Gridset'), findsOneWidget);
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
    expect(find.text('Move: arrows/WASD or swipe'), findsOneWidget);
    expect(find.text('Enter to start'), findsOneWidget);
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
    expect(
      find.text(
        'Keyboard: Arrows move  •  Space/Enter fills  •  X marks  •  H hints',
      ),
      findsOneWidget,
    );
  });

  testWidgets('archive tab opens Gridset archive browser', (tester) async {
    await tester.pumpWidget(
      RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
    );
    await tester.pump();

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();

    expect(find.byType(ArchivePage), findsOneWidget);
    expect(
      find.text(
        'Only puzzles with repeatable historical results are archived. Action, arcade, and continuous sessions remain in Play.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Open archive'));
    await tester.pumpAndSettle();
    expect(find.byType(GridsetGamePage), findsOneWidget);
  });

  testWidgets('rankings tab renders clear empty and filter states', (
    tester,
  ) async {
    await tester.pumpWidget(
      RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
    );
    await tester.pump();

    await tester.tap(find.text('Rankings').last);
    await tester.pumpAndSettle();

    expect(find.byType(RankingsPage), findsOneWidget);
    expect(find.text('Gridset'), findsOneWidget);
    expect(find.text('Snake'), findsOneWidget);
    expect(find.text('All time'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('Gridset supports keyboard navigation and reduced motion', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const MaterialApp(home: GridsetGamePage()),
      ),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(find.bySemanticsLabel('Row 1, column 2, filled'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Row 1, column 2, filled'));
    await tester.pump();
    expect(find.bySemanticsLabel('Row 1, column 2, empty'), findsOneWidget);

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getKeys().any((key) => key.startsWith('gridset_daily_')),
      isTrue,
    );

    await tester.tap(find.text('Archive'));
    await tester.pump();
    expect(find.byTooltip('Previous day'), findsOneWidget);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('tapping Skybound opens the game', (tester) async {
    await tester.pumpWidget(
      RiddaroApp(
        catalogStream: Stream.value(const [
          ManagedGame(
            id: 'skybound',
            title: 'Skybound',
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
    await tester.tap(find.text('Skybound'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(FlappyGamePage), findsOneWidget);
    expect(find.byType(SkyboundMark), findsOneWidget);
    expect(
      find.text('Thread the glider through every opening.'),
      findsOneWidget,
    );
    expect(find.text('Start flight'), findsOneWidget);
    expect(find.text('Space / W / Up'), findsOneWidget);
  });

  testWidgets('tapping Nova Squadron opens the arcade game', (tester) async {
    await tester.pumpWidget(
      RiddaroApp(
        catalogStream: Stream.value(const [
          ManagedGame(
            id: 'nova-squadron',
            title: 'Nova Squadron',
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
    await tester.tap(find.text('Nova Squadron'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(NovaSquadronPage), findsOneWidget);
    expect(find.text('Clear the swarm and collect power-ups.'), findsOneWidget);
    expect(find.text('Arrows or W A S D'), findsOneWidget);
  });

  testWidgets('tapping Duelwing opens the dogfight game', (tester) async {
    await tester.pumpWidget(
      RiddaroApp(
        catalogStream: Stream.value(const [
          ManagedGame(
            id: 'duelwing',
            title: 'Duelwing',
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
    await tester.tap(find.text('Duelwing'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SkystrikePage), findsOneWidget);
    expect(find.byType(DuelwingMark), findsOneWidget);
    expect(
      find.text(
        'Dogfight left to right. Intercept enemy aces and clear each round.',
      ),
      findsOneWidget,
    );
    expect(find.text('Arrows or W A S D'), findsOneWidget);
  });
}
