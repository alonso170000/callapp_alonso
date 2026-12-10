import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';

const _pickerShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(24)),
);
const _pickerText = TextStyle(
  color: AppColors.agendaProspectBackground,
  fontSize: 15,
);
const _pickerHeaderHeadline = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w700,
);
const _pickerHeaderHelp = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

final _pickerAction = TextButton.styleFrom(
  foregroundColor: AppColors.primaryColor,
  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  minimumSize: const Size(80, 44),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
);

final appDatePickerTheme = DatePickerThemeData(
  backgroundColor: AppColors.homeBackground,
  surfaceTintColor: AppColors.transparentColor,
  shape: _pickerShape,
  headerBackgroundColor: AppColors.primaryColor,
  headerForegroundColor: AppColors.profileSincronizacion,
  headerHeadlineStyle: _pickerHeaderHeadline,
  headerHelpStyle: _pickerHeaderHelp,
  rangePickerBackgroundColor: AppColors.homeBackground,
  rangePickerSurfaceTintColor: AppColors.transparentColor,
  rangePickerShape: _pickerShape,
  rangePickerHeaderBackgroundColor: AppColors.primaryColor,
  rangePickerHeaderForegroundColor: AppColors.profileSincronizacion,
  rangePickerHeaderHeadlineStyle: _pickerHeaderHeadline,
  rangePickerHeaderHelpStyle: _pickerHeaderHelp,
  rangeSelectionBackgroundColor: AppColors.profileSincronizacion,
  rangeSelectionOverlayColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.pressed)) {
      return AppColors.primaryColor.withValues(alpha: 0.20);
    }
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused)) {
      return AppColors.primaryColor.withValues(alpha: 0.12);
    }
    return null;
  }),
  weekdayStyle: _pickerText.copyWith(fontWeight: FontWeight.w700),
  dayStyle: _pickerText,
  yearStyle: _pickerText,
  dayForegroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) {
      return AppColors.primaryColor;
    }
    if (states.contains(WidgetState.selected)) {
      return AppColors.profileSincronizacion;
    }
    return AppColors.agendaProspectBackground;
  }),
  dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
    return states.contains(WidgetState.selected)
        ? AppColors.primaryColor
        : null;
  }),
  todayForegroundColor: const WidgetStatePropertyAll(AppColors.primaryColor),
  todayBackgroundColor: const WidgetStatePropertyAll(
    AppColors.profileSincronizacion,
  ),
  todayBorder: const BorderSide(color: AppColors.profileSincronizacion),
  yearForegroundColor: const WidgetStatePropertyAll(AppColors.primaryColor),
  yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
    return states.contains(WidgetState.selected)
        ? AppColors.profileSincronizacion
        : null;
  }),
  dividerColor: AppColors.primaryColor,
  cancelButtonStyle: _pickerAction,
  confirmButtonStyle: _pickerAction,
);

final appTimePickerTheme = TimePickerThemeData(
  backgroundColor: AppColors.homeBackground,
  shape: _pickerShape,
  helpTextStyle: _pickerText.copyWith(fontWeight: FontWeight.w700),
  hourMinuteShape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  hourMinuteColor: WidgetStateColor.resolveWith((states) {
    return states.contains(WidgetState.selected)
        ? AppColors.primaryColor
        : AppColors.whiteColor;
  }),
  hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
    return states.contains(WidgetState.selected)
        ? AppColors.profileSincronizacion
        : AppColors.primaryColor;
  }),
  hourMinuteTextStyle: const TextStyle(
    fontSize: 46,
    fontWeight: FontWeight.w700,
  ),
  dayPeriodColor: WidgetStateColor.resolveWith((states) {
    return states.contains(WidgetState.selected)
        ? AppColors.profileSincronizacion
        : AppColors.whiteColor;
  }),
  dayPeriodTextColor: AppColors.primaryColor,
  dayPeriodTextStyle: _pickerText.copyWith(fontWeight: FontWeight.w700),
  dayPeriodBorderSide: const BorderSide(color: AppColors.primaryColor),
  dayPeriodShape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  dialBackgroundColor: AppColors.whiteColor,
  dialHandColor: AppColors.primaryColor,
  dialTextColor: WidgetStateColor.resolveWith((states) {
    return states.contains(WidgetState.selected)
        ? AppColors.profileSincronizacion
        : AppColors.primaryColor;
  }),
  dialTextStyle: _pickerText,
  entryModeIconColor: AppColors.primaryColor,
  cancelButtonStyle: _pickerAction,
  confirmButtonStyle: _pickerAction,
);
