import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/presentation/models/prospect_filters.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';
import 'package:callerapp_frontend/services/business_clock.dart';
import 'package:flutter/material.dart';

class ProspectFiltersSheet extends StatefulWidget {
  const ProspectFiltersSheet({
    super.key,
    required this.initial,
    required this.count,
    this.now,
  });

  final ProspectFilters initial;
  final int Function(ProspectFilters) count;
  final DateTime Function()? now;

  @override
  State<ProspectFiltersSheet> createState() => _ProspectFiltersSheetState();
}

class _ProspectFiltersSheetState extends State<ProspectFiltersSheet> {
  late ProspectFilters _draft = widget.initial.copy();

  DateTime get _now => (widget.now ?? businessNow)();
  int get _count => widget.count(_draft);

  Widget _heading(String label) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.x4),
    child: Text(
      label,
      style: sheetSectionStyle.copyWith(
        color: AppPalette.of(context).sheetInk,
        fontSize: 16,
      ),
    ),
  );

  Widget _options(
    List<String> options,
    String? selected,
    ValueChanged<String?> onChanged,
  ) => RadioGroup<String>(
    groupValue: selected ?? 'Cualquiera',
    onChanged: (value) => onChanged(value == 'Cualquiera' ? null : value),
    child: Column(
      children: ['Cualquiera', ...options].map((value) {
        return Semantics(
          label: value,
          checked: (selected ?? 'Cualquiera') == value,
          child: RadioListTile<String>(
            value: value,
            title: Text(
              value,
              style: AppTypography.body.copyWith(
                color: AppPalette.of(context).sheetInk,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.15,
              ),
            ),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -3),
            activeColor: AppPalette.of(context).brandFill,
          ),
        );
      }).toList(),
    ),
  );

  Widget _checks(List<String> options, Set<String> selected) => Column(
    children: options
        .map(
          (value) => Semantics(
            label: value,
            checked: selected.contains(value),
            child: CheckboxListTile(
              value: selected.contains(value),
              title: Text(
                value,
                style: AppTypography.body.copyWith(
                  color: AppPalette.of(context).sheetInk,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.15,
                ),
              ),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              visualDensity: const VisualDensity(horizontal: -4, vertical: -3),
              activeColor: AppPalette.of(context).brandFill,
              checkColor: AppPalette.of(context).onBrand,
              side: BorderSide(color: AppPalette.of(context).brandFill),
              onChanged: (checked) => setState(
                () => checked! ? selected.add(value) : selected.remove(value),
              ),
            ),
          ),
        )
        .toList(),
  );

  Future<void> _assignment(String? value) async {
    if (value != 'Rango personalizado') {
      setState(() {
        _draft.assignment = value;
        _draft.range = null;
      });
      return;
    }
    final now = _now;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
      initialDateRange: _draft.range,
      helpText: 'Fecha de asignación',
      saveText: 'Guardar',
      builder: (context, child) => SafeArea(
        child: Theme(
          data: Theme.of(context).copyWith(
            appBarTheme: const AppBarTheme(toolbarHeight: 56),
            datePickerTheme: Theme.of(context).datePickerTheme.copyWith(
              rangePickerHeaderBackgroundColor: AppPalette.of(context)
                  .brandFill,
              rangePickerHeaderForegroundColor: AppPalette.of(context).onBrand,
              rangePickerHeaderHeadlineStyle: AppTypography.title.copyWith(
                color: AppPalette.of(context).onBrand,
                fontWeight: FontWeight.w700,
              ),
              rangePickerHeaderHelpStyle: AppTypography.subtitle.copyWith(
                color: AppPalette.of(context).onBrand,
              ),
            ),
          ),
          child: child!,
        ),
      ),
    );
    if (mounted && range != null) {
      setState(() {
        _draft.assignment = value;
        _draft.range = range;
      });
    }
  }

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

  Widget _button(
    String label,
    Color background,
    Color foreground,
    VoidCallback? onPressed,
  ) => Expanded(
    child: AppPressBounce(
      enabled: onPressed != null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background,
          disabledForegroundColor: foreground,
          minimumSize: const Size.fromHeight(AppSpacing.x12),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius8),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.button.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final count = _count;
    return SafeArea(
      top: false,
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
                    'Filtros',
                    textAlign: TextAlign.center,
                    style: sheetHeadingStyle.copyWith(color: palette.sheetInk),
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
                  spacing: AppSpacing.x2,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _heading('Tipo de prospecto'),
                    _options(
                      ProspectFilters.prospectTypes,
                      _draft.prospectType,
                      (value) => setState(() => _draft.prospectType = value),
                    ),
                    _heading('Próximo contacto'),
                    _options(
                      [
                        'Contacto vencido',
                        'Hoy',
                        'Mañana',
                        'Esta semana',
                        'Sin programar',
                      ],
                      _draft.nextContact,
                      (value) => setState(() => _draft.nextContact = value),
                    ),
                    _heading('Prioridad'),
                    _checks(ProspectFilters.priorities, _draft.temperatures),
                    _heading('Fecha de asignación'),
                    _options(
                      [
                        'Hoy',
                        'Ayer',
                        'Últimos 7 días',
                        'Últimos 30 días',
                        'Rango personalizado',
                      ],
                      _draft.assignment,
                      _assignment,
                    ),
                    if (_draft.range != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: InputChip(
                          tooltip: 'Cambiar rango',
                          label: Text(
                            '${_date(_draft.range!.start)} – ${_date(_draft.range!.end)}',
                          ),
                          backgroundColor: palette.chipFill,
                          deleteIcon: const Icon(Icons.close_rounded),
                          deleteIconColor: palette.chipForeground,
                          labelStyle: AppTypography.cardTitle.copyWith(
                            color: palette.chipForeground,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radius6,
                            ),
                          ),
                          deleteButtonTooltipMessage: 'Quitar rango',
                          onPressed: () => _assignment('Rango personalizado'),
                          onDeleted: () => setState(() => _draft.range = null),
                        ),
                      ),
                    _heading('Resultado del último contacto'),
                    _checks(ProspectFilters.outcomes, _draft.results),
                    const SizedBox(height: AppSpacing.x2),
                  ],
                ),
              ),
            ),
            if (count == 0)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.x4),
                child: Text(
                  'Ajusta la selección para ver prospectos',
                  textAlign: TextAlign.center,
                  style: AppTypography.cardTitle.copyWith(
                    color: palette.sheetInk,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.x4),
            Row(
              children: [
                _button(
                  'Restablecer',
                  palette.accentFill,
                  palette.accentInk,
                  () => setState(() => _draft = ProspectFilters.forSeller()),
                ),
                const SizedBox(width: AppSpacing.x4),
                _button(
                  count == 0 ? 'Sin resultados' : 'Ver $count resultados',
                  count == 0 ? palette.secondaryActionFill : palette.brandFill,
                  count == 0
                      ? palette.secondaryActionForeground
                      : palette.onBrand,
                  count == 0 ? null : () => Navigator.pop(context, _draft),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
