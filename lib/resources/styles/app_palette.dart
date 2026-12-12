import 'package:flutter/material.dart';

import '../colors/colors.dart';

/// Colores semánticos HADA para los modos claro y oscuro.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brandFill,
    required this.brandDeep,
    required this.onBrand,
    required this.onBrandSoft,
    required this.onSurface,
    required this.sheetInk,
    required this.notificationGroupInk,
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
    required this.nestedFieldFill,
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
    required this.sectionHistoryInk,
    required this.headerChipFill,
    required this.headerChipForeground,
    required this.headerBadgeFill,
    required this.headerBadgeForeground,
    required this.headerForeground,
    required this.navBackground,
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
    required this.agendaSoftSurface,
    required this.agendaInkPositive,
    required this.agendaInkAlert,
    required this.agendaInkWarning,
    required this.agendaInkMuted,
    required this.agendaMonthDotSelected,
    required this.agendaEventTagInk,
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
    required this.scriptSpeechInk,
    required this.scriptNoteFill,
    required this.scriptActionFill,
    required this.scriptActionInk,
    required this.historyMediumIcon,
    required this.historyPillAnswered,
    required this.historyPillUnanswered,
    required this.historyPillAppointment,
    required this.historyPillInk,
    required this.historyEffectivenessAnswered,
    required this.historyEffectivenessUnanswered,
  });

  /// Relleno principal de marca.
  final Color brandFill;

  /// Verde profundo para superficies de marca.
  final Color brandDeep;

  /// Contenido sobre superficies de marca.
  final Color onBrand;

  /// Contenido secundario sobre superficies de marca.
  final Color onBrandSoft;

  /// Contenido principal sobre la superficie.
  final Color onSurface;

  /// Contenido principal sobre hojas y formularios.
  final Color sheetInk;

  /// Contenido de las etiquetas de fecha en Notificaciones.
  final Color notificationGroupInk;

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

  /// Fondo de campos dentro de superficies anidadas.
  final Color nestedFieldFill;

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

  /// Contenido sobre el acento de Historial.
  final Color sectionHistoryInk;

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
  final Color navBackground;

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

  /// Superficie tenue de los selectores de Agenda.
  final Color agendaSoftSurface;

  /// Contenido positivo de una actividad.
  final Color agendaInkPositive;

  /// Contenido de alerta de una actividad.
  final Color agendaInkAlert;

  /// Contenido de advertencia de una actividad.
  final Color agendaInkWarning;

  /// Contenido de una actividad cancelada.
  final Color agendaInkMuted;

  /// Punto de actividad del día seleccionado en el mes.
  final Color agendaMonthDotSelected;

  /// Contenido de las etiquetas de estado de Agenda.
  final Color agendaEventTagInk;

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

  /// Contenido de parlamentos de guion.
  final Color scriptSpeechInk;

  /// Fondo de notas del asesor.
  final Color scriptNoteFill;

  /// Fondo de acciones principales de guion.
  final Color scriptActionFill;

  /// Contenido de acciones principales de guion.
  final Color scriptActionInk;

  /// Fondo del icono de medio en Historial.
  final Color historyMediumIcon;

  final Color historyPillAnswered;
  final Color historyPillUnanswered;
  final Color historyPillAppointment;
  final Color historyPillInk;
  final Color historyEffectivenessAnswered;
  final Color historyEffectivenessUnanswered;

  static final AppPalette light = AppPalette(
    brandFill: AppColors.primaryColor,
    brandDeep: AppColors.secondaryColor,
    onBrand: AppColors.whiteColor,
    onBrandSoft: AppColors.verdePastelColor,
    onSurface: AppColors.primaryColor,
    sheetInk: AppColors.textDarkColor,
    notificationGroupInk: AppColors.primaryColor,
    mutedInk: AppColors.mutedLightColor,
    pageTitle: AppColors.primaryColor,
    greetingPillFill: AppColors.accentColor,
    panelHeaderFill: AppColors.secondaryColor,
    panelBodyFill: AppColors.primaryColor,
    panelInk: AppColors.whiteColor,
    fieldFill: AppColors.lightField,
    fieldForeground: AppColors.textDarkColor,
    fieldHint: AppColors.primaryColor,
    fieldBorder: AppColors.transparentColor,
    nestedSurfaceFill: AppColors.lightCanvas,
    nestedFieldFill: AppColors.lightField,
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
    sectionHistoryInk: AppColors.sectionHistoryInk,
    headerChipFill: AppColors.secondaryColor,
    headerChipForeground: AppColors.verdePastelColor,
    headerBadgeFill: AppColors.secondaryColor,
    headerBadgeForeground: AppColors.accentColor,
    headerForeground: AppColors.whiteColor,
    navBackground: AppColors.secondaryColor,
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
    agendaSoftSurface: AppColors.verdePastelColor,
    agendaInkPositive: AppColors.agendaInkPositive,
    agendaInkAlert: AppColors.agendaInkAlert,
    agendaInkWarning: AppColors.agendaInkWarning,
    agendaInkMuted: AppColors.agendaInkMuted,
    agendaMonthDotSelected: AppColors.agendaMonthDotSelected,
    agendaEventTagInk: AppColors.textDarkColor,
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
    scriptSpeechInk: AppColors.secondaryColor,
    scriptNoteFill: Color.alphaBlend(
      AppColors.accentColor.withValues(alpha: .18),
      AppColors.lightCanvas,
    ),
    scriptActionFill: AppColors.primaryColor,
    scriptActionInk: AppColors.whiteColor,
    historyMediumIcon: AppColors.historyMediumIcon,
    historyPillAnswered: AppColors.historyPillAnswered,
    historyPillUnanswered: AppColors.historyPillUnanswered,
    historyPillAppointment: AppColors.historyPillAppointment,
    historyPillInk: AppColors.whiteColor,
    historyEffectivenessAnswered: AppColors.historyEffectivenessAnswered,
    historyEffectivenessUnanswered: AppColors.historyEffectivenessUnanswered,
  );

  static final AppPalette dark = AppPalette(
    brandFill: AppColors.primaryColor,
    brandDeep: AppColors.secondaryColor,
    onBrand: AppColors.whiteColor,
    onBrandSoft: AppColors.verdePastelColor,
    onSurface: AppColors.verdePastelColor,
    sheetInk: AppColors.whiteColor,
    notificationGroupInk: AppColors.whiteColor,
    mutedInk: AppColors.mutedDarkColor,
    pageTitle: AppColors.accentColor,
    greetingPillFill: AppColors.primaryColor,
    panelHeaderFill: AppColors.secondaryColor,
    panelBodyFill: AppColors.primaryColor,
    panelInk: AppColors.whiteColor,
    fieldFill: AppColors.darkField,
    fieldForeground: AppColors.whiteColor,
    fieldHint: AppColors.verdePastelColor,
    fieldBorder: AppColors.transparentColor,
    nestedSurfaceFill: AppColors.darkCanvas,
    nestedFieldFill: AppColors.darkField,
    nestedSurfaceInk: AppColors.whiteColor,
    chipFill: AppColors.secondaryColor,
    chipForeground: AppColors.verdePastelColor,
    chipSelectedFill: AppColors.verdePastelColor,
    chipSelectedForeground: AppColors.secondaryColor,
    chipBorder: AppColors.chipBorderDark,
    sectionFollowUp: AppColors.sectionFollowUp,
    sectionDiscovery: AppColors.sectionDiscovery,
    sectionScripts: AppColors.sectionScripts,
    sectionData: AppColors.sectionData,
    sectionHistory: AppColors.sectionHistory,
    sectionHistoryInk: AppColors.sectionHistoryInk,
    headerChipFill: AppColors.secondaryColor,
    headerChipForeground: AppColors.verdePastelColor,
    headerBadgeFill: AppColors.secondaryColor,
    headerBadgeForeground: AppColors.accentColor,
    headerForeground: AppColors.whiteColor,
    navBackground: AppColors.secondaryColor,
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
    agendaSoftSurface: AppColors.secondaryColor,
    agendaInkPositive: AppColors.agendaInkPositive,
    agendaInkAlert: AppColors.agendaInkAlert,
    agendaInkWarning: AppColors.agendaInkWarning,
    agendaInkMuted: AppColors.agendaInkMuted,
    agendaMonthDotSelected: AppColors.agendaMonthDotSelected,
    agendaEventTagInk: AppColors.textDarkColor,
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
    scriptSpeechFill: AppColors.secondaryColor,
    scriptSpeechInk: AppColors.verdePastelColor,
    scriptNoteFill: Color.alphaBlend(
      AppColors.accentColor.withValues(alpha: .18),
      AppColors.darkCanvas,
    ),
    scriptActionFill: AppColors.verdePastelColor,
    scriptActionInk: AppColors.secondaryColor,
    historyMediumIcon: AppColors.historyMediumIcon,
    historyPillAnswered: AppColors.historyPillAnsweredDark,
    historyPillUnanswered: AppColors.historyPillUnansweredDark,
    historyPillAppointment: AppColors.historyPillAppointmentDark,
    historyPillInk: AppColors.secondaryColor,
    historyEffectivenessAnswered: AppColors.historyEffectivenessAnswered,
    historyEffectivenessUnanswered: AppColors.historyEffectivenessUnanswered,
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
    Color? onBrandSoft,
    Color? onSurface,
    Color? sheetInk,
    Color? notificationGroupInk,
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
    Color? nestedFieldFill,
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
    Color? sectionHistoryInk,
    Color? headerChipFill,
    Color? headerChipForeground,
    Color? headerBadgeFill,
    Color? headerBadgeForeground,
    Color? headerForeground,
    Color? navBackground,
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
    Color? agendaSoftSurface,
    Color? agendaInkPositive,
    Color? agendaInkAlert,
    Color? agendaInkWarning,
    Color? agendaInkMuted,
    Color? agendaMonthDotSelected,
    Color? agendaEventTagInk,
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
    Color? scriptSpeechInk,
    Color? scriptNoteFill,
    Color? scriptActionFill,
    Color? scriptActionInk,
    Color? historyMediumIcon,
    Color? historyPillAnswered,
    Color? historyPillUnanswered,
    Color? historyPillAppointment,
    Color? historyPillInk,
    Color? historyEffectivenessAnswered,
    Color? historyEffectivenessUnanswered,
  }) => AppPalette(
    brandFill: brandFill ?? this.brandFill,
    brandDeep: brandDeep ?? this.brandDeep,
    onBrand: onBrand ?? this.onBrand,
    onBrandSoft: onBrandSoft ?? this.onBrandSoft,
    onSurface: onSurface ?? this.onSurface,
    sheetInk: sheetInk ?? this.sheetInk,
    notificationGroupInk: notificationGroupInk ?? this.notificationGroupInk,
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
    nestedFieldFill: nestedFieldFill ?? this.nestedFieldFill,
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
    sectionHistoryInk: sectionHistoryInk ?? this.sectionHistoryInk,
    headerChipFill: headerChipFill ?? this.headerChipFill,
    headerChipForeground: headerChipForeground ?? this.headerChipForeground,
    headerBadgeFill: headerBadgeFill ?? this.headerBadgeFill,
    headerBadgeForeground: headerBadgeForeground ?? this.headerBadgeForeground,
    headerForeground: headerForeground ?? this.headerForeground,
    navBackground: navBackground ?? this.navBackground,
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
    agendaSoftSurface: agendaSoftSurface ?? this.agendaSoftSurface,
    agendaInkPositive: agendaInkPositive ?? this.agendaInkPositive,
    agendaInkAlert: agendaInkAlert ?? this.agendaInkAlert,
    agendaInkWarning: agendaInkWarning ?? this.agendaInkWarning,
    agendaInkMuted: agendaInkMuted ?? this.agendaInkMuted,
    agendaMonthDotSelected:
        agendaMonthDotSelected ?? this.agendaMonthDotSelected,
    agendaEventTagInk: agendaEventTagInk ?? this.agendaEventTagInk,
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
    scriptSpeechInk: scriptSpeechInk ?? this.scriptSpeechInk,
    scriptNoteFill: scriptNoteFill ?? this.scriptNoteFill,
    scriptActionFill: scriptActionFill ?? this.scriptActionFill,
    scriptActionInk: scriptActionInk ?? this.scriptActionInk,
    historyMediumIcon: historyMediumIcon ?? this.historyMediumIcon,
    historyPillAnswered: historyPillAnswered ?? this.historyPillAnswered,
    historyPillUnanswered: historyPillUnanswered ?? this.historyPillUnanswered,
    historyPillAppointment:
        historyPillAppointment ?? this.historyPillAppointment,
    historyPillInk: historyPillInk ?? this.historyPillInk,
    historyEffectivenessAnswered:
        historyEffectivenessAnswered ?? this.historyEffectivenessAnswered,
    historyEffectivenessUnanswered:
        historyEffectivenessUnanswered ?? this.historyEffectivenessUnanswered,
  );

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color first, Color second) => Color.lerp(first, second, t)!;
    return AppPalette(
      brandFill: mix(brandFill, other.brandFill),
      brandDeep: mix(brandDeep, other.brandDeep),
      onBrand: mix(onBrand, other.onBrand),
      onBrandSoft: mix(onBrandSoft, other.onBrandSoft),
      onSurface: mix(onSurface, other.onSurface),
      sheetInk: mix(sheetInk, other.sheetInk),
      notificationGroupInk: mix(
        notificationGroupInk,
        other.notificationGroupInk,
      ),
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
      nestedFieldFill: mix(nestedFieldFill, other.nestedFieldFill),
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
      sectionHistoryInk: mix(sectionHistoryInk, other.sectionHistoryInk),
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
      navBackground: mix(navBackground, other.navBackground),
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
      agendaSoftSurface: mix(agendaSoftSurface, other.agendaSoftSurface),
      agendaInkPositive: mix(agendaInkPositive, other.agendaInkPositive),
      agendaInkAlert: mix(agendaInkAlert, other.agendaInkAlert),
      agendaInkWarning: mix(agendaInkWarning, other.agendaInkWarning),
      agendaInkMuted: mix(agendaInkMuted, other.agendaInkMuted),
      agendaMonthDotSelected: mix(
        agendaMonthDotSelected,
        other.agendaMonthDotSelected,
      ),
      agendaEventTagInk: mix(agendaEventTagInk, other.agendaEventTagInk),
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
      scriptSpeechInk: mix(scriptSpeechInk, other.scriptSpeechInk),
      scriptNoteFill: mix(scriptNoteFill, other.scriptNoteFill),
      scriptActionFill: mix(scriptActionFill, other.scriptActionFill),
      scriptActionInk: mix(scriptActionInk, other.scriptActionInk),
      historyMediumIcon: mix(historyMediumIcon, other.historyMediumIcon),
      historyPillAnswered: mix(historyPillAnswered, other.historyPillAnswered),
      historyPillUnanswered: mix(
        historyPillUnanswered,
        other.historyPillUnanswered,
      ),
      historyPillAppointment: mix(
        historyPillAppointment,
        other.historyPillAppointment,
      ),
      historyPillInk: mix(historyPillInk, other.historyPillInk),
      historyEffectivenessAnswered: mix(
        historyEffectivenessAnswered,
        other.historyEffectivenessAnswered,
      ),
      historyEffectivenessUnanswered: mix(
        historyEffectivenessUnanswered,
        other.historyEffectivenessUnanswered,
      ),
    );
  }
}
