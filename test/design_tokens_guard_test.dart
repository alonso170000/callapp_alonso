import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('los archivos de UI del rediseño usan tokens de diseño', () {
    const guarded = <String>{
      'lib/presentation/screens/auth/login_screen.dart',
      'lib/presentation/widgets/auth/login_field.dart',
      'lib/presentation/widgets/auth/login_illustration.dart',
      'lib/presentation/widgets/button_widget.dart',
      'lib/presentation/widgets/textfield_widget.dart',
      'lib/presentation/widgets/card_widget.dart',
      'lib/presentation/widgets/app_bottom_sheet.dart',
    };
    final forbidden = RegExp(
      r'Color\(0x|Color\.fromARGB|Color\.fromRGBO|fontFamily\s*:',
    );
    final violations = <String>[];

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll('\\', '/');
      if (!guarded.contains(path)) continue;
      if (forbidden.hasMatch(entity.readAsStringSync())) violations.add(path);
    }

    expect(
      violations,
      isEmpty,
      reason: 'Usa tokens en: ${violations.join(', ')}',
    );
  });
}
