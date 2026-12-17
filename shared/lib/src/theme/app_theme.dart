import 'package:flutter/material.dart';

/// The design is based on a carbon-copy job card. Each app uses one copy: the
/// customer has the green sheet and the provider has the pink one.
class CopyColors {
  const CopyColors({
    required this.paper,
    required this.field,
    required this.ink,
    required this.rule,
    required this.text,
  });

  final Color paper;
  final Color field;
  final Color ink;
  final Color rule;
  final Color text;
}

const customerCopy = CopyColors(
  paper: Color(0xFFCFE8D3),
  field: Color(0xFFE6F4E7),
  ink: Color(0xFF0B5A39),
  rule: Color(0xFF8DBD9B),
  text: Color(0xFF0C2419),
);

const providerCopy = CopyColors(
  paper: Color(0xFFF8CFC2),
  field: Color(0xFFFDE6DE),
  ink: Color(0xFF8E2F17),
  rule: Color(0xFFDD9F8C),
  text: Color(0xFF2B0F08),
);

/// Stamps use the same ink on both copies.
const stampInk = Color(0xFF47309A);
const stampRed = Color(0xFF8F0A18);

const cornerRadius = 12.0;

const _corner = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(cornerRadius)),
);

ThemeData buildTheme(CopyColors copy) {
  final text = _textTheme(copy);

  return ThemeData(
    textTheme: text,
    colorScheme: ColorScheme.light(
      primary: copy.ink,
      onPrimary: copy.field,
      secondary: stampInk,
      onSecondary: copy.field,
      surface: copy.paper,
      onSurface: copy.text,
      onSurfaceVariant: copy.ink,
      surfaceContainerLow: copy.field,
      outline: copy.ink,
      outlineVariant: copy.rule,
      error: stampRed,
      onError: copy.field,
    ),
    scaffoldBackgroundColor: copy.paper,
    dividerTheme: DividerThemeData(color: copy.rule, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: copy.paper,
      foregroundColor: copy.text,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 64,
      titleTextStyle: text.headlineMedium,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 54),
        shape: _corner,
        textStyle: text.labelLarge,
        disabledBackgroundColor: copy.rule,
        disabledForegroundColor: copy.text,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 54),
        shape: _corner,
        side: BorderSide(color: copy.ink, width: 1.5),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: _corner,
        textStyle: text.labelLarge,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: copy.paper,
      elevation: 0,
      height: 72,
      indicatorColor: copy.ink,
      indicatorShape: _corner,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? copy.field : copy.ink,
        ),
      ),
      labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: copy.field,
      shape: _corner,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyLarge,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: copy.text,
      contentTextStyle: text.bodyMedium?.copyWith(color: copy.field),
      behavior: SnackBarBehavior.floating,
      shape: _corner,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: copy.ink,
      linearTrackColor: copy.rule,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: stampInk,
      selectionHandleColor: stampInk,
      selectionColor: stampInk.withValues(alpha: 0.25),
    ),
  );
}

TextTheme _textTheme(CopyColors copy) {
  // Anek Latin is a variable font, so the weight is set on its axis.
  TextStyle style(double size, double weight, double height, {Color? color}) {
    return TextStyle(
      fontFamily: 'Anek Latin',
      package: 'shared',
      fontSize: size,
      height: height,
      letterSpacing: 0,
      color: color ?? copy.text,
      fontVariations: [FontVariation.weight(weight)],
    );
  }

  return TextTheme(
    headlineMedium: style(28, 750, 1.15),
    headlineSmall: style(24, 750, 1.15),
    titleLarge: style(20, 700, 1.25),
    titleMedium: style(17, 600, 1.3),
    bodyLarge: style(16, 450, 1.45),
    bodyMedium: style(15, 450, 1.4),
    labelLarge: style(17, 700, 1.2),
    labelMedium: style(13, 600, 1.3, color: copy.ink),
  );
}
