import 'package:flutter/material.dart';

const punoBlue = Color(0xFF126565);
const punoNavy = Color(0xFF16393D);
const punoBackground = Color(0xFFF7F6F1);
const punoMuted = Color(0xFF566D6C);
const punoMist = Color(0xFFE3F0EB);
const punoEdge = Color(0xFFDBE4DF);
const punoOchre = Color(0xFFAF592B);
const editorial = TextStyle(
  fontFamily: 'Lora',
  fontWeight: FontWeight.w600,
  color: punoNavy,
  letterSpacing: -.45,
  height: 1.23,
  fontSize: 28,
);

ThemeData punoTheme() {
  const scheme = ColorScheme.light(
    primary: punoBlue,
    onPrimary: Colors.white,
    primaryContainer: punoMist,
    onPrimaryContainer: punoNavy,
    secondary: punoOchre,
    secondaryContainer: punoMist,
    onSecondaryContainer: punoBlue,
    surface: Colors.white,
    onSurface: punoNavy,
    onSurfaceVariant: punoMuted,
    outline: punoMuted,
    outlineVariant: punoEdge,
    surfaceContainerHighest: punoMist,
    surfaceTint: Colors.transparent,
    error: Color(0xffAC392F),
  );
  final radius = BorderRadius.circular(14);
  final shape = RoundedRectangleBorder(borderRadius: radius);
  final border = OutlineInputBorder(
    borderRadius: radius,
    borderSide: const BorderSide(color: punoEdge),
  );
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'DM Sans',
    colorScheme: scheme,
    scaffoldBackgroundColor: punoBackground,
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineMedium: editorial,
      titleLarge: editorial.copyWith(fontSize: 22),
      bodyMedium: const TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 14,
        height: 1.42,
        color: punoNavy,
      ),
    ),
    appBarTheme: AppBarThemeData(
      scrolledUnderElevation: 0,
      backgroundColor: punoBackground,
      foregroundColor: punoNavy,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: editorial.copyWith(fontSize: 21),
    ),
    dividerTheme: const DividerThemeData(
      color: punoEdge,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      prefixIconColor: punoMuted,
      suffixIconColor: punoMuted,
      labelStyle: const TextStyle(fontSize: 14, color: punoMuted),
      hintStyle: const TextStyle(fontSize: 14, color: punoMuted),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: punoBlue, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        side: const BorderSide(color: Color(0xffBED1CB)),
        minimumSize: const Size(48, 46),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: shape,
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      side: const BorderSide(color: punoEdge),
      backgroundColor: Colors.white,
      selectedColor: punoMist,
      showCheckmark: false,
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        color: punoNavy,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      elevation: 0,
      backgroundColor: Colors.white,
      indicatorColor: punoMist,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 23,
          color: s.contains(WidgetState.selected) ? punoBlue : punoMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? punoBlue : punoMuted,
        ),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: punoBackground,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: punoNavy,
      shape: shape,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      titleTextStyle: editorial.copyWith(fontSize: 22),
    ),
  );
}
