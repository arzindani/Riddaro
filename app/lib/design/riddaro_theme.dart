import 'package:material_ui/material_ui.dart';

class RiddaroColors {
  static const ink = Color(0xFF17202A);
  static const muted = Color(0xFF60706E);
  static const paper = Color(0xFFF7F2E8);
  static const surface = Color(0xFFFFFCF5);
  static const teal = Color(0xFF356B64);
  static const tealDark = Color(0xFF1F4C47);
  static const tealLight = Color(0xFFDCEBE7);
  static const gold = Color(0xFFD2B36B);
  static const coral = Color(0xFFD18A70);
  static const blue = Color(0xFF7698A8);
  static const border = Color(0x1A17202A);
  static const shadow = Color(0x1717202A);
}

class RiddaroRadii {
  static const small = 12.0;
  static const medium = 18.0;
  static const large = 24.0;
  static const pill = 999.0;
}

class RiddaroSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 20.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

class RiddaroMotion {
  static const duration = Duration(milliseconds: 220);
  static const curve = Curves.easeOutCubic;
}

class RiddaroTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: RiddaroColors.teal,
      brightness: Brightness.light,
      surface: RiddaroColors.paper,
      primary: RiddaroColors.teal,
      secondary: RiddaroColors.gold,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: RiddaroColors.paper,
      canvasColor: RiddaroColors.paper,
      colorScheme: colorScheme,
      fontFamily: null,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: RiddaroColors.ink,
          fontSize: 40,
          height: 1.08,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.5,
        ),
        headlineMedium: TextStyle(
          color: RiddaroColors.ink,
          fontSize: 28,
          height: 1.12,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: RiddaroColors.ink,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: RiddaroColors.ink,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
        bodyLarge: TextStyle(
          color: RiddaroColors.ink,
          fontSize: 16,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          color: RiddaroColors.muted,
          fontSize: 14,
          height: 1.42,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: RiddaroColors.paper,
        foregroundColor: RiddaroColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: RiddaroColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: RiddaroColors.surface,
        indicatorColor: RiddaroColors.tealLight,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? RiddaroColors.tealDark
                : RiddaroColors.muted,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        color: RiddaroColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(RiddaroRadii.large)),
          side: BorderSide(color: RiddaroColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 48),
          backgroundColor: RiddaroColors.teal,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 48),
          backgroundColor: RiddaroColors.teal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 48),
          foregroundColor: RiddaroColors.tealDark,
          side: const BorderSide(color: RiddaroColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: RiddaroColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          borderSide: const BorderSide(color: RiddaroColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          borderSide: const BorderSide(color: RiddaroColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          borderSide: const BorderSide(color: RiddaroColors.teal, width: 2),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      dividerTheme: const DividerThemeData(
        color: RiddaroColors.border,
        thickness: 1,
      ),
    );
  }
}
