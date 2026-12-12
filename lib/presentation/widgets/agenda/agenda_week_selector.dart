import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/services/business_clock.dart';

class AgendaWeekSelector extends StatelessWidget {
  final DateTime selectedDate;
  final List<AgendaActivity> activities;
  final ValueChanged<DateTime> onSelected;

  const AgendaWeekSelector({
    super.key,
    required this.selectedDate,
    required this.activities,
    required this.onSelected,
  });

  Future<void> _showTodayAction(BuildContext context, DateTime today) async {
    final itemBox = context.findRenderObject() as RenderBox;
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final offset = itemBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    final selected = await showMenu<bool>(
      context: context,
      position: RelativeRect.fromRect(
        offset & itemBox.size,
        Offset.zero & overlayBox.size,
      ),
      items: const [
        PopupMenuItem<bool>(value: true, child: Text('Regresar a hoy')),
      ],
    );
    if (selected == true) onSelected(today);
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final palette = AppPalette.of(context);
    final start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - selectedDate.weekday + 1,
    );
    final today = DateUtils.dateOnly(businessNow());
    return SizedBox(
      height: AppSpacing.x10 + AppSpacing.x11,
      child: Row(
        children: List.generate(7, (index) {
          final date = DateTime(start.year, start.month, start.day + index);
          final selected = DateUtils.isSameDay(date, selectedDate);
          final isToday = DateUtils.isSameDay(date, today);
          final daily = activities.where(
            (item) =>
                DateUtils.isSameDay(item.date, date) &&
                item.status != AgendaStatus.cancelled,
          );
          final foreground = selected
              ? palette.selectedForeground
              : palette.onSurface;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x1 / 2,
              ),
              child: Semantics(
                button: true,
                selected: selected,
                label:
                    '${labels[index]} ${date.day}/${date.month}/${date.year}, ${daily.length} actividades',
                excludeSemantics: true,
                child: Material(
                  key: isToday ? const ValueKey('agenda-week-today') : null,
                  color: selected
                      ? palette.selectedFill
                      : AppColors.transparentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radius8),
                    side: selected
                        ? BorderSide.none
                        : isToday
                        ? BorderSide(color: palette.todayBorder, width: 2)
                        : BorderSide.none,
                  ),
                  child: Builder(
                    builder: (dayContext) => InkWell(
                      key: ValueKey('agenda-week-day-$index'),
                      borderRadius: BorderRadius.circular(AppSpacing.radius8),
                      onTap: () => onSelected(date),
                      onLongPress: () => _showTodayAction(dayContext, today),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.x2,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              labels[index],
                              style: AppTypography.label.copyWith(
                                color: foreground,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${date.day}',
                              style: AppTypography.subtitle.copyWith(
                                color: foreground,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            if (daily.isNotEmpty)
                              Container(
                                key: ValueKey(
                                  'agenda-week-activity-${date.year}-${date.month}-${date.day}',
                                ),
                                width: AppSpacing.x2,
                                height: AppSpacing.x2,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? palette.onBrand
                                      : palette.activityDot,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                ),
                              )
                            else
                              const SizedBox(height: AppSpacing.x2),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
