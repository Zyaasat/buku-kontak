import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Font utama aplikasi (dibundel di assets/fonts).
const String kFontFamily = 'PlusJakartaSans';

/// Token warna semantik yang dipakai di seluruh aplikasi.
/// Tersedia versi terang dan gelap.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color muted;
  final Color subtle;
  final Color line;
  final Color primary;
  final Color primarySoft;
  final Color danger;
  final Color dangerSoft;
  final Color star;
  final Color starSoft;
  final List<Color> heroGradient;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.muted,
    required this.subtle,
    required this.line,
    required this.primary,
    required this.primarySoft,
    required this.danger,
    required this.dangerSoft,
    required this.star,
    required this.starSoft,
    required this.heroGradient,
  });

  static const light = AppPalette(
    background: Color(0xFFF5F6FB),
    surface: Colors.white,
    surfaceAlt: Color(0xFFEFF1F7),
    ink: Color(0xFF0B1020),
    muted: Color(0xFF5E6678),
    subtle: Color(0xFF9AA2B4),
    line: Color(0xFFE6E9F1),
    primary: Color(0xFF5046E5),
    primarySoft: Color(0xFFEAE8FF),
    danger: Color(0xFFE11D48),
    dangerSoft: Color(0xFFFFE4E9),
    star: Color(0xFFF59E0B),
    starSoft: Color(0xFFFFF4DB),
    heroGradient: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFC026D3)],
  );

  static const dark = AppPalette(
    background: Color(0xFF090B12),
    surface: Color(0xFF131623),
    surfaceAlt: Color(0xFF1B1F30),
    ink: Color(0xFFF2F4FA),
    muted: Color(0xFFA3AAC0),
    subtle: Color(0xFF6B7390),
    line: Color(0xFF242941),
    primary: Color(0xFF8B85FF),
    primarySoft: Color(0xFF231F4D),
    danger: Color(0xFFFB7185),
    dangerSoft: Color(0xFF3A1622),
    star: Color(0xFFFBBF24),
    starSoft: Color(0xFF3A2C10),
    heroGradient: [Color(0xFF4338CA), Color(0xFF6D28D9), Color(0xFFA21CAF)],
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      subtle: l(subtle, other.subtle),
      line: l(line, other.line),
      primary: l(primary, other.primary),
      primarySoft: l(primarySoft, other.primarySoft),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      star: l(star, other.star),
      starSoft: l(starSoft, other.starSoft),
      heroGradient: [
        for (var i = 0; i < heroGradient.length; i++)
          l(heroGradient[i], other.heroGradient[i]),
      ],
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }

  TextTheme get text => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

/// Gaya visual per grup kontak.
class GroupStyle {
  final IconData icon;
  final List<Color> gradient;
  final Color foreground;
  final Color soft;

  const GroupStyle({
    required this.icon,
    required this.gradient,
    required this.foreground,
    required this.soft,
  });

