import 'package:callerapp_frontend/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/prospect_detail_screen.dart';

import 'package:go_router/go_router.dart';
import 'package:callerapp_frontend/presentation/screens/auth/login_screen.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/home_screen.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/search_screen.dart';
import 'package:callerapp_frontend/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:callerapp_frontend/services/onboarding_controller.dart';

/// Decide a qué ruta llevar al usuario tras cada cambio de navegación.
///
/// El onboarding de permisos tiene prioridad sobre la sesión: mientras no se
/// complete (o falte algún permiso requerido) no se entra a la app. Al
/// terminarlo se continúa a `/home` si hay sesión activa o a `/login` si no.
String? appRedirect({
  required String location,
  required bool onboardingCompleted,
  required bool authenticated,
}) {
  if (!onboardingCompleted) {
    return location == '/onboarding' ? null : '/onboarding';
  }
  if (location == '/onboarding') {
    return authenticated ? '/home' : '/login';
  }
  if (!authenticated && location != '/login') return '/login';
  if (authenticated && location == '/login') return '/home';
  return null;
}

final appRouter = GoRouter(
  initialLocation: '/login',
  refreshListenable: Listenable.merge([
    AuthService.instance,
    OnboardingController.instance,
  ]),
  redirect: (context, state) => appRedirect(
    location: state.matchedLocation,
    onboardingCompleted: OnboardingController.instance.completed,
    authenticated: AuthService.instance.isAuthenticated,
  ),

  // errorBuilder: (context, state) =>
  //     NotFoundScreen(onGoHome: () => context.go('/')),
  routes: [
    GoRoute(
      path: '/onboarding',
      name: OnboardingScreen.name,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/prospectos/:phone',
      builder: (context, state) {
        if (state.extra is ProspectDetailArguments) {
          final arguments = state.extra! as ProspectDetailArguments;
          return ProspectDetailScreen(
            prospect: arguments.prospect,
            sourceActivity: arguments.sourceActivity,
            callStarted: arguments.callStarted,
            callSuccessful: arguments.callSuccessful,
            callId: arguments.callId,
            initialContactMedium: arguments.initialContactMedium,
          );
        }
        if (state.extra is ProspectRecord) {
          return ProspectDetailScreen(prospect: state.extra! as ProspectRecord);
        }
        final matches = demoProspects.where(
          (p) => p.phone == state.pathParameters['phone'],
        );
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Prospecto')),
            body: const Center(child: Text('Prospecto no encontrado')),
          );
        }
        return ProspectDetailScreen(prospect: matches.first);
      },
    ),
    GoRoute(
      path: '/login',
      name: LoginScreen.name,
      builder: (context, state) => const LoginScreen(),
    ),
    // GoRoute(
    //   //url de la ruta
    //   path: '/',
    //   //nombre de la ruta (util para la nevegacion por nombre)
    //   name: SplashScreen.name,
    //   //es el widget que se mostrara cuando entremos en esta ruta
    //   builder: (context, state) => SplashScreen(),
    // ),

    // GoRoute(
    //   //url de la ruta
    //   path: '/',
    //   //nombre de la ruta (util para la nevegacion por nombre)
    //   name: LoginScreen.name,
    //   //es el widget que se mostrara cuando entremos en esta ruta
    //   builder: (context, state) => const LoginScreen(),
    // ),
    GoRoute(
      path: '/home',
      name: HomeScreen.name,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/buscar',
      name: SearchScreen.name,
      builder: (context, state) => const SearchScreen(),
    ),
  ],
);
