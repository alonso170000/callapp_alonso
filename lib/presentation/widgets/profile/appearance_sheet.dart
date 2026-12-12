import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';
import 'package:callerapp_frontend/services/appearance_controller.dart';
import 'package:flutter/material.dart';

class AppearanceSheet extends StatelessWidget {
  const AppearanceSheet({super.key, required this.controller});
  final AppearanceController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final palette = AppPalette.of(context);
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Apariencia',
                textAlign: TextAlign.center,
                style: sheetHeadingStyle.copyWith(color: palette.sheetInk),
              ),
              const SizedBox(height: AppSpacing.x4),
              if (controller.error != null) ...[
                Text(
                  controller.error!,
                  style: AppTypography.body.copyWith(
                    color: palette.fieldErrorInk,
                  ),
                ),
                AppPressBounce(
                  enabled: !controller.saving,
                  child: TextButton(
                    onPressed: controller.saving ? null : controller.reload,
                    child: const Text('Reintentar'),
                  ),
                ),
              ],
              for (final value in AppAppearance.values)
                ListTile(
                  enabled: !controller.saving && !controller.loading,
                  leading: Icon(switch (value) {
                    AppAppearance.light => Icons.light_mode_outlined,
                    AppAppearance.dark => Icons.dark_mode_outlined,
                    AppAppearance.system => Icons.brightness_auto_outlined,
                  }, color: palette.brandFill),
                  title: Text(
                    value.label,
                    style: AppTypography.cardTitle.copyWith(
                      color: palette.sheetInk,
                    ),
                  ),
                  trailing: controller.appearance == value
                      ? Icon(Icons.check_rounded, color: palette.accentFill)
                      : null,
                  onTap: () async {
                    try {
                      await controller.select(value);
                    } on AppearanceException {
                      return;
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
