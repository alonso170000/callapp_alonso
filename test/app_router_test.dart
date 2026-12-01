import 'package:callerapp_frontend/config/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appRedirect', () {
    test('lleva al onboarding mientras no se complete', () {
      expect(
        appRedirect(
          location: '/login',
          onboardingCompleted: false,
          authenticated: false,
        ),
        '/onboarding',
      );
      expect(
        appRedirect(
          location: '/home',
          onboardingCompleted: false,
          authenticated: true,
        ),
        '/onboarding',
      );
    });

    test('no redirige si ya está en el onboarding pendiente', () {
      expect(
        appRedirect(
          location: '/onboarding',
          onboardingCompleted: false,
          authenticated: false,
        ),
        isNull,
      );
    });

    test('al terminar el onboarding continúa según la sesión', () {
      expect(
        appRedirect(
          location: '/onboarding',
          onboardingCompleted: true,
          authenticated: true,
        ),
        '/home',
      );
      expect(
        appRedirect(
          location: '/onboarding',
          onboardingCompleted: true,
          authenticated: false,
        ),
        '/login',
      );
    });

    test('protege las rutas privadas sin sesión', () {
      expect(
        appRedirect(
          location: '/home',
          onboardingCompleted: true,
          authenticated: false,
        ),
        '/login',
      );
    });

    test('con sesión activa evita quedarse en el login', () {
      expect(
        appRedirect(
          location: '/login',
          onboardingCompleted: true,
          authenticated: true,
        ),
        '/home',
      );
    });

    test('sin cambios cuando la ruta y la sesión coinciden', () {
      expect(
        appRedirect(
          location: '/home',
          onboardingCompleted: true,
          authenticated: true,
        ),
        isNull,
      );
      expect(
        appRedirect(
          location: '/login',
          onboardingCompleted: true,
          authenticated: false,
        ),
        isNull,
      );
    });
  });
}
