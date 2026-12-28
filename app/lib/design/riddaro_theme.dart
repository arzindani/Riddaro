import 'package:material_ui/material_ui.dart';

class RiddaroColors {
  static const ink = Color(0xFF17202A);
  static const muted = Color(0xFF60706E);
  static const paper = Color(0xFFF7F2E8);
  static const surface = Color(0xFFFFFCF5);
  static const teal = Color(0xFF087F7A);
  static const tealDark = Color(0xFF075B57);
  static const tealLight = Color(0xFFCFEFED);
  static const gold = Color(0xFFF2C94C);
  static const coral = Color(0xFFE45745);
  static const blue = Color(0xFF7698A8);
  static const cobalt = Color(0xFF5B5BD6);
  static const violet = Color(0xFF7C3AED);
  static const border = Color(0x1A17202A);
  static const shadow = Color(0x1717202A);
}

enum RiddaroAccent { teal, coral, cobalt }

class RiddaroPalette extends ThemeExtension<RiddaroPalette> {
  const RiddaroPalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.text,
    required this.muted,
    required this.primary,
    required this.primaryForeground,
    required this.primaryContainer,
    required this.border,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color text;
  final Color muted;
  final Color primary;
  final Color primaryForeground;
  final Color primaryContainer;
  final Color border;
  final Color shadow;

  static RiddaroPalette of(BuildContext context) =>
      Theme.of(context).extension<RiddaroPalette>() ?? RiddaroPalette.light;

  static const light = RiddaroPalette(
    background: RiddaroColors.paper,
    surface: RiddaroColors.surface,
    surfaceRaised: Color(0xFFFFFFFF),
    text: RiddaroColors.ink,
    muted: RiddaroColors.muted,
    primary: RiddaroColors.teal,
    primaryForeground: Colors.white,
    primaryContainer: RiddaroColors.tealLight,
    border: RiddaroColors.border,
    shadow: RiddaroColors.shadow,
  );

  static const dark = RiddaroPalette(
    background: Color(0xFF101715),
    surface: Color(0xFF17201E),
    surfaceRaised: Color(0xFF202B28),
    text: Color(0xFFF3F1EA),
    muted: Color(0xFFB7C1BE),
    primary: Color(0xFF82BFB3),
    primaryForeground: Color(0xFF10201C),
    primaryContainer: Color(0xFF263F3B),
    border: Color(0x26F3F1EA),
    shadow: Color(0x66000000),
  );

  static RiddaroPalette lightFor(RiddaroAccent accent) {
    final primary = switch (accent) {
      RiddaroAccent.teal => RiddaroColors.teal,
      RiddaroAccent.coral => RiddaroColors.coral,
      RiddaroAccent.cobalt => RiddaroColors.cobalt,
    };
    final container = switch (accent) {
      RiddaroAccent.teal => RiddaroColors.tealLight,
      RiddaroAccent.coral => const Color(0xFFFFDDD5),
      RiddaroAccent.cobalt => const Color(0xFFE1E1FF),
    };
    return RiddaroPalette(
      background: RiddaroColors.paper,
      surface: RiddaroColors.surface,
      surfaceRaised: const Color(0xFFFFFFFF),
      text: RiddaroColors.ink,
      muted: RiddaroColors.muted,
      primary: primary,
      primaryForeground: Colors.white,
      primaryContainer: container,
      border: RiddaroColors.border,
      shadow: RiddaroColors.shadow,
    );
  }

  static RiddaroPalette darkFor(RiddaroAccent accent) {
    final primary = switch (accent) {
      RiddaroAccent.teal => const Color(0xFF6EE7D8),
      RiddaroAccent.coral => const Color(0xFFFF9B86),
      RiddaroAccent.cobalt => const Color(0xFFA5A5FF),
    };
    final container = switch (accent) {
      RiddaroAccent.teal => const Color(0xFF263F3B),
      RiddaroAccent.coral => const Color(0xFF56312B),
      RiddaroAccent.cobalt => const Color(0xFF34345F),
    };
    return RiddaroPalette(
      background: const Color(0xFF101715),
      surface: const Color(0xFF17201E),
      surfaceRaised: const Color(0xFF202B28),
      text: const Color(0xFFF3F1EA),
      muted: const Color(0xFFB7C1BE),
      primary: primary,
      primaryForeground: const Color(0xFF10201C),
      primaryContainer: container,
      border: const Color(0x26F3F1EA),
      shadow: const Color(0x66000000),
    );
  }

