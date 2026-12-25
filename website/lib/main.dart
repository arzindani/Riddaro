import 'package:flutter/material.dart';

void main() => runApp(const RiddaroWebsite());

class RiddaroWebsite extends StatelessWidget {
  const RiddaroWebsite({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riddaro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F2E8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF356B64),
          surface: const Color(0xFFF7F2E8),
        ),
      ),
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 20 : 48,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      _BrandMark(),
                      SizedBox(width: 12),
                      Text(
                        'RIDDARO',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 64 : 110),
                  Text(
                    'Small games.\nBright ideas.',
                    style: TextStyle(
                      color: const Color(0xFF17202A),
                      fontSize: compact ? 54 : 88,
                      height: 0.95,
                      fontWeight: FontWeight.w800,
                      letterSpacing: compact ? -3 : -5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SizedBox(
                    width: 540,
                    child: Text(
                      'A calm collection of word, logic, and number games made for a few satisfying minutes each day.',
                      style: TextStyle(
                        color: Color(0xFF4E5956),
                        fontSize: 20,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 34),
                  FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF17202A),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(190, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Coming soon',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  SizedBox(height: compact ? 64 : 100),
                  const Text(
                    'Riddaro is made by Gilded Axis.',
                    style: TextStyle(
                      color: Color(0xFF69716F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF356B64),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.extension_rounded, color: Colors.white),
    );
  }
}
