import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('los archivos de UI del rediseño usan tokens de diseño', () {
    const guarded = <String>{
      'lib/presentation/screens/auth/login_screen.dart',
      'lib/presentation/widgets/auth/login_field.dart',
      'lib/presentation/widgets/auth/login_illustration.dart',
      'lib/presentation/widgets/app_bottom_sheet.dart',
      'lib/resources/styles/app_palette.dart',
      'lib/resources/styles/app_themes.dart',
      'lib/resources/styles/app_typography.dart',
      'lib/presentation/formatters/label_case.dart',
      'lib/presentation/widgets/home/home_header.dart',
      'lib/presentation/widgets/prospects/prospect_detail_widgets.dart',
    };
    final hardcodedColor = RegExp(r'Color\(0x|Color\.fromARGB|Color\.fromRGBO');
    final hardcodedFont = RegExp(r'fontFamily\s*:');
    final violations = <String>[];

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll('\\', '/');
      if (!guarded.contains(path)) continue;
      final source = entity.readAsStringSync();
      final definesTypography = path.endsWith('/app_typography.dart');
      final definesTheme = path.endsWith('/app_themes.dart');
      if (hardcodedColor.hasMatch(source) ||
          (!definesTypography &&
              !definesTheme &&
              hardcodedFont.hasMatch(source))) {
        violations.add(path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Usa tokens en: ${violations.join(', ')}',
    );
  });
}
