import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/presentation/models/prospect_history_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_detail_widgets.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';

class ProspectEmailHistoryPanel extends StatelessWidget {
  const ProspectEmailHistoryPanel({
    super.key,
    required this.emails,
    this.error,
    this.onRetry,
  });
  final List<ProspectEmailHistoryEntry> emails;
  final String? error;
  final VoidCallback? onRetry;

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}\n${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return ProspectDetailPanel(
      title: 'Historial de correos',
      headerColor: palette.panelBodyFill,
      bodyColor: palette.panelBodyFill,
      nested: true,
      initiallyExpanded: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x2),
        decoration: BoxDecoration(
          color: palette.nestedSurfaceFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: error != null
            ? Column(
                children: [
                  Text(error!),
                  if (onRetry != null)
                    AppPressBounce(
                      child: TextButton(
                        onPressed: onRetry,
                        child: const Text('Reintentar'),
                      ),
                    ),
                ],
              )
            : emails.isEmpty
            ? Text(
                'Aún no se han enviado correos.',
                style: AppTypography.body.copyWith(
                  color: palette.nestedSurfaceInk,
                ),
              )
            : Column(
                children: emails
                    .map(
                      (email) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.x3),
                          decoration: BoxDecoration(
                            color: palette.nestedFieldFill,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radius12,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.mail_outline,
                                color: palette.onSurface,
                                size: AppSpacing.icon20,
                              ),
                              const SizedBox(width: AppSpacing.x2),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      labelCase(email.templateName),
                                      style: AppTypography.bodyStrong.copyWith(
                                        color: palette.onSurface,
                                      ),
                                    ),
                                    Text(
                                      email.description,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: palette.nestedSurfaceInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.x2),
                              Text(
                                _date(email.sentAt),
                                textAlign: TextAlign.end,
                                style: AppTypography.caption.copyWith(
                                  color: palette.mutedInk,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }
}
