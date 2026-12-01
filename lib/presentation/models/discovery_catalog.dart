class DiscoveryCatalog {
  const DiscoveryCatalog._();

  static const List<String> purposes = [
    'Vivienda',
    'Inversión',
    'Segunda residencia',
    'Retiro',
    'Negocio',
    'Renta vacacional',
    'Solo para madurar su dinero y revender',
  ];

  static const List<String> locations = ['Quintana Roo', 'Yucatán'];

  static const List<String> keyFactors = [
    'Plusvalía',
    'Precio',
    'Seguridad',
    'Ubicación',
    'Amenidades',
    'Cercanía al mar',
    'Exclusividad',
    'Cuidado del medio ambiente',
    'Certeza jurídica',
    'Retorno de inversión',
    'Otro',
  ];

  static const List<String> participants = [
    'Pareja',
    'Padres',
    'Socio',
    'Familia',
    'Asesor',
    'Solo decide él/ella',
    'Otro',
  ];

  static const Map<String, String> _keyFactorCodes = {
    'Plusvalía': 'plusvalia',
    'Precio': 'precio',
    'Seguridad': 'seguridad',
    'Ubicación': 'ubicacion',
    'Amenidades': 'amenidades',
    'Cercanía al mar': 'cercania_al_mar',
    'Exclusividad': 'exclusividad',
    'Cuidado del medio ambiente': 'medio_ambiente',
    'Certeza jurídica': 'certeza_juridica',
    'Retorno de inversión': 'retorno_inversion',
    'Otro': 'otro',
  };

  static const Map<String, String> _participantCodes = {
    'Pareja': 'pareja',
    'Padres': 'padres',
    'Socio': 'socio',
    'Familia': 'familia',
    'Asesor': 'asesor',
    'Solo decide él/ella': 'solo',
    'Otro': 'otro',
  };

  static const Map<String, List<String>> _purposeAliases = {
    'Vivienda': ['casa habitacion'],
    'Inversión': [],
    'Segunda residencia': [
      'segunda_residencia',
      'segunda casa',
      'casa de descanso',
      'descanso',
    ],
    'Retiro': ['jubilacion'],
    'Negocio': ['comercial'],
    'Renta vacacional': ['renta_vacacional', 'renta', 'airbnb'],
    'Solo para madurar su dinero y revender': [
      'solo_para_madurar_su_dinero_y_revender',
      'madurar su dinero y revender',
      'madurar dinero y revender',
      'revender',
    ],
  };

  static const Map<String, List<String>> _keyFactorAliases = {
    'Cercanía al mar': [
      'cercania al mar',
      'cercania del mar',
      'cerca del mar',
      'cercania mar',
    ],
    'Cuidado del medio ambiente': [
      'medio ambiente',
      'cuidado medio ambiente',
      'cuidado del medio ambiente',
      'ecologia',
      'ecologico',
    ],
    'Certeza jurídica': ['certeza juridica', 'certeza legal'],
    'Retorno de inversión': [
      'retorno de inversion',
      'retorno de la inversion',
      'retorno inversion',
      'roi',
    ],
  };

  static const Map<String, List<String>> _participantAliases = {
    'Solo decide él/ella': [
      'solo',
      'solo decide',
      'solo decide el',
      'solo decide ella',
      'solo decide el/ella',
      'decide solo',
      'solo el',
      'solo ella',
    ],
  };

  static const Map<String, List<String>> _locationAliases = {
    'Quintana Roo': ['quintana_roo'],
    'Yucatán': ['yucatan'],
  };

  static String normalize(Object? value) {
    var text = value?.toString().toLowerCase() ?? '';
    const replacements = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
      '_': ' ',
      '-': ' ',
    };
    for (final entry in replacements.entries) {
      text = text.replaceAll(entry.key, entry.value);
    }
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String? purposeLabel(Object? raw) =>
      _label(raw, purposes, aliases: _purposeAliases);

  static String? keyFactorLabel(Object? raw) => _label(
    raw,
    keyFactors,
    codes: _keyFactorCodes,
    aliases: _keyFactorAliases,
  );

  static String? keyFactorCode(String label) =>
      _code(label, _keyFactorCodes, _keyFactorAliases) ?? normalize(label);

  static String? participantLabel(Object? raw) => _label(
    raw,
    participants,
    codes: _participantCodes,
    aliases: _participantAliases,
  );

  static String? participantCode(String label) =>
      _code(label, _participantCodes, _participantAliases);

  static String? locationLabel(Object? raw) =>
      _label(raw, locations, aliases: _locationAliases);

  static String? _label(
    Object? raw,
    List<String> labels, {
    Map<String, String> codes = const {},
    Map<String, List<String>> aliases = const {},
  }) {
    final normalized = normalize(raw);
    if (normalized.isEmpty) return null;
    for (final label in labels) {
      final candidates = <String>[label, ?codes[label], ...?aliases[label]];
      if (candidates.any((candidate) => normalize(candidate) == normalized)) {
        return label;
      }
    }
    return null;
  }

  static String? _code(
    String value,
    Map<String, String> codes,
    Map<String, List<String>> aliases,
  ) {
    final label = _label(
      value,
      codes.keys.toList(growable: false),
      codes: codes,
      aliases: aliases,
    );
    return label == null ? null : codes[label];
  }
}
