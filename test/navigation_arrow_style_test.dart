import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:callerapp_frontend/presentation/widgets/home/home_card_components.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_themes.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

Widget _app(Widget child, Brightness brightness) => MaterialApp(
  theme: AppThemes.build(brightness),
  home: Scaffold(body: child),
);

Container _arrowBacking(WidgetTester tester) {
  return tester.widget<Container>(
    find
        .descendant(
          of: find.byType(HomeCardArrow),
          matching: find.byType(Container),
        )
        .first,
  );
}

void main() {
  test('la paleta usa la flecha naranja de Inicio en ambos modos', () {
    expect(AppPalette.light.accentFill, AppColors.accentColor);
    expect(AppPalette.light.accentInk, AppColors.whiteColor);

    expect(AppPalette.dark.accentFill, AppColors.accentColor);
    expect(AppPalette.dark.accentInk, AppColors.whiteColor);
  });

  testWidgets('en modo claro la flecha de Inicio no cambia', (tester) async {
    await tester.pumpWidget(_app(const HomeCardArrow(), Brightness.light));
    final box = tester.widget<SizedBox>(
      find.descendant(
        of: find.byType(HomeCardArrow),
        matching: find.byType(SizedBox),
      ),
    );
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(box.width, AppSpacing.x10);
    expect(box.height, AppSpacing.x10);
    expect(_arrowBacking(tester).color, AppColors.whiteColor);
    expect(icon.icon, FluentIcons.arrow_square_up_right_24_filled);
    expect(icon.color, AppColors.accentColor);
  });

  testWidgets('en modo oscuro la flecha de Inicio conserva el acento', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const HomeCardArrow(), Brightness.dark));
    expect(_arrowBacking(tester).color, AppColors.whiteColor);
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, FluentIcons.arrow_square_up_right_24_filled);
    expect(icon.color, AppColors.accentColor);
  });
}
