import 'package:flutter/material.dart';

import '../colors/colors.dart';
import 'app_palette.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'picker_theme.dart';

class AppThemes {
  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final palette = dark ? AppPalette.dark : AppPalette.light;
    final canvas = dark ? AppColors.darkCanvas : AppColors.lightCanvas;
    final surface = dark ? AppColors.darkSurface : AppColors.lightCanvas;
    final foreground = dark ? AppColors.whiteColor : AppColors.textDarkColor;
    final primary = dark ? AppColors.verdePastelColor : AppColors.primaryColor;
    final onPrimary = dark ? AppColors.secondaryColor : AppColors.whiteColor;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryColor,
          brightness: brightness,
        ).copyWith(
          surface: surface,
          onSurface: foreground,
          primary: primary,
          onPrimary: onPrimary,
          secondary: AppColors.accentColor,
          tertiary: AppColors.secondaryColor,
          surfaceContainerHighest: dark
              ? AppColors.darkField
              : AppColors.lightField,
          outline: primary,
          error: AppColors.destructiveColor,
          onError: AppColors.whiteColor,
        );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
    );
    final buttonMinimumSize = const Size(0, AppSpacing.x11);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
      borderSide: BorderSide.none,
    );
    final buttonForeground = WidgetStatePropertyAll(primary);

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      primaryColor: AppColors.primaryColor,
      scaffoldBackgroundColor: canvas,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme(foreground),
      extensions: [palette],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.fieldFill,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder,
        errorBorder: inputBorder,
        focusedErrorBorder: inputBorder,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4,
          vertical: AppSpacing.x3,
        ),
        hintStyle: AppTypography.bodySmall.copyWith(color: palette.fieldHint),
        labelStyle: AppTypography.bodySmall.copyWith(
          color: palette.nestedSurfaceInk,
        ),
        errorStyle: AppTypography.caption.copyWith(
          color: palette.fieldErrorInk,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.whiteColor,
          minimumSize: buttonMinimumSize,
          textStyle: AppTypography.button,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: buttonForeground,
          side: WidgetStatePropertyAll(BorderSide(color: primary)),
          minimumSize: WidgetStatePropertyAll(buttonMinimumSize),
          textStyle: const WidgetStatePropertyAll(AppTypography.button),
          shape: WidgetStatePropertyAll(buttonShape),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: buttonForeground,
          minimumSize: WidgetStatePropertyAll(buttonMinimumSize),
          textStyle: const WidgetStatePropertyAll(AppTypography.button),
          shape: WidgetStatePropertyAll(buttonShape),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.chipFill,
        selectedColor: palette.chipSelectedFill,
        labelStyle: WidgetStateTextStyle.resolveWith(
          (states) => AppTypography.chip.copyWith(
            color: states.contains(WidgetState.selected)
                ? palette.chipSelectedForeground
                : palette.chipForeground,
          ),
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius8),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        modalBarrierColor: scheme.scrim.withValues(alpha: 0.54),
        dragHandleColor: palette.sheetInk,
        dragHandleSize: const Size(AppSpacing.x9, AppSpacing.x1),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radius24),
          ),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius16),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: foreground,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.secondaryColor,
        contentTextStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.whiteColor,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: dark ? AppColors.darkField : AppColors.lightField,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.28),
        selectionHandleColor: primary,
      ),
      datePickerTheme: appDatePickerTheme.copyWith(
        backgroundColor: surface,
        headerBackgroundColor: primary,
        headerForegroundColor: onPrimary,
        rangePickerBackgroundColor: surface,
        rangePickerHeaderBackgroundColor: primary,
        rangePickerHeaderForegroundColor: onPrimary,
        dayForegroundColor: WidgetStatePropertyAll(foreground),
        yearForegroundColor: WidgetStatePropertyAll(foreground),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: primary),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: primary),
      ),
      timePickerTheme: appTimePickerTheme.copyWith(
        backgroundColor: surface,
        dialBackgroundColor: dark ? AppColors.darkField : AppColors.lightField,
        dialHandColor: primary,
        dialTextColor: WidgetStateColor.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? onPrimary : foreground,
        ),
        helpTextStyle: AppTypography.bodySmall.copyWith(color: foreground),
        hourMinuteTextColor: foreground,
        hourMinuteColor: dark ? AppColors.darkField : AppColors.lightField,
        dayPeriodColor: dark ? AppColors.darkField : AppColors.lightField,
        dayPeriodTextColor: foreground,
        dayPeriodBorderSide: BorderSide(color: primary),
        entryModeIconColor: primary,
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: primary),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: primary),
      ),
    );
  }
}
