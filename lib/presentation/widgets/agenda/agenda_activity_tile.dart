import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/resources/colors/prospect_tag_colors.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/reactivation_tag.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_tag.dart';

class AgendaActivityTile extends StatelessWidget {
  final AgendaActivity activity;
  final VoidCallback onTap;

  const AgendaActivityTile({
    super.key,
    required this.activity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final statusColor = switch (activity.status) {
      AgendaStatus.completed => palette.agendaInkPositive,
      AgendaStatus.overdue => palette.agendaInkAlert,
      AgendaStatus.pending => palette.agendaInkWarning,
      AgendaStatus.cancelled => palette.agendaInkMuted,
    };
    final normalizedType = (activity.type ?? activity.title)
        .trim()
        .toLowerCase();
    final titleColor = activity.status == AgendaStatus.cancelled
        ? palette.agendaInkMuted
        : switch (normalizedType) {
            'seguimiento' => palette.agendaInkPositive,
            'tarea' => palette.agendaInkAlert,
            'visita_presencial' ||
            'visita presencial' => palette.agendaInkWarning,
            _ => palette.onBrand,
          };
    final hour = activity.date.hour % 12;
    final time =
        '${(hour == 0 ? 12 : hour).toString().padLeft(2, '0')}:${activity.date.minute.toString().padLeft(2, '0')}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppSpacing.x12 + AppSpacing.x2,
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.x1),
            child: Text(
              '$time\n${activity.date.hour < 12 ? 'AM' : 'PM'}',
              style: AppTypography.subtitle.copyWith(
                fontWeight: FontWeight.w400,
                color: palette.onSurface,
                height: 1,
              ),
            ),
          ),
        ),
        Expanded(
          child: Material(
            color: palette.brandFill,
            borderRadius: BorderRadius.circular(AppSpacing.radius16),
            elevation: 2,
            shadowColor: palette.brandFill.withValues(alpha: 0.2),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.x3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            labelCase(activity.title),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.subtitle.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Container(
                          key: ValueKey(
                            'agenda-status-${activity.status.name}',
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.x2,
                            vertical: AppSpacing.x1,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radius6,
                            ),
                          ),
                          child: Text(
                            activity.status.label,
                            style: AppTypography.label.copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.agendaEventTagInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x2,
                        vertical: AppSpacing.x1 / 2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: palette.onBrand),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        activity.prospect,
                        style: AppTypography.body.copyWith(
                          color: palette.onBrand,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      activity.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        color: palette.onBrand,
                        height: 1.3,
                      ),
                    ),
                    if (activity.tags.isNotEmpty ||
                        activity.isReactivation) ...[
                      const SizedBox(height: AppSpacing.x2),
                      Wrap(
                        spacing: AppSpacing.x1,
                        runSpacing: AppSpacing.x1,
                        children: [
                          ...activity.tags.map(
                            (tag) => ProspectTag(
                              label: labelCase(tag),
                              background: ProspectTagColors.background(tag),
                              foreground: ProspectTagColors.foreground(tag),
                            ),
                          ),
                          if (activity.isReactivation)
                            const ReactivationTag(compact: false),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
