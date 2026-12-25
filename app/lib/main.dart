import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const RiddaroApp());
}

class RiddaroApp extends StatelessWidget {
  const RiddaroApp({super.key});

  @override
  Widget build(BuildContext context) {
    const paper = Color(0xFFF7F2E8);

    return MaterialApp(
      title: 'Riddaro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF356B64),
          surface: paper,
        ),
      ),
      home: const RiddaroHome(),
    );
  }
}

class RiddaroHome extends StatelessWidget {
  const RiddaroHome({super.key});

  static const games = [
    (
      title: 'Gridset',
      description: 'Shape the board. Find the pattern.',
      color: Color(0xFF6D9F96),
      icon: Icons.grid_4x4_rounded,
    ),
    (
      title: 'Letterline',
      description: 'Turn letters into a bright idea.',
      color: Color(0xFFD18A70),
      icon: Icons.text_fields_rounded,
    ),
    (
      title: 'Switchback',
      description: 'Untangle the route in fewer moves.',
      color: Color(0xFFD2B36B),
      icon: Icons.route_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                compact ? 20 : 48,
                20,
                compact ? 20 : 48,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF356B64),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.extension_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'RIDDARO',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.person_outline_rounded),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                compact ? 20 : 48,
                42,
                compact ? 20 : 48,
                22,
              ),
              sliver: const SliverToBoxAdapter(
                child: Text(
                  'A little challenge\nevery day.',
                  style: TextStyle(
                    color: Color(0xFF17202A),
                    fontSize: 40,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 48),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final game = games[index];
                  return Material(
                    color: game.color,
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              game.icon,
                              size: 34,
                              color: const Color(0xFF17202A),
                            ),
                            const Spacer(),
                            Text(
                              game.title,
                              style: const TextStyle(
                                color: Color(0xFF17202A),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              game.description,
                              style: const TextStyle(color: Color(0xFF17202A)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }, childCount: games.length),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: compact ? 1 : 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: compact ? 190 : 220,
                ),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Play',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Archive',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}
