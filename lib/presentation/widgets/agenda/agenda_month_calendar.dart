import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/services/business_clock.dart';

class AgendaMonthCalendar extends StatelessWidget {
  final DateTime selectedDate;
  final List<AgendaActivity> activities;
  final ValueChanged<DateTime> onSelected;

  const AgendaMonthCalendar({
    super.key,
    required this.selectedDate,
    required this.activities,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final palette = AppPalette.of(context);
    final first = DateTime(selectedDate.year, selectedDate.month);
    final offset = first.weekday - 1;
    final days = DateTime(first.year, first.month + 1, 0).day;
    final weeks = ((offset + days) / 7).ceil();
    final activityDates = activities
        .map((item) => DateUtils.dateOnly(item.date))
        .toSet();
    final today = DateUtils.dateOnly(businessNow());
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x3),
      decoration: BoxDecoration(
        color: palette.agendaSoftSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radius20),
      ),
      child: Column(
        children: [
          Row(
            children: labels
                .map(
                  (label) => Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.label.copyWith(
                        color: palette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.x2),
          ...List.generate(
            weeks,
            (week) => Row(
              children: List.generate(7, (weekday) {
                final date = DateTime(
                  first.year,
                  first.month,
                  1 - offset + week * 7 + weekday,
                );
                final selected = DateUtils.isSameDay(date, selectedDate);
                final isToday = DateUtils.isSameDay(date, today);
                final inMonth = date.month == first.month;
                final hasActivities = activityDates.contains(date);
                final foreground = selected
                    ? palette.selectedForeground
                    : palette.onSurface.withValues(alpha: inMonth ? 1 : 0.4);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.x1 / 2),
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label:
                          '${date.day}/${date.month}/${date.year}${hasActivities ? ', con actividades' : ', sin actividades'}',
                      excludeSemantics: true,
                      child: Material(
                        key: isToday
                            ? const ValueKey('agenda-month-today')
                            : null,
                        color: selected
                            ? palette.selectedFill
                            : AppColors.transparentColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius8,
                          ),
                          side: selected
                              ? BorderSide.none
                              : isToday
                              ? BorderSide(color: palette.todayBorder, width: 2)
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          key: ValueKey(
                            'agenda-month-${date.year}-${date.month}-${date.day}',
                          ),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius8,
                          ),
                          onTap: () => onSelected(date),
                          child: SizedBox(
                            height: AppSpacing.x10,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${date.day}',
                                  style: AppTypography.subtitle.copyWith(
                                    color: foreground,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.x1 / 2),
                                Container(
                                  key: hasActivities
                                      ? ValueKey(
                                          'agenda-month-activity-${date.year}-${date.month}-${date.day}',
                                        )
                                      : null,
                                  width: AppSpacing.x2,
                                  height: AppSpacing.x2,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                    color: !hasActivities
                                        ? AppColors.transparentColor
                                        : selected
                                        ? palette.agendaMonthDotSelected
                                        : palette.accentFill,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
