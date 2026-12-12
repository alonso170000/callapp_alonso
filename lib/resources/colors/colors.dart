import 'package:flutter/material.dart';

class AppColors {
  // --- Paleta de marca HADA (docs/ColoresCallApp.txt) ---
  static const Color primaryColor = Color(0xFF05645F);
  static const Color secondaryColor = Color(0xFF033F3F);
  static const Color accentColor = Color(0xFFD98121);
  static const Color verdePastelColor = Color(0xFFD4F5EA);
  static const Color lightCanvas = Color(0xFFFFFFFF);
  static const Color lightField = Color(0xFFE4E4E4);
  static const Color darkCanvas = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF111111);
  static const Color darkField = Color(0xFF282828);
  static const Color destructiveColor = Color(0xFF9F4C4C);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color textDarkColor = Color(0xFF000000);
  static const Color leadAvatarSurface = Color(0xFF0B4F48);

  // Tonos auxiliares verificados de la capa semántica HADA.
  static const Color mutedLightColor = Color(0xB305645F);
  static const Color mutedDarkColor = Color(0xFFB8C7C4);
  static const Color fieldHintLight = Color(0xFF6F6F6F);
  static const Color fieldHintDark = Color(0xFFA3A3A3);
  static const Color chipBorderDark = Color(0xFF04403C);
  static const Color sectionFollowUp = Color(0xFF95E8FF);
  static const Color sectionDiscovery = Color(0xFF9AFF95);
  static const Color sectionScripts = Color(0xFFFCFFA2);
  static const Color sectionData = Color(0xFFFF98AE);
  static const Color sectionHistory = Color(0xFFDAA0F0);
  static const Color sectionHistoryInk = Color(0xFF66317A);
  static const Color activityDot = Color(0xFF368774);
  static const Color fieldErrorDark = Color(0xFFF3C9C9);
  static const Color panelSyncAlertDark = Color(0xFFFFD1D1);

  // Paleta compartida de los guiones de llamada.
  static const Color scriptPanel = Color(0xFF786B20);
  static const Color scriptBackground = Color(0xFFFFFBC6);
  static const Color scriptSpeech = Color.fromARGB(255, 255, 247, 158);
  static const Color scriptNote = Color.fromARGB(255, 150, 134, 43);
  static const Color scriptServiceHeader = Color(0xFF62352D);
  static const Color scriptHeading = Color(0xFF665000);
  static const Color scriptPositive = Color(0xFF006B4F);
  static const Color scriptNegative = Color(0xFFB42336);
  static const Color scriptBlue = Color(0xFF0056C9);
  static const Color scriptCyan = Color(0xFF009FB7);
  static const Color scriptAction = Color(0xFF008A98);
  static const Color scriptBenefits = Color(0xFFA9F6AC);
  static const Color scriptIncludes = Color(0xFF9BF5EB);
  static const Color scriptCheck = Color(0xFF006B61);
  static const Color scriptBenefitText = Color(0xFF243C32);
  static const Color scriptNoteText = Color(0xFFFFFBC6);

  // Colores semánticos del historial de interacciones.
  static const Color historyMediumIcon = Color(0xFFD98121);
  static const Color historyPillAnswered = Color(0xFF57A284);
  static const Color historyPillAnsweredDark = Color(0xFF5CC49B);
  static const Color historyPillUnanswered = Color(0xFF9F4C4C);
  static const Color historyPillUnansweredDark = Color(0xFFE57575);
  static const Color historyPillAppointment = Color(0xFF439FA9);
  static const Color historyPillAppointmentDark = Color(0xFF4AC4D2);
  static const Color historyEffectivenessAnswered = Color(0xFF42DE4D);
  static const Color historyEffectivenessUnanswered = Color(0xFFFF5757);

  // Paleta de la agenda.
  static const Color agendaInkPositive = Color(0xFF92FFB2);
  static const Color agendaInkAlert = Color(0xFFFFAB9F);
  static const Color agendaInkWarning = Color(0xFFFFF582);
  static const Color agendaInkMuted = Color(0xFFDDDDDD);
  static const Color agendaMonthDotSelected = Color(0xFFF8DB9D);
  static const Color agendaStatusPending = Color(0xFFFFF582);
  static const Color agendaStatusCompleted = homeGreenCard;
  static const Color agendaStatusOverdue = homeRedSection;
  static const Color agendaStatusCancelled = Color(0xFFB7D1CB);

  static const Color lightAlternateSurface = Color(0xFFD4F5EA);
  static const Color darkPrimaryInk = Color(0xFF7FD1C7);
  static const Color loginBackground = Color(0xFFB0EADF);
  static const Color loginField = lightField;
  static const Color transparentColor = Color(0x00000000);

  static const Color backgroundColor = darkCanvas;
  static const Color textPrimaryColor = Color(0xFFFFFFFF);
  static const Color textSecondaryColor = Color.fromRGBO(229, 229, 229, 1);

  static const Color googleRed = Color(0xFFDB4437);
  static const Color textMutedColor = Color(0x73000000);

  // Paleta principal para la pantalla Home.
  static const Color homeBackground = Color(0xFFDDF9F1);
  static const Color homeDeepTeal = Color(0xFF00756B);
  static const Color agendaProspectBackground = Color(0xFF004A43);
  static const Color homeWarmText = Color(0xFFFFD982);
  static const Color homeGreenCard = Color(0xFF85F5A6);
  static const Color homeYellowCard = Color(0xFFFFF47A);
  static const Color homeOrangeSection = Color(0xFFFFD391);
  static const Color homeActivityOverdue = Color(0xFFE5342B);
  static const Color homeActivityPending = Color.fromARGB(255, 255, 248, 152);
  static const Color homeBlueSection = Color(0xFF64D7EA);
  static const Color homeRedSection = Color(0xFFFF9CA2);
  static const Color homeBadge = Color(0xFFF2FF81);
  static const Color homeGreenToday = Color.fromARGB(255, 185, 237, 220);
  static const Color homeNotificationBadge = Color(0xFFD70016);

  // Colores semánticos de los estatus de prospecto. Se usan en las etiquetas
  // de las tarjetas y en los chips de estatus de Mis prospectos.
  static const Color prospectStatusNew = Color(0xFF4DD8FF);
  static const Color prospectStatusNegotiation = Color(0xFFFFA389);
  static const Color prospectStatusQuote = Color(0xFFB69AFF);
  static const Color prospectStatusFollowUp = Color(0xFFFFFCA8);
  static const Color prospectStatusContacted = Color(0xFFF8A5FF);
  static const Color prospectStatusSale = Color(0xFF9BFF92);
  static const Color prospectStatusOverdue = Color(0xFFFFA3A6);
  static const Color prospectStatusOverdueInk = Color.fromARGB(
    255,
    233,
    233,
    233,
  );
  static const Color prospectTagReactivation = Color(0xFF116DF6);
  static const Color prospectTagReactivationInk = Color(0xFFFFFFFF);
  static const Color prospectTagWarm = Color(0xFFFFB730);
  static const Color prospectTagHot = Color(0xFFFF535C);
  static const Color prospectTagCold = Color(0xFF25C3E0);
  static const Color prospectTagSchedule = Color(0xFF95FFE1);
  static const Color prospectTagOverdue = Color(0xFFFF9FA4);
  static const Color prospectTagClient = Color(0xFFFFD343);
  static const Color prospectTagClientInk = Color(0xFF332600);
  static const Color prospectClientAvatarBorder = Color(0xFFFFD86B);
  static const Color prospectActionCall = Color.fromARGB(255, 255, 221, 119);
  static const Color prospectActionMessage = Color(0xFF64FF98);
  static const Color prospectActionFacebook = Color.fromARGB(
    255,
    102,
    217,
    255,
  );
  static const Color prospectActionWhastapp = Color.fromARGB(255, 55, 245, 125);
  static const Color prospectActionMail = Color.fromARGB(255, 221, 170, 255);
  static const Color prospectActionOptions = Color(0xFFB0E4DB);

  // Paleta compartida por la bandeja de notificaciones.
  static const Color notificationFollowUp = Color(0xFFE34BB4);
  static const Color notificationFollowUpIcon = Color(0xFF89F293);
  static const Color notificationVisit = Color(0xFF38C4E8);
  static const Color notificationVisitIcon = Color(0xFFFFDC7B);
  static const Color notificationAssignment = Color(0xFF7DE8FF);
  static const Color notificationAssignmentTag = Color(0xFFB9F4FF);
  static const Color notificationTitleVisit = Color(0xFFFF8E8E);
  static const Color notificationTagVisit = Color(0xFFFF9C9C);
  static const Color notificationOverdueTag = Color(0xFFFF9FA4);
  static const Color notificationOverdueTitle = Color(0xFFFF8E8E);
  static const Color notificationDateTimeTag = Color(0xFF9CECF1);
  static const Color notificationMediumCall = Color(0xFFFFE75C);
  static const Color notificationMediumWhatsapp = Color(0xFF55F394);
  static const Color notificationMediumFacebook = Color(0xFF68DFF2);
  static const Color notificationMediumEmail = Color(0xFFE58BE8);
  static const Color notificationUnread = Color(0xFF78F0A1);
  static const Color notificationDismissBackground = Color(0xFFB94D52);
  static const Color notificationTagTeal = Color(0xFF8EF3EE);
  static const Color notificationDoneIcon = Color(0xFF8C9297);
  static const Color noticeActionFill = Color(0xFF4AA3AD);
  static const Color noticePrimaryActionFill = Color(0xFF0096CD);
  static const Color noticePrimaryActionDoneFill = Color(0xFF5A7DC3);
  static const Color noticePrimaryActionDoneInk = Color(0xFFAAEDFF);

  // Paleta compartida por el detalle del prospecto y sus formularios. Estos
  // colores no dependen del brillo del tema: son las "hojas" claras sobre las
  // que se leen los formularios en claro y en oscuro.
  static const Color prospectFollowUpHeader = Color(0xFF21758C);
  static const Color prospectCallHeader = Color(0xFF195768);
  static const Color prospectFormField = Color(0xFF398FA3);
  static const Color prospectFormFieldText = Color(0xFFFFFFFF);
  static const Color prospectFormEditor = Color(0xFFC7F7FF);
  static const Color prospectFormNotice = Color(0xFF983F3F);
  static const Color prospectDataField = Color(0xFFAD393E);
  static const Color prospectHistoryHeader = Color(0xFF713080);
  static const Color prospectHistoryField = Color(0xFF9139A8);
  // Resultados de llamadas del historial del prospecto.
  static const Color prospectCallAnswered = Color(0xFF43C756);
  static const Color prospectCallUnanswered = Color(0xFFF04C55);
  static const Color prospectCallHighlight = Color(0xFFFFEF86);

  // Paleta compartida por las secciones del formulario de discovery.
  static const Color discoveryHeader = Color(0xFF438E72);
  static const Color discoveryPanel = Color(0xFFADFAC4);
  static const Color discoveryField = Color(0xFF38A58B);
  static const Color discoveryFieldSelected = Color(0xFF287965);
  static const Color discoveryFieldText = Color(0xFFFFFFFF);
  static const Color discoveryFieldHint = Color(0xB3FFFFFF);
  static const Color discoverySave = Color(0xFF4CA382);
  static const Color discoveryCancel = Color(0xFFB5484D);
  static const Color discoveryToggleOnThumb = Color(0xFFA8F7D3);
  static const Color discoveryToggleOffThumb = Color(0xFFFFB1B1);

  // Paleta principal para la pantalla Profile.
  static const Color profileDatos = Color.fromRGBO(186, 248, 157, 1);
  static const Color profileSincronizacion = Color.fromRGBO(157, 248, 227, 1);
  static const Color profileNotificaciones = Color.fromRGBO(248, 236, 157, 1);
  static const Color profileConfiguracion = Color.fromRGBO(242, 176, 255, 1);

  static const Color fieldError = Color(0xFFFF8A9B);
  static const Color fieldErrorStrong = Color(0xFFFF5F78);
  static const Color fieldErrorSoft = Color(0xFFFFA0AE);
}
