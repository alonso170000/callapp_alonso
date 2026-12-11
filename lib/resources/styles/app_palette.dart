import 'package:flutter/material.dart';

import '../colors/colors.dart';

/// Colores semánticos HADA para los modos claro y oscuro.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brandFill,
    required this.brandDeep,
    required this.onBrand,
    required this.onSurface,
    required this.mutedInk,
    required this.pageTitle,
    required this.greetingPillFill,
    required this.panelHeaderFill,
    required this.panelBodyFill,
    required this.panelInk,
    required this.fieldFill,
    required this.fieldForeground,
    required this.fieldHint,
    required this.fieldBorder,
    required this.nestedSurfaceFill,
    required this.nestedSurfaceInk,
    required this.chipFill,
    required this.chipForeground,
    required this.chipSelectedFill,
    required this.chipSelectedForeground,
    required this.chipBorder,
    required this.sectionFollowUp,
    required this.sectionDiscovery,
    required this.sectionScripts,
    required this.sectionData,
    required this.sectionHistory,
    required this.headerChipFill,
    required this.headerChipForeground,
    required this.headerBadgeFill,
    required this.headerBadgeForeground,
    required this.headerForeground,
    required this.navGradient,
    required this.navForeground,
    required this.navSelectedFill,
    required this.navSelectedForeground,
    required this.calendarSurface,
    required this.selectedFill,
    required this.selectedForeground,
    required this.todayFill,
    required this.todayBorder,
    required this.todayForeground,
    required this.activityDot,
    required this.activityDotSelected,
    required this.completedIcon,
    required this.pendingIcon,
    required this.accentFill,
    required this.accentInk,
    required this.cardAddFill,
    required this.cardAddForeground,
    required this.secondaryActionFill,
    required this.secondaryActionForeground,
    required this.dangerFill,
    required this.dangerInk,
    required this.noticeFill,
    required this.noticeInk,
    required this.errorSurfaceFill,
    required this.fieldErrorInk,
    required this.panelArrowFill,
    required this.panelArrowForeground,
    required this.panelSyncIcon,
    required this.panelSyncIconNested,
    required this.panelSyncAlert,
    required this.scriptSurfaceFill,
    required this.scriptSurfaceInk,
    required this.scriptSpeechFill,
  });

  /// Relleno principal de marca.
  final Color brandFill;

  /// Verde profundo para superficies de marca.
  final Color brandDeep;

  /// Contenido sobre superficies de marca.
  final Color onBrand;

  /// Contenido principal sobre la superficie.
  final Color onSurface;

  /// Contenido secundario atenuado.
  final Color mutedInk;

  /// Títulos principales de pantalla.
  final Color pageTitle;

  /// Fondo de la píldora de saludo.
  final Color greetingPillFill;

  /// Fondo de encabezados de panel.
  final Color panelHeaderFill;

  /// Fondo del cuerpo de paneles.
  final Color panelBodyFill;

  /// Contenido sobre paneles.
  final Color panelInk;

  /// Fondo de campos.
  final Color fieldFill;

  /// Contenido de campos.
  final Color fieldForeground;

  /// Texto de ayuda de campos.
  final Color fieldHint;

  /// Borde de campos.
  final Color fieldBorder;

  /// Fondo de superficies anidadas.
  final Color nestedSurfaceFill;

  /// Contenido de superficies anidadas.
  final Color nestedSurfaceInk;

  /// Fondo de chips.
  final Color chipFill;

  /// Contenido de chips.
  final Color chipForeground;

  /// Fondo de chips seleccionados.
  final Color chipSelectedFill;

  /// Contenido de chips seleccionados.
  final Color chipSelectedForeground;

  /// Borde de chips.
  final Color chipBorder;

  /// Acento de Seguimiento.
  final Color sectionFollowUp;

  /// Acento de Discovery.
  final Color sectionDiscovery;

  /// Acento de Guiones.
  final Color sectionScripts;

  /// Acento de Prospecto.
  final Color sectionData;

  /// Acento de Historial.
  final Color sectionHistory;

  /// Fondo de chips del encabezado.
  final Color headerChipFill;

  /// Contenido de chips del encabezado.
  final Color headerChipForeground;

  /// Fondo de indicadores del encabezado.
  final Color headerBadgeFill;

  /// Contenido de indicadores del encabezado.
  final Color headerBadgeForeground;

  /// Contenido general del encabezado.
  final Color headerForeground;

  /// Fondo de la navegación.
  final LinearGradient navGradient;

  /// Contenido de navegación.
  final Color navForeground;

  /// Fondo del destino seleccionado.
  final Color navSelectedFill;

  /// Contenido del destino seleccionado.
  final Color navSelectedForeground;

  /// Superficie del calendario.
  final Color calendarSurface;

  /// Fondo de fecha seleccionada.
  final Color selectedFill;

  /// Contenido de fecha seleccionada.
  final Color selectedForeground;

  /// Fondo de la fecha actual.
  final Color todayFill;

  /// Borde de la fecha actual.
  final Color todayBorder;

  /// Contenido de la fecha actual.
  final Color todayForeground;

  /// Indicador de actividad.
  final Color activityDot;

  /// Indicador de actividad seleccionado.
  final Color activityDotSelected;

  /// Icono de actividad completada.
  final Color completedIcon;

  /// Icono de actividad pendiente.
  final Color pendingIcon;

  /// Fondo de acciones de acento.
  final Color accentFill;

  /// Contenido de acciones de acento.
  final Color accentInk;

  /// Fondo del botón Agregar.
  final Color cardAddFill;

  /// Contenido del botón Agregar.
  final Color cardAddForeground;

  /// Fondo de acciones secundarias.
  final Color secondaryActionFill;

  /// Contenido de acciones secundarias.
  final Color secondaryActionForeground;

  /// Fondo de acciones destructivas.
  final Color dangerFill;

  /// Contenido de acciones destructivas.
  final Color dangerInk;

  /// Fondo de avisos.
  final Color noticeFill;

  /// Contenido de avisos.
  final Color noticeInk;

  /// Fondo tenue de errores.
  final Color errorSurfaceFill;

  /// Contenido de errores de campo.
  final Color fieldErrorInk;

  /// Fondo del control de panel.
  final Color panelArrowFill;

  /// Icono del control de panel.
  final Color panelArrowForeground;

  /// Icono de sincronización.
  final Color panelSyncIcon;

  /// Icono de sincronización anidado.
  final Color panelSyncIconNested;

  /// Alerta de sincronización.
  final Color panelSyncAlert;

  /// Fondo principal de guiones.
  final Color scriptSurfaceFill;

  /// Contenido principal de guiones.
  final Color scriptSurfaceInk;

  /// Fondo de parlamentos de guion.
  final Color scriptSpeechFill;

  static final AppPalette light = AppPalette(
    brandFill: AppColors.primaryColor,
    brandDeep: AppColors.secondaryColor,
    onBrand: AppColors.whiteColor,
    onSurface: AppColors.textDarkColor,
    mutedInk: AppColors.mutedLightColor,
    pageTitle: AppColors.primaryColor,
    greetingPillFill: AppColors.accentColor,
    panelHeaderFill: AppColors.secondaryColor,
    panelBodyFill: AppColors.primaryColor,
    panelInk: AppColors.whiteColor,
    fieldFill: AppColors.lightField,
    fieldForeground: AppColors.textDarkColor,
    fieldHint: AppColors.fieldHintLight,
    fieldBorder: AppColors.transparentColor,
    nestedSurfaceFill: AppColors.lightField,
    nestedSurfaceInk: AppColors.textDarkColor,
    chipFill: AppColors.verdePastelColor,
    chipForeground: AppColors.primaryColor,
    chipSelectedFill: AppColors.primaryColor,
    chipSelectedForeground: AppColors.whiteColor,
    chipBorder: AppColors.primaryColor,
    sectionFollowUp: AppColors.sectionFollowUp,
    sectionDiscovery: AppColors.sectionDiscovery,
    sectionScripts: AppColors.sectionScripts,
    sectionData: AppColors.sectionData,
    sectionHistory: AppColors.sectionHistory,
    headerChipFill: AppColors.secondaryColor,
    headerChipForeground: AppColors.verdePastelColor,
    headerBadgeFill: AppColors.secondaryColor,
    headerBadgeForeground: AppColors.accentColor,
    headerForeground: AppColors.whiteColor,
    navGradient: const LinearGradient(
      colors: [AppColors.primaryColor, AppColors.primaryColor],
    ),
    navForeground: AppColors.whiteColor,
    navSelectedFill: AppColors.accentColor,
    navSelectedForeground: AppColors.whiteColor,
    calendarSurface: AppColors.whiteColor,
    selectedFill: AppColors.primaryColor,
    selectedForeground: AppColors.whiteColor,
    todayFill: AppColors.verdePastelColor,
    todayBorder: AppColors.primaryColor,
    todayForeground: AppColors.primaryColor,
    activityDot: AppColors.activityDot,
    activityDotSelected: AppColors.whiteColor,
    completedIcon: AppColors.primaryColor,
    pendingIcon: AppColors.accentColor,
    accentFill: AppColors.accentColor,
    accentInk: AppColors.whiteColor,
    cardAddFill: AppColors.whiteColor,
    cardAddForeground: AppColors.textDarkColor,
    secondaryActionFill: AppColors.verdePastelColor,
    secondaryActionForeground: AppColors.primaryColor,
    dangerFill: AppColors.destructiveColor,
    dangerInk: AppColors.whiteColor,
    noticeFill: AppColors.verdePastelColor,
    noticeInk: AppColors.secondaryColor,
    errorSurfaceFill: AppColors.destructiveColor.withValues(alpha: 0.18),
    fieldErrorInk: AppColors.destructiveColor,
    panelArrowFill: AppColors.accentColor,
    panelArrowForeground: AppColors.whiteColor,
    panelSyncIcon: AppColors.primaryColor,
    panelSyncIconNested: AppColors.primaryColor,
    panelSyncAlert: AppColors.destructiveColor,
    scriptSurfaceFill: AppColors.whiteColor,
    scriptSurfaceInk: AppColors.textDarkColor,
    scriptSpeechFill: AppColors.verdePastelColor,
  );

  static final AppPalette dark = AppPalette(
    brandFill: AppColors.primaryColor,
    brandDeep: AppColors.secondaryColor,
    onBrand: AppColors.whiteColor,
    onSurface: AppColors.whiteColor,
    mutedInk: AppColors.mutedDarkColor,
    pageTitle: AppColors.accentColor,
    greetingPillFill: AppColors.primaryColor,
    panelHeaderFill: AppColors.primaryColor,
    panelBodyFill: AppColors.darkCanvas,
    panelInk: AppColors.whiteColor,
    fieldFill: AppColors.darkField,
    fieldForeground: AppColors.whiteColor,
    fieldHint: AppColors.fieldHintDark,
    fieldBorder: AppColors.transparentColor,
    nestedSurfaceFill: AppColors.darkField,
    nestedSurfaceInk: AppColors.whiteColor,
    chipFill: AppColors.secondaryColor,
    chipForeground: AppColors.verdePastelColor,
    chipSelectedFill: AppColors.primaryColor,
    chipSelectedForeground: AppColors.whiteColor,
    chipBorder: AppColors.chipBorderDark,
    sectionFollowUp: AppColors.sectionFollowUp,
    sectionDiscovery: AppColors.sectionDiscovery,
    sectionScripts: AppColors.sectionScripts,
    sectionData: AppColors.sectionData,
    sectionHistory: AppColors.sectionHistory,
    headerChipFill: AppColors.secondaryColor,
    headerChipForeground: AppColors.verdePastelColor,
    headerBadgeFill: AppColors.secondaryColor,
    headerBadgeForeground: AppColors.accentColor,
    headerForeground: AppColors.whiteColor,
    navGradient: const LinearGradient(
      colors: [AppColors.primaryColor, AppColors.primaryColor],
    ),
    navForeground: AppColors.whiteColor,
    navSelectedFill: AppColors.accentColor,
    navSelectedForeground: AppColors.whiteColor,
    calendarSurface: AppColors.darkCanvas,
    selectedFill: AppColors.primaryColor,
    selectedForeground: AppColors.whiteColor,
    todayFill: AppColors.secondaryColor,
    todayBorder: AppColors.verdePastelColor,
    todayForeground: AppColors.verdePastelColor,
    activityDot: AppColors.primaryColor,
    activityDotSelected: AppColors.whiteColor,
    completedIcon: AppColors.verdePastelColor,
    pendingIcon: AppColors.accentColor,
    accentFill: AppColors.accentColor,
    accentInk: AppColors.whiteColor,
    cardAddFill: AppColors.darkCanvas,
    cardAddForeground: AppColors.whiteColor,
    secondaryActionFill: AppColors.secondaryColor,
    secondaryActionForeground: AppColors.verdePastelColor,
    dangerFill: AppColors.destructiveColor,
    dangerInk: AppColors.whiteColor,
    noticeFill: AppColors.secondaryColor,
    noticeInk: AppColors.verdePastelColor,
    errorSurfaceFill: AppColors.destructiveColor.withValues(alpha: 0.28),
    fieldErrorInk: AppColors.fieldErrorDark,
    panelArrowFill: AppColors.accentColor,
    panelArrowForeground: AppColors.whiteColor,
    panelSyncIcon: AppColors.verdePastelColor,
    panelSyncIconNested: AppColors.verdePastelColor,
    panelSyncAlert: AppColors.panelSyncAlertDark,
    scriptSurfaceFill: AppColors.darkCanvas,
    scriptSurfaceInk: AppColors.whiteColor,
    scriptSpeechFill: AppColors.darkField,
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  AppPalette copyWith({
    Color? brandFill,
    Color? brandDeep,
    Color? onBrand,
    Color? onSurface,
    Color? mutedInk,
    Color? pageTitle,
    Color? greetingPillFill,
    Color? panelHeaderFill,
    Color? panelBodyFill,
    Color? panelInk,
    Color? fieldFill,
    Color? fieldForeground,
    Color? fieldHint,
    Color? fieldBorder,
    Color? nestedSurfaceFill,
    Color? nestedSurfaceInk,
    Color? chipFill,
    Color? chipForeground,
    Color? chipSelectedFill,
    Color? chipSelectedForeground,
    Color? chipBorder,
    Color? sectionFollowUp,
    Color? sectionDiscovery,
    Color? sectionScripts,
    Color? sectionData,
    Color? sectionHistory,
    Color? headerChipFill,
    Color? headerChipForeground,
    Color? headerBadgeFill,
    Color? headerBadgeForeground,
    Color? headerForeground,
    LinearGradient? navGradient,
    Color? navForeground,
    Color? navSelectedFill,
    Color? navSelectedForeground,
    Color? calendarSurface,
    Color? selectedFill,
    Color? selectedForeground,
    Color? todayFill,
    Color? todayBorder,
    Color? todayForeground,
    Color? activityDot,
    Color? activityDotSelected,
    Color? completedIcon,
    Color? pendingIcon,
    Color? accentFill,
    Color? accentInk,
    Color? cardAddFill,
    Color? cardAddForeground,
    Color? secondaryActionFill,
    Color? secondaryActionForeground,
    Color? dangerFill,
    Color? dangerInk,
    Color? noticeFill,
    Color? noticeInk,
    Color? errorSurfaceFill,
    Color? fieldErrorInk,
    Color? panelArrowFill,
    Color? panelArrowForeground,
    Color? panelSyncIcon,
    Color? panelSyncIconNested,
    Color? panelSyncAlert,
    Color? scriptSurfaceFill,
    Color? scriptSurfaceInk,
    Color? scriptSpeechFill,
  }) => AppPalette(
    brandFill: brandFill ?? this.brandFill,
    brandDeep: brandDeep ?? this.brandDeep,
    onBrand: onBrand ?? this.onBrand,
    onSurface: onSurface ?? this.onSurface,
    mutedInk: mutedInk ?? this.mutedInk,
    pageTitle: pageTitle ?? this.pageTitle,
    greetingPillFill: greetingPillFill ?? this.greetingPillFill,
    panelHeaderFill: panelHeaderFill ?? this.panelHeaderFill,
    panelBodyFill: panelBodyFill ?? this.panelBodyFill,
    panelInk: panelInk ?? this.panelInk,
    fieldFill: fieldFill ?? this.fieldFill,
    fieldForeground: fieldForeground ?? this.fieldForeground,
    fieldHint: fieldHint ?? this.fieldHint,
    fieldBorder: fieldBorder ?? this.fieldBorder,
    nestedSurfaceFill: nestedSurfaceFill ?? this.nestedSurfaceFill,
    nestedSurfaceInk: nestedSurfaceInk ?? this.nestedSurfaceInk,
    chipFill: chipFill ?? this.chipFill,
    chipForeground: chipForeground ?? this.chipForeground,
    chipSelectedFill: chipSelectedFill ?? this.chipSelectedFill,
    chipSelectedForeground:
        chipSelectedForeground ?? this.chipSelectedForeground,
    chipBorder: chipBorder ?? this.chipBorder,
    sectionFollowUp: sectionFollowUp ?? this.sectionFollowUp,
    sectionDiscovery: sectionDiscovery ?? this.sectionDiscovery,
    sectionScripts: sectionScripts ?? this.sectionScripts,
    sectionData: sectionData ?? this.sectionData,
    sectionHistory: sectionHistory ?? this.sectionHistory,
    headerChipFill: headerChipFill ?? this.headerChipFill,
    headerChipForeground: headerChipForeground ?? this.headerChipForeground,
    headerBadgeFill: headerBadgeFill ?? this.headerBadgeFill,
    headerBadgeForeground: headerBadgeForeground ?? this.headerBadgeForeground,
    headerForeground: headerForeground ?? this.headerForeground,
    navGradient: navGradient ?? this.navGradient,
    navForeground: navForeground ?? this.navForeground,
    navSelectedFill: navSelectedFill ?? this.navSelectedFill,
    navSelectedForeground: navSelectedForeground ?? this.navSelectedForeground,
    calendarSurface: calendarSurface ?? this.calendarSurface,
    selectedFill: selectedFill ?? this.selectedFill,
    selectedForeground: selectedForeground ?? this.selectedForeground,
    todayFill: todayFill ?? this.todayFill,
    todayBorder: todayBorder ?? this.todayBorder,
    todayForeground: todayForeground ?? this.todayForeground,
    activityDot: activityDot ?? this.activityDot,
    activityDotSelected: activityDotSelected ?? this.activityDotSelected,
    completedIcon: completedIcon ?? this.completedIcon,
    pendingIcon: pendingIcon ?? this.pendingIcon,
    accentFill: accentFill ?? this.accentFill,
    accentInk: accentInk ?? this.accentInk,
    cardAddFill: cardAddFill ?? this.cardAddFill,
    cardAddForeground: cardAddForeground ?? this.cardAddForeground,
    secondaryActionFill: secondaryActionFill ?? this.secondaryActionFill,
    secondaryActionForeground:
        secondaryActionForeground ?? this.secondaryActionForeground,
    dangerFill: dangerFill ?? this.dangerFill,
    dangerInk: dangerInk ?? this.dangerInk,
    noticeFill: noticeFill ?? this.noticeFill,
    noticeInk: noticeInk ?? this.noticeInk,
    errorSurfaceFill: errorSurfaceFill ?? this.errorSurfaceFill,
    fieldErrorInk: fieldErrorInk ?? this.fieldErrorInk,
    panelArrowFill: panelArrowFill ?? this.panelArrowFill,
    panelArrowForeground: panelArrowForeground ?? this.panelArrowForeground,
    panelSyncIcon: panelSyncIcon ?? this.panelSyncIcon,
    panelSyncIconNested: panelSyncIconNested ?? this.panelSyncIconNested,
    panelSyncAlert: panelSyncAlert ?? this.panelSyncAlert,
    scriptSurfaceFill: scriptSurfaceFill ?? this.scriptSurfaceFill,
    scriptSurfaceInk: scriptSurfaceInk ?? this.scriptSurfaceInk,
    scriptSpeechFill: scriptSpeechFill ?? this.scriptSpeechFill,
  );

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color first, Color second) => Color.lerp(first, second, t)!;
    return AppPalette(
      brandFill: mix(brandFill, other.brandFill),
      brandDeep: mix(brandDeep, other.brandDeep),
      onBrand: mix(onBrand, other.onBrand),
      onSurface: mix(onSurface, other.onSurface),
      mutedInk: mix(mutedInk, other.mutedInk),
      pageTitle: mix(pageTitle, other.pageTitle),
      greetingPillFill: mix(greetingPillFill, other.greetingPillFill),
      panelHeaderFill: mix(panelHeaderFill, other.panelHeaderFill),
      panelBodyFill: mix(panelBodyFill, other.panelBodyFill),
      panelInk: mix(panelInk, other.panelInk),
      fieldFill: mix(fieldFill, other.fieldFill),
      fieldForeground: mix(fieldForeground, other.fieldForeground),
      fieldHint: mix(fieldHint, other.fieldHint),
      fieldBorder: mix(fieldBorder, other.fieldBorder),
      nestedSurfaceFill: mix(nestedSurfaceFill, other.nestedSurfaceFill),
      nestedSurfaceInk: mix(nestedSurfaceInk, other.nestedSurfaceInk),
      chipFill: mix(chipFill, other.chipFill),
      chipForeground: mix(chipForeground, other.chipForeground),
      chipSelectedFill: mix(chipSelectedFill, other.chipSelectedFill),
      chipSelectedForeground: mix(
        chipSelectedForeground,
        other.chipSelectedForeground,
      ),
      chipBorder: mix(chipBorder, other.chipBorder),
      sectionFollowUp: mix(sectionFollowUp, other.sectionFollowUp),
      sectionDiscovery: mix(sectionDiscovery, other.sectionDiscovery),
      sectionScripts: mix(sectionScripts, other.sectionScripts),
      sectionData: mix(sectionData, other.sectionData),
      sectionHistory: mix(sectionHistory, other.sectionHistory),
      headerChipFill: mix(headerChipFill, other.headerChipFill),
      headerChipForeground: mix(
        headerChipForeground,
        other.headerChipForeground,
      ),
      headerBadgeFill: mix(headerBadgeFill, other.headerBadgeFill),
      headerBadgeForeground: mix(
        headerBadgeForeground,
        other.headerBadgeForeground,
      ),
      headerForeground: mix(headerForeground, other.headerForeground),
      navGradient: t < 0.5 ? navGradient : other.navGradient,
      navForeground: mix(navForeground, other.navForeground),
      navSelectedFill: mix(navSelectedFill, other.navSelectedFill),
      navSelectedForeground: mix(
        navSelectedForeground,
        other.navSelectedForeground,
      ),
      calendarSurface: mix(calendarSurface, other.calendarSurface),
      selectedFill: mix(selectedFill, other.selectedFill),
      selectedForeground: mix(selectedForeground, other.selectedForeground),
      todayFill: mix(todayFill, other.todayFill),
      todayBorder: mix(todayBorder, other.todayBorder),
      todayForeground: mix(todayForeground, other.todayForeground),
      activityDot: mix(activityDot, other.activityDot),
      activityDotSelected: mix(activityDotSelected, other.activityDotSelected),
      completedIcon: mix(completedIcon, other.completedIcon),
      pendingIcon: mix(pendingIcon, other.pendingIcon),
      accentFill: mix(accentFill, other.accentFill),
      accentInk: mix(accentInk, other.accentInk),
      cardAddFill: mix(cardAddFill, other.cardAddFill),
      cardAddForeground: mix(cardAddForeground, other.cardAddForeground),
      secondaryActionFill: mix(secondaryActionFill, other.secondaryActionFill),
      secondaryActionForeground: mix(
        secondaryActionForeground,
        other.secondaryActionForeground,
      ),
      dangerFill: mix(dangerFill, other.dangerFill),
      dangerInk: mix(dangerInk, other.dangerInk),
      noticeFill: mix(noticeFill, other.noticeFill),
      noticeInk: mix(noticeInk, other.noticeInk),
      errorSurfaceFill: mix(errorSurfaceFill, other.errorSurfaceFill),
      fieldErrorInk: mix(fieldErrorInk, other.fieldErrorInk),
      panelArrowFill: mix(panelArrowFill, other.panelArrowFill),
      panelArrowForeground: mix(
        panelArrowForeground,
        other.panelArrowForeground,
      ),
      panelSyncIcon: mix(panelSyncIcon, other.panelSyncIcon),
      panelSyncIconNested: mix(panelSyncIconNested, other.panelSyncIconNested),
      panelSyncAlert: mix(panelSyncAlert, other.panelSyncAlert),
      scriptSurfaceFill: mix(scriptSurfaceFill, other.scriptSurfaceFill),
      scriptSurfaceInk: mix(scriptSurfaceInk, other.scriptSurfaceInk),
      scriptSpeechFill: mix(scriptSpeechFill, other.scriptSpeechFill),
    );
  }
}