  @override
  RiddaroPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? text,
    Color? muted,
    Color? primary,
    Color? primaryForeground,
    Color? primaryContainer,
    Color? border,
    Color? shadow,
  }) {
    return RiddaroPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  RiddaroPalette lerp(ThemeExtension<RiddaroPalette>? other, double t) {
    if (other is! RiddaroPalette) return this;
    return RiddaroPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground: Color.lerp(
        primaryForeground,
        other.primaryForeground,
        t,
      )!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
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
      extensions: const <ThemeExtension<dynamic>>[RiddaroPalette.light],
    );
  }

  static ThemeData get dark {
    const palette = RiddaroPalette.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: Brightness.dark,
      surface: palette.background,
      primary: palette.primary,
      onPrimary: palette.primaryForeground,
      secondary: RiddaroColors.gold,
      onSecondary: RiddaroColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      colorScheme: colorScheme,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: Color(0xFFF3F1EA),
          fontSize: 40,
          height: 1.08,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.5,
        ),
        headlineMedium: TextStyle(
          color: Color(0xFFF3F1EA),
          fontSize: 28,
          height: 1.12,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: Color(0xFFF3F1EA),
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: Color(0xFFF3F1EA),
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
        bodyLarge: TextStyle(
          color: Color(0xFFF3F1EA),
          fontSize: 16,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          color: Color(0xFFB7C1BE),
          fontSize: 14,
          height: 1.42,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF101715),
        foregroundColor: Color(0xFFF3F1EA),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Color(0xFFF3F1EA),
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.primaryContainer,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : palette.muted,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF17201E),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(RiddaroRadii.large)),
          side: BorderSide(color: Color(0x26F3F1EA)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 48),
          backgroundColor: palette.primary,
          foregroundColor: palette.primaryForeground,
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
          backgroundColor: palette.primary,
          foregroundColor: palette.primaryForeground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 48),
          foregroundColor: palette.primary,
          side: const BorderSide(color: Color(0x26F3F1EA)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          borderSide: const BorderSide(color: Color(0x26F3F1EA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          borderSide: const BorderSide(color: Color(0x26F3F1EA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          borderSide: BorderSide(color: palette.primary, width: 2),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0x26F3F1EA),
        thickness: 1,
      ),
      extensions: const <ThemeExtension<dynamic>>[RiddaroPalette.dark],
    );
  }

  static ThemeData lightFor(RiddaroAccent accent) {
    final palette = RiddaroPalette.lightFor(accent);
    final base = light;
    final colorScheme = base.colorScheme.copyWith(
      primary: palette.primary,
      onPrimary: palette.primaryForeground,
      primaryContainer: palette.primaryContainer,
      secondary: RiddaroColors.coral,
      tertiary: RiddaroColors.gold,
    );
    return base.copyWith(
      colorScheme: colorScheme,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.primaryContainer,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : palette.muted,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 48),
          backgroundColor: palette.primary,
          foregroundColor: palette.primaryForeground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 48),
          backgroundColor: palette.primary,
          foregroundColor: palette.primaryForeground,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[palette],
    );
  }

  static ThemeData darkFor(RiddaroAccent accent) {
    final palette = RiddaroPalette.darkFor(accent);
    final base = dark;
    final colorScheme = base.colorScheme.copyWith(
      primary: palette.primary,
      onPrimary: palette.primaryForeground,
      primaryContainer: palette.primaryContainer,
      secondary: RiddaroColors.gold,
      tertiary: RiddaroColors.coral,
    );
    return base.copyWith(
      colorScheme: colorScheme,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.primaryContainer,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? palette.primary
                : palette.muted,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 48),
          backgroundColor: palette.primary,
          foregroundColor: palette.primaryForeground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 48),
          backgroundColor: palette.primary,
          foregroundColor: palette.primaryForeground,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiddaroRadii.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[palette],
    );
  }
}
