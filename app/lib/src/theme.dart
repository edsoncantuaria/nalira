import 'package:flutter/material.dart';

/// Verla identity: deep toasted mustard field (hue 55) on the landing and
/// the edition marker; the working app stays dense and quiet on a warm
/// neutral with mustard only as accent. Semantic colors derive from the
/// same family (olive, burnt ochre, wine) and always pair with icon+label.
abstract final class VerlaColors {
  static const campo = Color(0xFF544006);
  static const campoProfundo = Color(0xFF3A2C04);
  static const creme = Color(0xFFF7EFD8);
  static const mostardaViva = Color(0xFFE8B400);
  static const appFundo = Color(0xFFEDEEF0);
  static const superficie = Color(0xFFFFFFFF);
  static const superficieRecuada = Color(0xFFF4F5F7);
  static const tinta = Color(0xFF17191C);
  static const tintaSecundaria = Color(0xFF5A6068);
  static const linha = Color(0xFFD9DCE0);
  static const acento = Color(0xFF7A5C00);
  static const ok = Color(0xFF4E6B1E);
  static const aviso = Color(0xFF96500A);
  static const erro = Color(0xFF7E1B2E);
}

ThemeData verlaTheme() {
  const scheme = ColorScheme.light(
    primary: VerlaColors.campo,
    onPrimary: VerlaColors.creme,
    secondary: VerlaColors.acento,
    onSecondary: VerlaColors.creme,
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
        fontSize: 44, height: 1.05, fontWeight: FontWeight.w800,
        letterSpacing: -0.5, color: VerlaColors.tinta,
      ),
      headlineLarge: TextStyle(
        fontSize: 26, height: 1.15, fontWeight: FontWeight.w800,
        letterSpacing: -0.3, color: VerlaColors.tinta,
      ),
      headlineMedium: TextStyle(
        fontSize: 19, height: 1.25, fontWeight: FontWeight.w700,
        color: VerlaColors.tinta,
      ),
      titleMedium: TextStyle(
        fontSize: 15, height: 1.3, fontWeight: FontWeight.w700,
        color: VerlaColors.tinta,
      ),
      bodyLarge: TextStyle(
        fontSize: 15, height: 1.55, color: VerlaColors.tinta,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5, height: 1.45, color: VerlaColors.tinta,
      ),
      bodySmall: TextStyle(
        fontSize: 12, height: 1.4, color: VerlaColors.tintaSecundaria,
      ),
      labelLarge: TextStyle(
        fontSize: 13.5, fontWeight: FontWeight.w700, color: VerlaColors.tinta,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: VerlaColors.campo,
        foregroundColor: VerlaColors.creme,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        textStyle: const TextStyle(
          fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: VerlaColors.campo,
        side: const BorderSide(color: VerlaColors.campo, width: 1.4),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        textStyle: const TextStyle(
          fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: VerlaColors.acento,
        minimumSize: const Size(48, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        textStyle: const TextStyle(
          fontFamily: 'Inter', fontSize: 14.5, fontWeight: FontWeight.w700,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: VerlaColors.superficie,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: VerlaColors.linha),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: VerlaColors.linha),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: VerlaColors.acento, width: 2),
      ),
      labelStyle: const TextStyle(color: VerlaColors.tintaSecundaria),
    ),
    dividerTheme: const DividerThemeData(color: VerlaColors.linha, thickness: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: VerlaColors.superficie,
      indicatorColor: const Color(0xFFE3E5E8),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? VerlaColors.tinta
              : VerlaColors.tintaSecundaria,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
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
