import 'package:flutter/material.dart';

/// Nalira identity: cold paper field for the landing and the article river,
/// deep indigo reserved for the sources/pastas column, a clean reading
/// surface, editorial red only for primary action, focus and unread.
/// Lora carries headlines and reading text; Mulish carries the interface.
/// Maximum weight 600, maximum radius 6, no decorative shadow.
abstract final class NaliraColors {
  static const indigo = Color(0xFF232946);
  static const indigoFundo = Color(0xFF1B2036);
  static const indigoLinha = Color(0xFF39405E);
  static const indigoTexto = Color(0xFFB6BDDB);
  static const papel = Color(0xFFEEF0F4);
  static const leitura = Color(0xFFFCFCFE);
  static const superficie = Color(0xFFFFFFFF);
  static const tinta = Color(0xFF1B1E2A);
  static const tintaSecundaria = Color(0xFF4A5065);
  static const linha = Color(0xFFD5D9E2);
  static const acento = Color(0xFFB3402A);
  static const acentoSuave = Color(0xFFF7E5DF);
  static const ok = Color(0xFF1E6B3A);
  static const aviso = Color(0xFF8F5E00);
  static const erro = Color(0xFF8E2A18);
}

/// Serif for headlines and the reading body.
const lora = TextStyle(fontFamily: 'Lora');

/// Interface font.
const mulish = TextStyle(fontFamily: 'Mulish');

ThemeData naliraTheme() {
  const scheme = ColorScheme.light(
    primary: NaliraColors.acento,
    onPrimary: NaliraColors.leitura,
    secondary: NaliraColors.indigo,
    onSecondary: NaliraColors.leitura,
    surface: NaliraColors.leitura,
    onSurface: NaliraColors.tinta,
    error: NaliraColors.erro,
    outline: NaliraColors.linha,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: NaliraColors.papel,
    fontFamily: 'Mulish',
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Lora',
        fontSize: 30, height: 1.16, fontWeight: FontWeight.w600,
        letterSpacing: -0.4, color: NaliraColors.tinta,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Lora',
        fontSize: 24, height: 1.2, fontWeight: FontWeight.w600,
        color: NaliraColors.tinta,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Lora',
        fontSize: 18, height: 1.3, fontWeight: FontWeight.w600,
        color: NaliraColors.tinta,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Mulish',
        fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w600,
        color: NaliraColors.tinta,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Mulish',
        fontSize: 14.5, height: 1.55, color: NaliraColors.tinta,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Mulish',
        fontSize: 13.5, height: 1.5, color: NaliraColors.tinta,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Mulish',
        fontSize: 12.5, height: 1.4, color: NaliraColors.tintaSecundaria,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Mulish',
        fontSize: 13.5, fontWeight: FontWeight.w600, color: NaliraColors.tinta,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: NaliraColors.acento,
        foregroundColor: NaliraColors.leitura,
        minimumSize: const Size(48, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontFamily: 'Mulish', fontSize: 13.5, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: NaliraColors.tinta,
        side: const BorderSide(color: NaliraColors.linha),
        minimumSize: const Size(48, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontFamily: 'Mulish', fontSize: 13.5, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: NaliraColors.acento,
        minimumSize: const Size(48, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontFamily: 'Mulish', fontSize: 13.5, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NaliraColors.leitura,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: NaliraColors.linha),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: NaliraColors.linha),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: NaliraColors.acento, width: 2),
      ),
      labelStyle: const TextStyle(
        fontFamily: 'Mulish', color: NaliraColors.tintaSecundaria,
      ),
      hintStyle: const TextStyle(
        fontFamily: 'Mulish', color: NaliraColors.tintaSecundaria,
      ),
    ),
    dividerTheme: const DividerThemeData(color: NaliraColors.linha, thickness: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: NaliraColors.leitura,
      indicatorColor: Colors.transparent,
      height: 62,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? NaliraColors.acento
              : NaliraColors.tintaSecundaria,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Mulish',
          fontSize: 11.5,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? NaliraColors.tinta
              : NaliraColors.tintaSecundaria,
        ),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: NaliraColors.indigo,
        borderRadius: BorderRadius.circular(4),
      ),
      textStyle: const TextStyle(
        fontFamily: 'Mulish', fontSize: 12, color: NaliraColors.leitura,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      preferBelow: true,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? NaliraColors.acento
            : Colors.transparent,
      ),
      side: const BorderSide(color: NaliraColors.tintaSecundaria, width: 1.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? NaliraColors.leitura
            : NaliraColors.leitura,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? NaliraColors.acento
            : NaliraColors.linha,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: NaliraColors.leitura,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      barrierColor: NaliraColors.tinta.withValues(alpha: 0.45),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: NaliraColors.leitura,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
      ),
      showDragHandle: false,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: NaliraColors.leitura,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: const TextStyle(fontFamily: 'Mulish', fontSize: 13.5),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: NaliraColors.acento,
      linearTrackColor: NaliraColors.linha,
    ),
  );
}

/// Tabular figures for money, counts and hours.
const tabular = TextStyle(fontFamily: 'Mulish', fontFeatures: [FontFeature.tabularFigures()]);