  static GroupStyle of(String grup, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (grup) {
      case 'Keluarga':
        return GroupStyle(
          icon: Icons.home_rounded,
          gradient: const [Color(0xFFFF8A9B), Color(0xFFE11D48)],
          foreground: dark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
          soft: dark ? const Color(0xFF3A1622) : const Color(0xFFFFE4E9),
        );
      case 'Teman':
        return GroupStyle(
          icon: Icons.group_rounded,
          gradient: const [Color(0xFF38BDF8), Color(0xFF2563EB)],
          foreground: dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          soft: dark ? const Color(0xFF12223F) : const Color(0xFFDDEBFF),
        );
      case 'Kampus':
        return GroupStyle(
          icon: Icons.school_rounded,
          gradient: const [Color(0xFFB79CFF), Color(0xFF7C3AED)],
          foreground: dark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED),
          soft: dark ? const Color(0xFF261C45) : const Color(0xFFEFE9FF),
        );
      default:
        return GroupStyle(
          icon: Icons.label_rounded,
          gradient: const [Color(0xFF94A3B8), Color(0xFF475569)],
          foreground: dark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
          soft: dark ? const Color(0xFF1E2433) : const Color(0xFFEEF1F6),
        );
    }
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light, AppPalette.light);
  static ThemeData dark() => _build(Brightness.dark, AppPalette.dark);

  static TextTheme _textTheme(TextTheme base, AppPalette p) {
    TextStyle? s(
      TextStyle? t, {
      required FontWeight w,
      double? size,
      double ls = 0,
      double? h,
      Color? c,
    }) => t?.copyWith(
      fontFamily: kFontFamily,
      fontWeight: w,
      fontSize: size,
      letterSpacing: ls,
      height: h,
      color: c ?? p.ink,
    );

    return base.copyWith(
      displaySmall: s(base.displaySmall, w: FontWeight.w800, ls: -1.2),
      headlineLarge: s(base.headlineLarge, w: FontWeight.w800, ls: -1),
      headlineMedium: s(
        base.headlineMedium,
        w: FontWeight.w800,
        size: 28,
        ls: -0.9,
        h: 1.15,
      ),
      headlineSmall: s(
        base.headlineSmall,
        w: FontWeight.w800,
        size: 23,
        ls: -0.6,
        h: 1.2,
      ),
      titleLarge: s(base.titleLarge, w: FontWeight.w700, size: 19, ls: -0.3),
      titleMedium: s(base.titleMedium, w: FontWeight.w700, size: 16, ls: -0.2),
      titleSmall: s(base.titleSmall, w: FontWeight.w600, size: 14),
      bodyLarge: s(base.bodyLarge, w: FontWeight.w500, size: 15, h: 1.45),
      bodyMedium: s(
        base.bodyMedium,
        w: FontWeight.w400,
        size: 14,
        h: 1.45,
        c: p.muted,
      ),
      bodySmall: s(
        base.bodySmall,
        w: FontWeight.w500,
        size: 12,
        h: 1.4,
        c: p.muted,
      ),
      labelLarge: s(base.labelLarge, w: FontWeight.w700, size: 14, ls: 0.1),
      labelMedium: s(base.labelMedium, w: FontWeight.w600, size: 12),
      labelSmall: s(
        base.labelSmall,
        w: FontWeight.w700,
        size: 11,
        ls: 1.4,
        c: p.muted,
      ),
    );
  }

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
    ).copyWith(
      primary: p.primary,
      surface: p.surface,
      error: p.danger,
      onSurface: p.ink,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: kFontFamily,
    );

    final text = _textTheme(base.textTheme, p);
    final radius = BorderRadius.circular(16);

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: c, width: w),
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      textTheme: text,
      extensions: [p],
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.line),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.muted),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        hintStyle: text.bodyLarge?.copyWith(
          color: p.subtle,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: text.bodyLarge?.copyWith(color: p.muted),
        prefixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? p.primary
              : states.contains(WidgetState.error)
              ? p.danger
              : p.subtle,
        ),
        errorStyle: text.bodySmall?.copyWith(
          color: p.danger,
          fontWeight: FontWeight.w600,
        ),
        border: border(p.line),
        enabledBorder: border(p.line),
        focusedBorder: border(p.primary, 2),
        errorBorder: border(p.danger),
        focusedErrorBorder: border(p.danger, 2),
        disabledBorder: border(p.line),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 56),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(0, 52),
          side: BorderSide(color: p.line, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: text.labelLarge),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.transparent : p.line,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.line,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF262B40)
            : const Color(0xFF111528),
        contentTextStyle: text.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: const Color(0xFFA5A0FF),
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        highlightElevation: 0,
        extendedTextStyle: text.labelLarge?.copyWith(fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF111528),
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: text.bodySmall?.copyWith(color: Colors.white),
      ),
    );
  }
}
