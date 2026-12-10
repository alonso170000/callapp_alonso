import 'package:flutter/material.dart';

import '../colors/colors.dart';
import 'app_palette.dart';
import 'app_typography.dart';
import 'picker_theme.dart';
import 'styles.dart';

class AppThemes {
  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final canvas = dark ? AppColors.darkCanvas : AppColors.lightCanvas;
    final surface = dark ? AppColors.darkSurface : AppColors.lightCanvas;
    final foreground = dark ? AppColors.whiteColor : AppColors.textDarkColor;
    final accent = dark ? AppColors.darkPrimaryInk : AppColors.primaryColor;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryColor,
          brightness: brightness,
        ).copyWith(
          surface: surface,
          onSurface: foreground,
          primary: accent,
          onPrimary: dark ? AppColors.darkCanvas : AppColors.whiteColor,
          primaryContainer: dark
              ? AppColors.darkField
              : AppColors.homeGreenToday,
          onPrimaryContainer: dark ? foreground : AppColors.primaryColor,
          surfaceContainerHighest: dark
              ? AppColors.darkField
              : const Color(0xFFC3E7DF),
          onSurfaceVariant: dark
              ? AppColors.textSecondaryColor
              : const Color(0xFF3F5F5A),
          outline: dark ? AppColors.darkPrimaryInk : AppColors.primaryColor,
          error: AppColors.destructiveColor,
          onError: AppColors.whiteColor,
        );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      primaryColor: AppColors.primaryColor,
      scaffoldBackgroundColor: canvas,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme(foreground),
      extensions: [dark ? AppPalette.dark : AppPalette.light],
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: foreground,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.whiteColor,
          minimumSize: appButtonMinimumSize,
          textStyle: appButtonTextStyle,
          shape: appButtonShape(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: appButtonMinimumSize,
          textStyle: appButtonTextStyle,
          shape: appButtonShape(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: appButtonMinimumSize,
          textStyle: appButtonTextStyle,
          shape: appButtonShape(),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        modalBarrierColor: scheme.scrim.withValues(alpha: 0.54),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppStyles.sheetRadius),
          ),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface),
      datePickerTheme: dark
          ? appDatePickerTheme.copyWith(
              backgroundColor: surface,
              rangePickerBackgroundColor: surface,
              dayStyle: TextStyle(color: foreground),
              weekdayStyle: TextStyle(color: foreground),
              yearStyle: TextStyle(color: foreground),
              dayForegroundColor: WidgetStatePropertyAll(foreground),
              yearForegroundColor: WidgetStatePropertyAll(foreground),
              confirmButtonStyle: TextButton.styleFrom(foregroundColor: accent),
              cancelButtonStyle: TextButton.styleFrom(foregroundColor: accent),
            )
          : appDatePickerTheme,
      timePickerTheme: dark
          ? appTimePickerTheme.copyWith(
              backgroundColor: surface,
              dialBackgroundColor: AppColors.darkField,
              dialHandColor: accent,
              dialTextColor: WidgetStateColor.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.darkCanvas
                    : foreground,
              ),
              helpTextStyle: TextStyle(color: foreground),
              hourMinuteTextColor: foreground,
              hourMinuteColor: AppColors.darkField,
              dayPeriodColor: AppColors.darkField,
              dayPeriodTextColor: foreground,
              dayPeriodBorderSide: BorderSide(color: accent),
              entryModeIconColor: accent,
              confirmButtonStyle: TextButton.styleFrom(foregroundColor: accent),
              cancelButtonStyle: TextButton.styleFrom(foregroundColor: accent),
            )
          : appTimePickerTheme,
    );
  }
}
