const _upperInitials = <String, String>{
  'a': 'A',
  'b': 'B',
  'c': 'C',
  'd': 'D',
  'e': 'E',
  'f': 'F',
  'g': 'G',
  'h': 'H',
  'i': 'I',
  'j': 'J',
  'k': 'K',
  'l': 'L',
  'm': 'M',
  'n': 'N',
  'ñ': 'Ñ',
  'o': 'O',
  'p': 'P',
  'q': 'Q',
  'r': 'R',
  's': 'S',
  't': 'T',
  'u': 'U',
  'v': 'V',
  'w': 'W',
  'x': 'X',
  'y': 'Y',
  'z': 'Z',
  'á': 'Á',
  'é': 'É',
  'í': 'Í',
  'ó': 'Ó',
  'ú': 'Ú',
  'ü': 'Ü',
};

String _capitalize(String value) {
  if (value.isEmpty) return value;
  final first = value.substring(0, 1);
  return '${_upperInitials[first] ?? first}${value.substring(1)}';
}

/// Convierte una etiqueta en mayúsculas a sentence case.
String labelCase(String value) {
  final normalized = value.trim().toLowerCase();
  return _capitalize(normalized);
}

/// Convierte un nombre a title case y conserva conectores en minúsculas.
String titleCase(String value) {
  const connectors = {'de', 'del', 'la', 'los', 'y'};
  final words = value.trim().toLowerCase().split(RegExp(r'\s+'));
  return words.indexed
      .map((entry) {
        final index = entry.$1;
        final word = entry.$2;
        return index > 0 && connectors.contains(word)
            ? word
            : _capitalize(word);
      })
      .join(' ');
}

/// Obtiene hasta [max] iniciales de un nombre.
String initials(String value, {int max = 2}) {
  if (max <= 0) return '';
  final words = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty);
  return words.take(max).map((word) {
    final initial = word.substring(0, 1).toLowerCase();
    return _upperInitials[initial] ?? initial;
  }).join();
}
