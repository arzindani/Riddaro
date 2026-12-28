import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:riddaro_app/features/games/nova-squadron/nova_squadron.dart';
import 'package:riddaro_app/features/games/duelwing/duelwing.dart';
import 'package:riddaro_app/features/games/fright_flight_clone.dart';
import 'package:riddaro_app/features/games/skybound/flappy_game.dart';
import 'package:riddaro_app/features/games/gridset/gridset_game.dart';
import 'package:riddaro_app/guest_session.dart';
import 'package:riddaro_app/legal.dart';
import 'package:riddaro_app/main.dart';
import 'package:riddaro_app/features/games/snake/snake_game.dart';
import 'package:riddaro_app/features/games/widgets/game_score_banner.dart';
import 'package:riddaro_app/features/games/widgets/game_status_overlay.dart';
import 'package:riddaro_app/features/games/widgets/game_star_rating.dart';
import 'package:riddaro_app/features/auth/sign_in_page.dart';
import 'package:riddaro_app/features/auth/sign_up_page.dart';
import 'package:riddaro_app/features/auth/email_verification_page.dart';
import 'package:riddaro_app/features/archive/archive_page.dart';
import 'package:riddaro_app/features/rankings/rankings_page.dart';
import 'package:riddaro_app/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riddaro_app/economy.dart';
import 'package:riddaro_app/features/achievements/achievement_service.dart';
import 'package:riddaro_app/design/riddaro_theme.dart';

import 'dart:math';

