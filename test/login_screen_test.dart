import 'package:callerapp_frontend/presentation/screens/auth/login_screen.dart';
import 'package:callerapp_frontend/presentation/widgets/auth/login_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpLogin(
  WidgetTester tester, {
  Size size = const Size(412, 915),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: const LoginScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _maxScrollExtent(WidgetTester tester) {
  return tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .map((scrollable) => scrollable.position.maxScrollExtent)
      .fold(0, (maximum, extent) => extent > maximum ? extent : maximum);
}

void main() {
  testWidgets('Login stays light and fits a short screen without scrolling', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(theme: ThemeData.dark(), home: const LoginScreen()),
    );
    await tester.pumpAndSettle();

    final scaffoldContext = tester.element(find.byType(Scaffold));
    expect(Theme.of(scaffoldContext).brightness, Brightness.light);
    expect(_maxScrollExtent(tester), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login fits common phone heights without scrolling', (
    tester,
  ) async {
    for (final size in const [
      Size(360, 640),
      Size(360, 780),
      Size(393, 851),
      Size(412, 915),
    ]) {
      await _pumpLogin(tester, size: size);
      expect(_maxScrollExtent(tester), 0, reason: 'Alto de pantalla $size');
      expect(tester.takeException(), isNull, reason: 'Alto de pantalla $size');
    }
  });

  testWidgets('Login keeps the button clear of the bottom safe area', (
    tester,
  ) async {
    const size = Size(412, 915);
    tester.view.padding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.resetPadding);
    await _pumpLogin(tester, size: size);

    final button = find.widgetWithText(FilledButton, 'Ingresar');
    final buttonBottom = tester.getBottomLeft(button).dy;
    expect(buttonBottom, lessThanOrEqualTo(size.height - 24 - 24));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login keeps the illustration visible on very short screens', (
    tester,
  ) async {
    await _pumpLogin(tester, size: const Size(320, 400));

    final illustration = find.byType(LoginIllustration);
    expect(illustration, findsOneWidget);
    expect(tester.getSize(illustration).height, greaterThanOrEqualTo(150));
    expect(_maxScrollExtent(tester), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login tolerates large system text without overflow', (
    tester,
  ) async {
    await _pumpLogin(tester, size: const Size(360, 640), textScale: 1.6);
    expect(tester.takeException(), isNull);

    final button = find.widgetWithText(FilledButton, 'Ingresar');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('El usuario es obligatorio.'), findsOneWidget);
    expect(find.text('La contraseña es obligatoria.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login remains usable on a small screen with the keyboard open', (
    tester,
  ) async {
    await _pumpLogin(tester, size: const Size(320, 568));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    final button = find.widgetWithText(FilledButton, 'Ingresar');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('El usuario es obligatorio.'), findsOneWidget);
    expect(find.text('La contraseña es obligatoria.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Password visibility responds to input', (tester) async {
    await _pumpLogin(tester, size: const Size(360, 780));

    final toggle = find.byTooltip('Mostrar contraseña');
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    final password = tester.widget<TextField>(find.byType(TextField).last);
    expect(password.obscureText, isFalse);
    expect(tester.takeException(), isNull);
  });
}
