import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';

/// Ilustración de bienvenida del login.
///
/// Ocupa todo el espacio que le asigne su padre y no aporta altura intrínseca
/// (todos sus hijos están posicionados), de modo que la pantalla puede repartir
/// el alto disponible entre la ilustración y el formulario.
class LoginIllustration extends StatelessWidget {
  /// Separación superior del personaje respecto al alto total.
  static const double _characterTopFactor = 0.075;

  /// Alto del personaje respecto al alto total.
  static const double _characterHeightFactor = 0.38;

  const LoginIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    // `Align` reparte el espacio libre, así que la alineación vertical se
    // calcula para que el personaje quede a `_characterTopFactor` del borde
    // superior conservando su altura proporcional.
    final characterAlignment = Alignment(
      0,
      (2 * _characterTopFactor) / (1 - _characterHeightFactor) - 1,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset(
            'lib/resources/images/image 4.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            excludeFromSemantics: true,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.55, 1],
                colors: [
                  AppColors.loginBackground.withValues(alpha: 0),
                  AppColors.loginBackground,
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Align(
            alignment: characterAlignment,
            child: FractionallySizedBox(
              heightFactor: _characterHeightFactor,
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.asset(
                  'lib/resources/images/Frame.png',
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
