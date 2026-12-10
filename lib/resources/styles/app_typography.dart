import 'package:flutter/material.dart';

class AppTypography {
  static const String fontFamily = 'NotoSans';

  static const display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
  );
  static const headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
  );
  static const title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );
  static const subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );
  static const bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontSize: 12,
    fontFamily: fontFamily,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
  );
  static const button = TextStyle(
    fontSize: 15,
    fontFamily: fontFamily,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );

  static TextTheme textTheme(Color color) => TextTheme(
    displayLarge: display.copyWith(color: color),
    headlineMedium: headline.copyWith(color: color),
    titleLarge: title.copyWith(color: color),
    titleMedium: subtitle.copyWith(color: color),
    bodyLarge: body.copyWith(color: color),
    bodyMedium: bodySmall.copyWith(color: color),
    labelLarge: button.copyWith(color: color),
    labelMedium: label.copyWith(color: color),
  );
}