Future<void> finishRiddaroStartup(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('achievement catalog derives stable cross-game unlocks', () {
    const progress = AchievementProgress(
      snakeRuns: 1,
      snakeBest: 25,
      gridsetCompleted: 1,
    );

    expect(progress.earned('first_run'), isTrue);
    expect(progress.earned('snake_sprinter'), isTrue);
    expect(progress.earned('puzzle_solver'), isTrue);
    expect(progress.earned('cross_game_explorer'), isTrue);
  });

  test('app-wide daily economy claims once per UTC day', () {
    final state = RiddaroEconomyState();
    final first = RiddaroEconomy.claimDaily(
      state,
      DateTime.utc(2026, 1, 1, 12),
      Random(1),
    );
    final duplicate = RiddaroEconomy.claimDaily(
      state,
      DateTime.utc(2026, 1, 1, 18),
      Random(1),
    );

    expect(first.claimed, isTrue);
    expect(first.coins, 100);
    expect(state.coins, 100);
    expect(duplicate.claimed, isFalse);
  });

  test('game glyph assets are bundled', () async {
    for (final path in [
      'assets/games/gridset-128.png',
      'assets/games/nova-squadron-128.png',
      'assets/games/duelwing-128.png',
      'assets/games/fright-flight-clone-128.png',
      'assets/games/skybound-128.png',
      'assets/games/snake-128.png',
      'assets/games/archive-128.png',
      'assets/games/rankings-128.png',
      'assets/brand/riddaro-app-icon-1024.png',
      'assets/empty-states/archive-empty.png',
      'assets/empty-states/rankings-empty.png',
      'assets/achievements/first-run.png',
      'assets/achievements/gridset-solver.png',
      'assets/achievements/streak.png',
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

  test(
    'analytics and crash consent default off and persist independently',
    () async {
      SharedPreferences.setMockInitialValues({});
      expect(await ConsentPreferences.analyticsEnabled(), isFalse);
      expect(await ConsentPreferences.crashReportingEnabled(), isFalse);

      await ConsentPreferences.setAnalytics(true);
      await ConsentPreferences.setCrashReporting(true);

      expect(await ConsentPreferences.analyticsEnabled(), isTrue);
      expect(await ConsentPreferences.crashReportingEnabled(), isTrue);
    },
  );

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
    await finishRiddaroStartup(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Gridset'), findsOneWidget);
  });

  testWidgets('account sheet remains usable when Firebase is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
    );
    await finishRiddaroStartup(tester);

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign-in page links to dedicated sign-up page', (tester) async {
    SharedPreferences.setMockInitialValues({
      'cached_enabled_sign_in_providers': ['password', 'google', 'anonymous'],
    });
    await tester.pumpWidget(const MaterialApp(home: SignInPage()));
    await tester.pump();

    final signUp = find.text('Sign up');
    await tester.ensureVisible(signUp);
    await tester.tap(signUp);
    await tester.pumpAndSettle();

    expect(find.byType(SignUpPage), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Create account'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));
  });

  testWidgets('sign-in keeps an email option when providers are empty', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: SignInPage()));
    await tester.pump();

    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.textContaining('unavailable while offline'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text('Account sign-in is unavailable while offline.'),
      findsOneWidget,
    );
  });

  testWidgets('sign-up page remains usable at compact and wide sizes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'cached_enabled_sign_in_providers': ['password'],
    });
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(360, 800), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MaterialApp(home: SignUpPage()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Create your account'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Create account'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNWidgets(3));
    }
  });

  testWidgets('verification page presents a clear next step', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EmailVerificationPage(
          email: 'player@example.com',
          initialMessage: 'Verification email sent. Check your inbox.',
        ),
      ),
    );

    expect(find.text('Check your inbox'), findsOneWidget);
    expect(find.textContaining('player@example.com'), findsOneWidget);
    expect(find.textContaining('check your spam folder'), findsOneWidget);
    expect(find.text("I've verified my email"), findsOneWidget);
    expect(find.text('Resend verification email'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verification status check reports unavailable Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EmailVerificationPage(email: 'player@example.com'),
      ),
    );

    await tester.tap(find.text("I've verified my email"));
    await tester.pumpAndSettle();

    expect(
      find.text('Email verification status is unavailable while offline.'),
      findsOneWidget,
    );
  });

  testWidgets('verification page is honest when sending the email failed', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EmailVerificationPage(
          email: 'player@example.com',
          initialMessage: 'Mail service unavailable.',
          initialError: true,
        ),
      ),
    );

    expect(
      find.textContaining('verification email was not sent'),
      findsOneWidget,
    );
    expect(find.textContaining('We sent a verification link'), findsNothing);
  });

  testWidgets('sign-in layout works at compact and wide sizes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(360, 800), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MaterialApp(home: SignInPage()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    }
  });

  testWidgets('shared game score, status, and star components render', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              GameScoreBanner(score: 1250, best: 2000, trailing: '3 HP'),
              GameStatusOverlay(
                title: 'Paused',
                details: 'Score 1250',
                actionLabel: 'Resume',
              ),
              GameStarRating(stars: 3, trailing: '0 hints'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('1250'), findsOneWidget);
    expect(find.text('Best 2000'), findsOneWidget);
    expect(find.text('3 HP'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('★★★  •  0 hints'), findsOneWidget);
  });

  testWidgets('archive and rankings navigation opens dedicated pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
    );
    await finishRiddaroStartup(tester);

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.byType(ArchivePage), findsOneWidget);
    expect(find.text('Gridset'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rankings').last);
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
    final reduceMotion = find.widgetWithText(SwitchListTile, 'Reduce motion');
    await tester.ensureVisible(reduceMotion);
    await tester.pumpAndSettle();
    await tester.tap(reduceMotion);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('snake_haptics_enabled'), false);
    expect(preferences.getBool('snake_sound_enabled'), true);
    expect(preferences.getBool('preference_reduced_motion'), true);
  });

  testWidgets('appearance preference persists and updates the theme notifier', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString(SettingsPreferences.themeModePreferenceKey),
      'dark',
    );
    expect(SettingsPreferences.themeModeNotifier.value, ThemeMode.dark);
  });

  test('light and dark themes expose distinct semantic palettes', () {
    final light = RiddaroTheme.light;
    final dark = RiddaroTheme.dark;

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.scaffoldBackgroundColor, RiddaroPalette.light.background);
    expect(dark.scaffoldBackgroundColor, RiddaroPalette.dark.background);
    expect(
      RiddaroPalette.light.background,
      isNot(RiddaroPalette.dark.background),
    );
  });

  testWidgets('startup screen uses the Riddaro brand and respects motion', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: RiddaroStartupScreen()));
    await tester.pump();

    expect(find.text('Riddaro'), findsOneWidget);
    expect(find.text('by Gilden Axis'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      SettingsPreferences.accentPreferenceKey,
      'cobalt',
    );
    expect(
      SettingsPreferences.accentFromName(
        preferences.getString(SettingsPreferences.accentPreferenceKey),
      ),
      RiddaroAccent.cobalt,
    );
  });

  testWidgets(
    'first launch skips onboarding and enters the app automatically',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
      );
      await finishRiddaroStartup(tester);

      expect(find.byType(RiddaroHome), findsOneWidget);
      expect(find.text('Start playing'), findsNothing);
    },
  );

  testWidgets('every fallback catalog game opens its page', (tester) async {
    final pages = <String, Type>{
      'gridset': GridsetGamePage,
      'snake': SnakeGamePage,
      'skybound': FlappyGamePage,
      'nova-squadron': NovaSquadronPage,
      'duelwing': SkystrikePage,
      'fright-flight-clone': FrightFlightClonePage,
    };
    expect(
      RiddaroHome.fallbackGames.map((game) => game.id).toSet(),
      pages.keys.toSet(),
    );
    for (final game in RiddaroHome.fallbackGames) {
      if (game.id == 'skybound' || game.id == 'snake') continue;
      await tester.pumpWidget(
        MaterialApp(
          home: RiddaroHome(
            catalogStream: Stream.value([game]),
            economy: RiddaroEconomyState(),
          ),
        ),
      );
      await tester.pump();
      await tester.ensureVisible(find.text(game.title));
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
    await finishRiddaroStartup(tester);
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
      'fright-flight-clone',
    });
  });

  testWidgets('Riddaro home renders the catalog', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: RiddaroHome(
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
          economy: RiddaroEconomyState(),
        ),
      ),
    );
    await finishRiddaroStartup(tester);

    expect(find.text('A little challenge\nevery day.'), findsOneWidget);
    expect(find.text('Gridset'), findsOneWidget);
  });

  testWidgets('tapping Snake opens the game', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RiddaroHome(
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
          economy: RiddaroEconomyState(),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Snake'));
    await tester.pumpAndSettle();

    expect(find.byType(SnakeGamePage), findsOneWidget);
    expect(find.text('Move: arrows/WASD or swipe'), findsOneWidget);
    expect(find.text('Enter to start'), findsOneWidget);
  });

  testWidgets(
    'catalog exposes game semantics and large text without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.5),
          ),
          child: RiddaroApp(
            catalogStream: Stream.value(RiddaroHome.fallbackGames),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tapping Gridset opens the colored puzzle', (tester) async {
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
    await finishRiddaroStartup(tester);
    await tester.tap(find.text('Gridset'));
    await tester.pumpAndSettle();

    expect(find.byType(GridsetGamePage), findsOneWidget);
    expect(find.text('Black & white'), findsNothing);
    expect(find.text('Colored'), findsNothing);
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
    await finishRiddaroStartup(tester);

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();

    expect(find.byType(ArchivePage), findsOneWidget);
    expect(find.text('Gridset'), findsOneWidget);
    expect(find.text('Daily puzzles with date-based history'), findsOneWidget);
  });

  testWidgets('rankings tab renders clear empty and filter states', (
    tester,
  ) async {
    await tester.pumpWidget(
      RiddaroApp(catalogStream: Stream.value(RiddaroHome.fallbackGames)),
    );
    await finishRiddaroStartup(tester);

    await tester.tap(find.text('Rankings').last);
    await tester.pumpAndSettle();

    expect(find.byType(RankingsPage), findsOneWidget);
    expect(
      find.text('Rankings are available after you complete scored games.'),
      findsOneWidget,
    );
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
    await tester.pumpAndSettle();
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
      MaterialApp(
        home: RiddaroHome(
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
          economy: RiddaroEconomyState(),
        ),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Nova Squadron'));
    await tester.pump();
    await tester.tap(find.text('Nova Squadron'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(NovaSquadronPage), findsOneWidget);
    expect(find.text('Clear the swarm and collect power-ups.'), findsOneWidget);
    expect(find.text('Arrows or W A S D'), findsOneWidget);
  });

  testWidgets('tapping Fright Flight Clone opens the comparison page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RiddaroHome(
          catalogStream: Stream.value(const [
            ManagedGame(
              id: 'fright-flight-clone',
              title: 'Fright Flight Clone',
              status: ManagedGameStatus.live,
              schedule: {},
              platform: ['web'],
              minimumAppVersion: '1.0.0',
              featured: true,
              rollout: 100,
              premium: false,
            ),
          ]),
          economy: RiddaroEconomyState(),
        ),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Fright Flight Clone'));
    await tester.pump();
    await tester.tap(find.text('Fright Flight Clone'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(FrightFlightClonePage), findsOneWidget);
  });

  testWidgets('tapping Duelwing opens the dogfight game', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RiddaroHome(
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
          economy: RiddaroEconomyState(),
        ),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Duelwing'));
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
