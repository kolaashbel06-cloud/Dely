import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Couleur de marque + exceptions sémantiques (cœur, succès, avertissement, danger).
class AppColors {
  static const accent = Color(0xFF2F5BFF);
  static const like = Color(0xFFFF3B5C);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
}

/// Raccourcis pour récupérer les couleurs du thème courant (clair ou sombre).
extension ThemeX on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  Color get muted => cs.onSurfaceVariant;
  Color get surfaceAlt => cs.surfaceContainerHighest;
  Color get line => cs.outline;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final bg = dark ? const Color(0xFF0B0B0D) : Colors.white;
    final surface = dark ? const Color(0xFF17171B) : const Color(0xFFF4F5F7);
    final outline = dark ? const Color(0xFF2A2A30) : const Color(0xFFE5E7EB);
    final text = dark ? const Color(0xFFF5F5F7) : const Color(0xFF111114);
    final muted = dark ? const Color(0xFF9A9AA2) : const Color(0xFF6B7280);

    final scheme = ColorScheme.fromSeed(seedColor: AppColors.accent, brightness: b).copyWith(
      primary: AppColors.accent,
      onPrimary: Colors.white,
      surface: bg,
      onSurface: text,
      onSurfaceVariant: muted,
      surfaceContainerHighest: surface,
      outline: outline,
      error: AppColors.danger,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: c, width: w),
        );

    const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
      dividerColor: outline,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(color: text, fontSize: 17, fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        hintStyle: TextStyle(color: muted),
        prefixIconColor: muted,
        suffixIconColor: muted,
        border: border(outline),
        enabledBorder: border(outline),
        focusedBorder: border(AppColors.accent, 1.6),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          side: BorderSide(color: outline),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.accent),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark ? const Color(0xFF26262C) : const Color(0xFF111114),
        contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
