import 'package:flutter/material.dart';

/// Verla identity: neutral white and light gray surfaces, near-black ink
/// and a thin dark news-red accent for selection, markers and focus.
/// Semantic colors always pair with icon+label.
abstract final class VerlaColors {
  static const appFundo = Color(0xFFF7F8FA);
  static const superficie = Color(0xFFFFFFFF);
  static const superficieRecuada = Color(0xFFF7F8FA);
  static const tinta = Color(0xFF1A1D21);
  static const tintaSecundaria = Color(0xFF5F6B7A);
  static const linha = Color(0xFFE3E6EA);
  static const acento = Color(0xFF8C1D18);
  static const ok = Color(0xFF1E6B45);
  static const aviso = Color(0xFF8A5A10);
  static const erro = Color(0xFFA61C2E);
}

ThemeData verlaTheme() {
  const scheme = ColorScheme.light(
    primary: VerlaColors.tinta,
    onPrimary: VerlaColors.superficie,
    secondary: VerlaColors.acento,
    onSecondary: VerlaColors.superficie,
    surface: VerlaColors.superficie,
    onSurface: VerlaColors.tinta,
    error: VerlaColors.erro,
    outline: VerlaColors.linha,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: VerlaColors.appFundo,
    fontFamily: 'Inter',
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 34, height: 1.15, fontWeight: FontWeight.w600,
        letterSpacing: -0.5, color: VerlaColors.tinta,
      ),
      headlineLarge: TextStyle(
        fontSize: 18, height: 1.3, fontWeight: FontWeight.w600,
        color: VerlaColors.tinta,
      ),
      headlineMedium: TextStyle(
        fontSize: 16, height: 1.3, fontWeight: FontWeight.w600,
        color: VerlaColors.tinta,
      ),
      titleMedium: TextStyle(
        fontSize: 14, height: 1.35, fontWeight: FontWeight.w600,
        color: VerlaColors.tinta,
      ),
      bodyLarge: TextStyle(
        fontSize: 14, height: 1.55, color: VerlaColors.tinta,
      ),
      bodyMedium: TextStyle(
        fontSize: 13, height: 1.45, color: VerlaColors.tinta,
      ),
      bodySmall: TextStyle(
        fontSize: 12, height: 1.4, color: VerlaColors.tintaSecundaria,
      ),
      labelLarge: TextStyle(
        fontSize: 13, fontWeight: FontWeight.w600, color: VerlaColors.tinta,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: VerlaColors.tinta,
        foregroundColor: VerlaColors.superficie,
        minimumSize: const Size(48, 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: VerlaColors.tinta,
        side: const BorderSide(color: VerlaColors.linha),
        minimumSize: const Size(48, 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: VerlaColors.acento,
        minimumSize: const Size(48, 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: VerlaColors.superficie,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: VerlaColors.linha),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: VerlaColors.linha),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: VerlaColors.acento, width: 2),
      ),
      labelStyle: const TextStyle(color: VerlaColors.tintaSecundaria),
    ),
    dividerTheme: const DividerThemeData(color: VerlaColors.linha, thickness: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: VerlaColors.superficie,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 20,
          color: states.contains(WidgetState.selected)
              ? VerlaColors.acento
              : VerlaColors.tintaSecundaria,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? VerlaColors.tinta
              : VerlaColors.tintaSecundaria,
        ),
      ),
    ),
  );
}

/// Tabular figures for money, counts and hours.
const tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
