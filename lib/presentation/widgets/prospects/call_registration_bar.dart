import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_bottom_sheet.dart';

/// Recordatorio discreto para que el vendedor registre el resultado de una
/// llamada que ya se realizó fuera de la app. No muestra cronómetro ni
/// acciones de "finalizar" porque la llamada no se origina en CallerApp.
class CallRegistrationBar extends StatelessWidget {
  const CallRegistrationBar({
    super.key,
    required this.name,
    required this.onRegister,
    this.onDiscard,
  });

  final String name;
  final VoidCallback onRegister;
  final VoidCallback? onDiscard;

  Future<void> _confirmDiscard(BuildContext context) async {
    final discard = await showAppConfirmationSheet(
      context: context,
      title: 'Descartar llamada',
      message: '¿Deseas descartar esta llamada sin registrarla?',
      secondaryLabel: 'CANCELAR',
      primaryLabel: 'DESCARTAR',
    );
    if (discard == true) onDiscard?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    const gap = AppSpacing.x2;
    return Material(
      color: palette.callbar,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.all(gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.phone_in_talk, color: palette.onBrand),
              SizedBox(width: gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'LLAMADA CON ${name.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: palette.onBrand,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Registra el resultado cuando termines.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        color: palette.onBrand,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDiscard != null)
                AppPressBounce(
                  child: IconButton(
                    tooltip: 'Descartar llamada',
                    onPressed: () => _confirmDiscard(context),
                    icon: Icon(Icons.delete_outline, color: palette.onBrand),
                  ),
                ),
              const SizedBox(width: AppSpacing.x1),
              AppPressBounce(
                child: FilledButton.icon(
                  onPressed: onRegister,
                  icon: const Icon(
                    Iconsax.note_1_copy,
                    size: AppSpacing.icon16,
                  ),
                  label: const Text('REGISTRAR'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.onBrand,
                    foregroundColor: palette.callbar,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
