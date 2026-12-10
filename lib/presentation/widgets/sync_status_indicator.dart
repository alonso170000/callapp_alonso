import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({
    super.key,
    required this.pendingCount,
    required this.conflictCount,
    required this.syncing,
    required this.onConflicts,
    required this.onPending,
  });

  final int pendingCount;
  final int conflictCount;
  final bool syncing;
  final VoidCallback onConflicts;
  final VoidCallback onPending;

  @override
  Widget build(BuildContext context) {
    if (pendingCount == 0 && conflictCount == 0) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    final hasConflicts = conflictCount > 0;
    final title = hasConflicts
        ? '$conflictCount ${conflictCount == 1 ? 'conflicto requiere' : 'conflictos requieren'} atención'
        : syncing
        ? 'Sincronizando cambios…'
        : '$pendingCount ${pendingCount == 1 ? 'cambio pendiente' : 'cambios pendientes'}';
    return Semantics(
      container: true,
      label: title,
      child: Card(
        color: hasConflicts ? colors.errorContainer : colors.primaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x3),
          child: Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (syncing)
                SizedBox.square(
                  dimension: AppSpacing.icon20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  hasConflicts
                      ? Icons.sync_problem_rounded
                      : Icons.cloud_upload_outlined,
                  color: hasConflicts
                      ? colors.onErrorContainer
                      : colors.onPrimaryContainer,
                ),
              Text(
                title,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w800,
                  color: hasConflicts
                      ? colors.onErrorContainer
                      : colors.onPrimaryContainer,
                ),
              ),
              if (hasConflicts)
                AppPressBounce(
                  child: TextButton(
                    onPressed: onConflicts,
                    child: const Text('REVISAR'),
                  ),
                )
              else if (pendingCount > 0)
                AppPressBounce(
                  child: TextButton(
                    onPressed: onPending,
                    child: const Text('VER'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
