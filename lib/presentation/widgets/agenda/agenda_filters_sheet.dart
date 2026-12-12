import 'package:callerapp_frontend/presentation/models/agenda_filters.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/presentation/widgets/agenda/agenda_prospect_selector.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';
import 'package:flutter/material.dart';

class AgendaFiltersSheet extends StatefulWidget {
  final AgendaFilters initial;
  final List<String> prospects;
  final int Function(AgendaFilters) count;

  const AgendaFiltersSheet({
    super.key,
    required this.initial,
    required this.prospects,
    required this.count,
  });

  @override
  State<AgendaFiltersSheet> createState() => _AgendaFiltersSheetState();
}

class _AgendaFiltersSheetState extends State<AgendaFiltersSheet> {
  late AgendaFilters _draft = widget.initial.copy();

  Widget _heading(String label, AppPalette palette) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.x4, bottom: AppSpacing.x1),
    child: Text(
      label,
      style: AppTypography.cardTitle.copyWith(
        color: palette.sheetInk,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _check(
    String label,
    bool selected,
    ValueChanged<bool> change,
    AppPalette palette,
  ) => _FilterOptionRow(
    label: label,
    selected: selected,
    palette: palette,
    onTap: () => setState(() => change(!selected)),
  );

  Widget _button({
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onPressed,
  }) => Expanded(
    child: AppPressBounce(
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size.fromHeight(AppSpacing.x12),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius8),
          ),
          textStyle: AppTypography.button,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, textAlign: TextAlign.center),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.x4,
            0,
            AppSpacing.x4,
            AppSpacing.x4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SizedBox(width: AppSpacing.x12),
                  Expanded(
                    child: Text(
                      'Filtros agenda',
                      textAlign: TextAlign.center,
                      style: sheetHeadingStyle.copyWith(
                        color: palette.sheetInk,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: AppSpacing.x12,
                    child: AppPressBounce(
                      child: IconButton(
                        tooltip: 'Cerrar filtros',
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          size: AppSpacing.icon24,
                          color: palette.sheetInk,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x4),
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    spacing: AppSpacing.x1,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _heading('Tipo de actividad', palette),
                      for (final type in AgendaFilters.types)
                        _check(
                          type,
                          _draft.selectedTypes.contains(type),
                          (value) => value
                              ? _draft.selectedTypes.add(type)
                              : _draft.selectedTypes.remove(type),
                          palette,
                        ),
                      _heading('Estado', palette),
                      for (final entry in {
                        AgendaStatus.pending: 'Pendiente',
                        AgendaStatus.overdue: 'Atrasada',
                        AgendaStatus.completed: 'Completada',
                        AgendaStatus.cancelled: 'Cancelada',
                      }.entries)
                        _check(
                          entry.value,
                          _draft.statuses.contains(entry.key),
                          (value) => value
                              ? _draft.statuses.add(entry.key)
                              : _draft.statuses.remove(entry.key),
                          palette,
                        ),
                      _heading('Prospecto', palette),
                      AgendaProspectSelector<String>(
                        key: ValueKey(_draft.prospect),
                        value: _draft.prospect ?? '',
                        options: [
                          const AgendaProspectOption(
                            value: '',
                            label: 'Todos los prospectos',
                          ),
                          for (final prospect in widget.prospects)
                            AgendaProspectOption(
                              value: prospect,
                              label: prospect,
                            ),
                        ],
                        onChanged: (value) => setState(
                          () => _draft.prospect = value.isEmpty ? null : value,
                        ),
                      ),
                      _heading('Horario', palette),
                      RadioGroup<AgendaTimeFilter>(
                        groupValue: _draft.time,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _draft.time = value);
                          }
                        },
                        child: Column(
                          spacing: AppSpacing.x1,
                          children: [
                            for (final entry in {
                              AgendaTimeFilter.all: 'Todo el día',
                              AgendaTimeFilter.morning: 'Mañana',
                              AgendaTimeFilter.afternoon: 'Tarde',
                            }.entries)
                              _FilterOptionRow(
                                label: entry.value,
                                selected: _draft.time == entry.key,
                                palette: palette,
                                onTap: () =>
                                    setState(() => _draft.time = entry.key),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              Row(
                children: [
                  _button(
                    label: 'Restablecer',
                    background: palette.accentFill,
                    foreground: palette.accentInk,
                    onPressed: () => setState(() => _draft = AgendaFilters()),
                  ),
                  const SizedBox(width: AppSpacing.x4),
                  _button(
                    label: 'Ver ${widget.count(_draft)} resultados',
                    background: palette.brandFill,
                    foreground: palette.onBrand,
                    onPressed: () => Navigator.pop(context, _draft),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterOptionRow extends StatelessWidget {
  const _FilterOptionRow({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radius4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.x6),
        child: Row(
          children: [
            SizedBox.square(
              dimension: AppSpacing.x6,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: AppSpacing.icon20,
                  height: AppSpacing.icon20,
                  decoration: BoxDecoration(
                    color: selected ? palette.brandFill : null,
                    border: Border.all(color: palette.brandFill),
                    borderRadius: BorderRadius.circular(AppSpacing.radius4),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: AppSpacing.x3 + AppSpacing.x1 / 2,
                          color: palette.onBrand,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            Expanded(
              child: Text(
                label,
                style: AppTypography.cardTitle.copyWith(
                  color: palette.sheetInk,
                  letterSpacing: 0.15,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
