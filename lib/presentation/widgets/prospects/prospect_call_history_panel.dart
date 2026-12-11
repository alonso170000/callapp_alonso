import 'package:callerapp_frontend/presentation/models/call_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_history_models.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_detail_widgets.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ProspectCallEffectivenessCard extends StatelessWidget {
  const ProspectCallEffectivenessCard({super.key, required this.summary});

  final ProspectCallSummary summary;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final totalLabel = summary.total == 1
        ? '1 llamada registrada'
        : '${summary.total} llamadas registradas';
    return Semantics(
      label:
          'Llamadas contestadas: ${summary.answered} de ${summary.total}, '
          '${summary.answeredPercent} por ciento. No contestadas: '
          '${summary.unanswered} de ${summary.total}, '
          '${summary.unansweredPercent} por ciento.',
      excludeSemantics: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x3),
        decoration: BoxDecoration(
          color: palette.nestedFieldFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: AppSpacing.icon40,
                  height: AppSpacing.icon40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentColor,
                  ),
                  child: const Icon(
                    Iconsax.call_calling_copy,
                    size: AppSpacing.icon20,
                    color: AppColors.whiteColor,
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Resumen de llamadas',
                          style: AppTypography.cardTitle.copyWith(
                            fontWeight: FontWeight.w700,
                            color: palette.nestedSurfaceInk,
                          ),
                        ),
                      ),
                      Text(
                        totalLabel,
                        style: AppTypography.caption.copyWith(
                          color: palette.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x3),
            Row(
              children: [
                Expanded(
                  child: _CallCounter(
                    value: summary.answered,
                    label: 'Contestó',
                    color: palette.historyEffectivenessAnswered,
                    labelColor: palette.nestedSurfaceInk,
                  ),
                ),
                Expanded(
                  child: _CallCounter(
                    value: summary.unanswered,
                    label: 'No contestó',
                    color: palette.historyEffectivenessUnanswered,
                    labelColor: palette.nestedSurfaceInk,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${summary.answeredPercent}%',
                  style: AppTypography.caption.copyWith(
                    color: palette.mutedInk,
                  ),
                ),
                Text(
                  '${summary.unansweredPercent}%',
                  style: AppTypography.caption.copyWith(
                    color: palette.mutedInk,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x1),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: AppSpacing.x2,
                child: summary.isEmpty
                    ? ColoredBox(color: palette.nestedSurfaceFill)
                    : Row(
                        children: [
                          if (summary.answered > 0)
                            Expanded(
                              flex: summary.answered,
                              child: SizedBox.expand(
                                key: ValueKey('call-summary-answered-bar'),
                                child: ColoredBox(
                                  color: palette.historyEffectivenessAnswered,
                                ),
                              ),
                            ),
                          if (summary.unanswered > 0)
                            Expanded(
                              flex: summary.unanswered,
                              child: SizedBox.expand(
                                key: ValueKey('call-summary-unanswered-bar'),
                                child: ColoredBox(
                                  color: palette.historyEffectivenessUnanswered,
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CallCounter extends StatelessWidget {
  const _CallCounter({
    required this.value,
    required this.label,
    required this.color,
    required this.labelColor,
  });

  final int value;
  final String label;
  final Color color;
  final Color labelColor;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('$value', style: AppTypography.headline.copyWith(color: color)),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: AppTypography.label.copyWith(color: labelColor),
        ),
      ),
    ],
  );
}

class ProspectCallHistoryPanel extends StatelessWidget {
  const ProspectCallHistoryPanel({
    super.key,
    required this.calls,
    required this.loading,
    this.error,
    this.onRetry,
    this.initiallyExpanded = true,
  });

  final List<ProspectCallRecord> calls;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return ProspectDetailPanel(
      title: 'Efectividad de contactos',
      headerColor: palette.panelBodyFill,
      bodyColor: palette.panelBodyFill,
      nested: true,
      initiallyExpanded: initiallyExpanded,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x2),
        decoration: BoxDecoration(
          color: palette.nestedSurfaceFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: _content(palette),
      ),
    );
  }

  Widget _content(AppPalette palette) {
    if (loading) {
      return const SizedBox(
        height: 90,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        ),
      );
    }
    if (error != null) {
      return Column(
        children: [
          Text(
            error!,
            style: AppTypography.body.copyWith(color: palette.nestedSurfaceInk),
          ),
          if (onRetry != null)
            AppPressBounce(
              child: TextButton(
                onPressed: onRetry,
                child: const Text('Reintentar'),
              ),
            ),
        ],
      );
    }
    if (calls.isEmpty) {
      return Text(
        'Aún no se han registrado llamadas.',
        style: AppTypography.body.copyWith(color: palette.nestedSurfaceInk),
      );
    }
    return ProspectCallEffectivenessCard(
      summary: ProspectCallSummary.fromRecords(calls),
    );
  }
}
