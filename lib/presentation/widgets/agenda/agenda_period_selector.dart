import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';

class AgendaPeriodSelector extends StatelessWidget {
  final AgendaPeriod selected;
  final ValueChanged<AgendaPeriod> onSelected;

  const AgendaPeriodSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x1),
      decoration: BoxDecoration(
        color: palette.agendaSoftSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radius12),
      ),
      child: Row(
        children: AgendaPeriod.values
            .map(
              (period) => Expanded(
                child: Semantics(
                  selected: period == selected,
                  child: AppPressBounce(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: period == selected
                            ? palette.chipSelectedFill
                            : AppColors.transparentColor,
                        foregroundColor: period == selected
                            ? palette.chipSelectedForeground
                            : palette.onSurface,
                        minimumSize: const Size.fromHeight(AppSpacing.x10),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius8,
                          ),
                        ),
                        textStyle: AppTypography.button,
                      ),
                      onPressed: () => onSelected(period),
                      child: Text(switch (period) {
                        AgendaPeriod.day => 'Día',
                        AgendaPeriod.week => 'Semana',
                        AgendaPeriod.month => 'Mes',
                        
                      }),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
