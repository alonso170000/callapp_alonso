import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:callerapp_frontend/presentation/widgets/agenda/agenda_week_selector.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_themes.dart';
import 'package:callerapp_frontend/services/business_clock.dart';

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectContrast(
  String label,
  Color foreground,
  Color background,
  double minimum,
) {
  expect(
    _contrast(foreground, background),
    greaterThanOrEqualTo(minimum),
    reason: '$label debería alcanzar $minimum:1',
  );
}

void _checkSemanticPairs(AppPalette palette) {
  _expectContrast(
    'cuerpo de panel',
    palette.panelInk,
    palette.panelBodyFill,
    4.5,
  );
  _expectContrast('campo', palette.fieldForeground, palette.fieldFill, 4.5);
  _expectContrast(
    'encabezado de panel',
    palette.panelInk,
    palette.panelHeaderFill,
    4.5,
  );
  _expectContrast('aviso', palette.noticeInk, palette.noticeFill, 4.5);
  _expectContrast('peligro', palette.dangerInk, palette.dangerFill, 4.5);
  _expectContrast(
    'guion',
    palette.scriptSurfaceInk,
    palette.scriptSurfaceFill,
    4.5,
  );
  _expectContrast(
    'selección',
    palette.selectedForeground,
    palette.selectedFill,
    4.5,
  );
  _expectContrast('hoy', palette.todayForeground, palette.todayFill, 4.5);
  _expectContrast(
    'navegación',
    palette.navForeground,
    palette.navBackground,
    4.5,
  );
  _expectContrast(
    'navegación seleccionada',
    palette.navSelectedForeground,
    palette.navSelectedFill,
    3,
  );
  _expectContrast(
    'punto de actividad',
    palette.activityDot,
    palette.calendarSurface,
    3,
  );
}

void main() {
  test('la paleta HADA usa los tokens de marca en ambos modos', () {
    expect(AppPalette.light.pageTitle, AppColors.primaryColor);
    expect(AppPalette.dark.pageTitle, AppColors.accentColor);
    expect(AppPalette.light.panelBodyFill, AppColors.primaryColor);
    expect(AppPalette.dark.panelBodyFill, AppColors.darkCanvas);
    expect(AppPalette.light.fieldFill, AppColors.lightField);
    expect(AppPalette.dark.fieldFill, AppColors.darkField);
    expect(AppPalette.light.navBackground, AppColors.secondaryColor);
    expect(AppPalette.dark.navBackground, AppColors.secondaryColor);
  });

  test('las parejas semánticas conservan contraste legible', () {
    _checkSemanticPairs(AppPalette.light);
    _checkSemanticPairs(AppPalette.dark);
  });

  testWidgets('el tema oscuro expone la nueva paleta semántica', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.build(Brightness.dark),
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );
    final theme = Theme.of(context);
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, AppColors.verdePastelColor);
    expect(theme.colorScheme.onPrimary, AppColors.secondaryColor);
    expect(theme.colorScheme.surface, AppColors.darkSurface);
    expect(theme.scaffoldBackgroundColor, AppColors.darkCanvas);
    expect(AppPalette.of(context).panelBodyFill, AppPalette.dark.panelBodyFill);
  });

  testWidgets('el selector semanal distingue selección y fecha actual', (
    tester,
  ) async {
    final today = DateUtils.dateOnly(businessNow());
    final otherDay = today.weekday < DateTime.saturday
        ? today.add(const Duration(days: 1))
        : today.subtract(const Duration(days: 1));

    Widget app(DateTime selected) => MaterialApp(
      theme: AppThemes.build(Brightness.dark),
      home: Scaffold(
        body: AgendaWeekSelector(
          selectedDate: selected,
          activities: const [],
          onSelected: (_) {},
        ),
      ),
    );

    await tester.pumpWidget(app(today));
    final selected = tester.widget<Material>(
      find.byKey(const ValueKey('agenda-week-today')),
    );
    expect(selected.color, AppPalette.dark.selectedFill);

    await tester.pumpWidget(app(otherDay));
    final current = tester.widget<Material>(
      find.byKey(const ValueKey('agenda-week-today')),
    );
    expect(current.color, AppPalette.dark.todayFill);
    final shape = current.shape! as RoundedRectangleBorder;
    expect(shape.side.color, AppPalette.dark.todayBorder);
  });
}
