import 'package:flutter/material.dart';

import 'colors.dart';

class ProspectTagColors {
  static Color get client => AppColors.prospectTagClient;
  static Color get clientForeground => AppColors.prospectTagClientInk;
  static String _key(String value) =>
      value.trim().toLowerCase().replaceAll('ó', 'o').replaceAll('í', 'i');

  static bool isPriority(String value) =>
      {'caliente', 'tibio', 'frio', 'sin calificar'}.contains(_key(value));

  static Color priority(String value) => switch (_key(value)) {
    'caliente' => AppColors.prospectTagHot,
    'tibio' => AppColors.prospectTagWarm,
    _ => AppColors.prospectTagCold,
  };

  static Color status(String value) => switch (_key(value)) {
    'nuevo' => AppColors.prospectStatusNew,
    'negociacion' => AppColors.prospectStatusNegotiation,
    'cotizacion' => AppColors.prospectStatusQuote,
    'seguimiento' => AppColors.prospectStatusFollowUp,
    'validado' || 'contactado y validado' => AppColors.prospectStatusContacted,
    'venta realizada' => AppColors.prospectStatusSale,
    'atrasados' => AppColors.prospectStatusOverdue,
    'por eliminar' => AppColors.prospectStatusOverdueInk,
    _ => AppColors.homeWarmText,
  };

  static Color background(String value) => _key(value) == 'cliente'
      ? client
      : isPriority(value)
      ? priority(value)
      : status(value);
  static Color foreground(String value) => _key(value) == 'cliente'
      ? clientForeground
      : isPriority(value)
      ? switch (_key(value)) {
          'caliente' || 'frio' => AppColors.whiteColor,
          _ => AppColors.textDarkColor,
        }
      : AppColors.textDarkColor;
}
