import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/services/agenda_service.dart';
import 'package:callerapp_frontend/repositories/agenda_repository.dart';
import 'package:callerapp_frontend/services/business_clock.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';
import 'package:callerapp_frontend/presentation/widgets/agenda/agenda_prospect_selector.dart';
import 'package:flutter/material.dart';

class NewAgendaActivityDialog extends StatefulWidget {
  final DateTime initialDate;
  final AgendaActivity? activity;
  final AgendaService? agendaService;
  final AgendaRepository? agendaRepository;
  final ProspectsService? prospectsService;
  final ProspectRecord? initialProspect;
  final bool lockActivityType;
  final bool lockProspect;
  final ValueChanged<AgendaActivity>? onActivityUpdated;
  const NewAgendaActivityDialog({
    super.key,
    required this.initialDate,
    this.activity,
    this.agendaService,
    this.agendaRepository,
    this.prospectsService,
    this.initialProspect,
    this.lockActivityType = false,
    this.lockProspect = false,
    this.onActivityUpdated,
  });
  @override
  State<NewAgendaActivityDialog> createState() =>
      _NewAgendaActivityDialogState();
}

class _NewAgendaActivityDialogState extends State<NewAgendaActivityDialog> {
  final _form = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  late final AgendaService _agenda;
  late final AgendaRepository _repository;
  late final ProspectsService _prospectsService;
  List<ProspectRecord> _prospects = [];
  String _type = 'seguimiento', _medium = 'llamada', _location = 'Lote';
  int _prospect = 0, _reminder = 15;
  bool _loading = true, _saving = false;
  String? _error;
  late DateTime _date;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    _agenda = widget.agendaService ?? AgendaService();
    _repository = widget.agendaRepository ?? AgendaRepository(service: _agenda);
    _prospectsService = widget.prospectsService ?? ProspectsService();
    final activity = widget.activity;
    if (activity != null) {
      _type = _editableActivityType(activity.type);
      _medium = activity.medium ?? 'llamada';
      _location = activity.location;
      _prospect = activity.prospectId ?? 0;
      _reminder = activity.reminderMinutes == 0 ? 15 : activity.reminderMinutes;
      _descriptionController.text = activity.description == 'Sin descripción'
          ? ''
          : activity.description;
      _date = DateUtils.dateOnly(activity.date);
      _time = TimeOfDay.fromDateTime(activity.date);
      _loadProspects();
      return;
    }
    final initialProspect = widget.initialProspect;
    if (initialProspect?.id != null) {
      _prospect = initialProspect!.id!;
    }
    final now = businessNow();
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute + 1,
    );
    _date = widget.initialDate.isAfter(next)
        ? DateUtils.dateOnly(widget.initialDate)
        : DateUtils.dateOnly(next);
    _time = TimeOfDay.fromDateTime(next);
    if (widget.lockProspect && initialProspect?.id != null) {
      _prospects = [initialProspect!];
      _loading = false;
    } else {
      _loadProspects();
    }
  }

  Future<void> _loadProspects() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final prospects = await _prospectsService.fetch();
      if (mounted) {
        setState(
          () => _prospects = prospects.where((p) => p.id != null).toList(),
        );
      }
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    if (widget.agendaService == null) _agenda.dispose();
    if (widget.agendaRepository == null) _repository.dispose();
    if (widget.prospectsService == null) _prospectsService.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(businessNow());
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _time,
      initialEntryMode: TimePickerEntryMode.input,
      helpText: 'Hora de la actividad (24 h)',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (selected != null && mounted) setState(() => _time = selected);
  }

  String _prospectLabel(int id) {
    if (id == 0) return 'Sin prospecto';
    for (final prospect in _prospects) {
      if (prospect.id == id) return prospect.name;
    }
    return widget.initialProspect?.name ??
        widget.activity?.prospect ??
        'Prospecto';
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final scheduled = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    if (!scheduled.isAfter(businessNow())) {
      setState(
        () => _error = 'Puedes agendar hoy. Selecciona un minuto posterior a la hora actual.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final fields = <String, dynamic>{
        'tipo': _type,
        'prospecto_id': _prospect == 0 ? null : _prospect,
        'programada_at': businessTimeToUtcIso8601(scheduled),
        'recordatorio_at': businessTimeToUtcIso8601(
          scheduled.subtract(Duration(minutes: _reminder)),
        ),
        if (_descriptionController.text.trim().isNotEmpty)
          'descripcion': _descriptionController.text.trim(),
        if (_type == 'seguimiento') 'medio': _medium,
        if (_type == 'visita_presencial') 'ubicacion': _location,
      };
      final activityId = widget.activity?.id;
      if (widget.agendaRepository == null && widget.agendaService != null) {
        if (activityId == null) {
          await _agenda.create(fields);
        } else {
          await _agenda.update(activityId, fields);
          widget.onActivityUpdated?.call(_updatedActivity(scheduled));
        }
        if (mounted) {
          setState(() => _saving = false);
          await WidgetsBinding.instance.endOfFrame;
          if (mounted) Navigator.pop(context, scheduled);
        }
        return;
      }
      if (activityId == null) {
        await _repository.create(
          fields,
          optimisticActivity: AgendaActivity(
            prospectId: _prospect == 0 ? null : _prospect,
            type: _type,
            medium: _type == 'seguimiento' ? _medium : null,
            title: labelCase(_type.replaceAll('_', ' ')),
            prospect: _prospectLabel(_prospect),
            description: _descriptionController.text.trim().isEmpty
                ? 'Sin descripción'
                : _descriptionController.text.trim(),
            date: scheduled,
            status: AgendaStatus.pending,
            location: _type == 'visita_presencial'
                ? _location
                : 'Sin ubicación',
            reminderMinutes: _reminder,
          ),
        );
      } else {
        final current = widget.activity!;
        final updated = _updatedActivity(scheduled);
        final result = await _repository.update(
          current,
          fields,
          optimisticActivity: updated,
        );
        widget.onActivityUpdated?.call(result.activity ?? updated);
      }
      if (mounted) {
        setState(() => _saving = false);
        // Allow PopScope to rebuild before closing the successful form.
        await WidgetsBinding.instance.endOfFrame;
        if (mounted) Navigator.pop(context, scheduled);
      }
    } on AgendaException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  AgendaActivity _updatedActivity(DateTime scheduled) {
    final current = widget.activity!;
    return current.copyWith(
      type: _type,
      medium: _type == 'seguimiento' ? _medium : null,
      title: labelCase(_type.replaceAll('_', ' ')),
      prospect: _prospectLabel(_prospect),
      description: _descriptionController.text.trim().isEmpty
          ? 'Sin descripción'
          : _descriptionController.text.trim(),
      date: scheduled,
      location: _type == 'visita_presencial' ? _location : 'Sin ubicación',
      reminderMinutes: _reminder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return PopScope(
      canPop: !_saving,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                0,
                AppSpacing.x4,
                AppSpacing.x4,
              ),
              child: Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: AppSpacing.x12),
                        Expanded(
                          child: Text(
                            widget.activity == null
                                ? 'Nueva actividad'
                                : 'Editar actividad',
                            textAlign: TextAlign.center,
                            style: sheetHeadingStyle.copyWith(
                              color: palette.sheetInk,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: AppSpacing.x12,
                          child: AppPressBounce(
                            enabled: !_saving,
                            child: IconButton(
                              tooltip: 'Cerrar',
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.pop(context),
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
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_loading)
                              LinearProgressIndicator(color: palette.brandFill),
                            if (_error != null) ...[
                              Text(
                                _error!,
                                style: AppTypography.body.copyWith(
                                  color: palette.fieldErrorInk,
                                ),
                              ),
                              if (_prospects.isEmpty)
                                AppPressBounce(
                                  enabled: !_saving,
                                  child: TextButton(
                                    onPressed: _saving ? null : _loadProspects,
                                    child: const Text(
                                      'Reintentar carga de prospectos',
                                    ),
                                  ),
                                ),
                            ],
                            AbsorbPointer(
                              absorbing: _saving,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _AgendaDropdown<String>(
                                    key: const ValueKey('activity-type-field'),
                                    label: 'Tipo*',
                                    value: _type,
                                    items: const [
                                      'seguimiento',
                                      'visita_presencial',
                                      'tarea',
                                    ],
                                    itemLabel: (v) => switch (v) {
                                      'seguimiento' => 'Seguimiento',
                                      'visita_presencial' =>
                                        'Visita presencial',
                                      _ => 'Tarea',
                                    },
                                    enabled:
                                        widget.activity == null &&
                                        !widget.lockActivityType,
                                    onChanged: (v) => setState(() => _type = v),
                                  ),
                                  if (widget.activity != null ||
                                      widget.lockActivityType)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppSpacing.x2,
                                      ),
                                      child: Text(
                                        widget.activity != null
                                            ? 'El tipo de actividad no puede cambiarse después de crearla.'
                                            : 'El tipo de actividad está fijado como seguimiento.',
                                      ),
                                    ),
                                  _FieldLabel(
                                    _type == 'tarea'
                                        ? 'Prospecto (opcional)'
                                        : 'Prospecto*',
                                  ),
                                  AgendaProspectSelector<int>(
                                    key: const ValueKey(
                                      'new-activity-prospect-selector',
                                    ),
                                    value: _prospect,
                                    options: [
                                      const AgendaProspectOption(
                                        value: 0,
                                        label: 'Sin prospecto',
                                      ),
                                      if (_prospect != 0 &&
                                          !_prospects.any(
                                            (p) => p.id == _prospect,
                                          ))
                                        AgendaProspectOption(
                                          value: _prospect,
                                          label: _prospectLabel(_prospect),
                                        ),
                                      for (final prospect in _prospects)
                                        AgendaProspectOption(
                                          value: prospect.id!,
                                          label: prospect.name,
                                        ),
                                    ],
                                    validator: (id) =>
                                        _type != 'tarea' &&
                                            (id == null || id == 0)
                                        ? 'Selecciona un prospecto'
                                        : null,
                                    enabled:
                                        widget.activity == null &&
                                        !widget.lockProspect,
                                    onChanged: (v) =>
                                        setState(() => _prospect = v),
                                  ),
                                  if (_type == 'seguimiento')
                                    _AgendaDropdown<String>(
                                      label: 'Medio de contacto*',
                                      value: _medium,
                                      items: const [
                                        'llamada',
                                        'whatsapp',
                                        'facebook',
                                        'correo',
                                      ],
                                      itemLabel: (v) => switch (v) {
                                        'llamada' => 'Llamada',
                                        'whatsapp' => 'WhatsApp',
                                        'facebook' => 'Facebook',
                                        _ => 'Correo',
                                      },
                                      onChanged: (v) =>
                                          setState(() => _medium = v),
                                    ),
                                  if (_type == 'visita_presencial')
                                    _AgendaDropdown<String>(
                                      label: 'Lugar*',
                                      value: _location,
                                      items: const ['Lote', 'Oficina', 'Otro'],
                                      itemLabel: (v) => v,
                                      onChanged: (v) =>
                                          setState(() => _location = v),
                                    ),
                                  const _FieldLabel('Fecha y hora*'),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _PickerButton(
                                          label:
                                              '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                                          onPressed: _selectDate,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.x4),
                                      Expanded(
                                        child: _PickerButton(
                                          label:
                                              '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                                          onPressed: _selectTime,
                                        ),
                                      ),
                                    ],
                                  ),
                                  _AgendaDropdown<int>(
                                    label: 'Recordatorio*',
                                    value: _reminder,
                                    items: const [5, 15, 30, 60],
                                    itemLabel: (v) => '$v minutos antes',
                                    onChanged: (v) =>
                                        setState(() => _reminder = v),
                                  ),
                                  _FieldLabel(
                                    _type == 'visita_presencial'
                                        ? 'Descripción'
                                        : 'Descripción*',
                                  ),
                                  TextFormField(
                                    key: const ValueKey(
                                      'new-activity-description',
                                    ),
                                    controller: _descriptionController,
                                    minLines: 2,
                                    maxLines: 4,
                                    style: AppTypography.cardTitle.copyWith(
                                      color: palette.fieldForeground,
                                    ),
                                    decoration: _fieldDecoration(
                                      palette,
                                      radius: AppSpacing.radius8,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.x3,
                                            vertical: AppSpacing.x3,
                                          ),
                                    ),
                                    validator: (v) =>
                                        _type != 'visita_presencial' &&
                                            (v == null || v.trim().isEmpty)
                                        ? 'La descripción es obligatoria'
                                        : null,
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
                        Expanded(
                          child: _DialogButton(
                            label: 'Cancelar',
                            color: palette.dangerFill,
                            foreground: palette.onBrand,
                            onPressed: _saving
                                ? null
                                : () => Navigator.pop(context),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x4),
                        Expanded(
                          child: _DialogButton(
                            key: ValueKey(
                              widget.activity == null
                                  ? 'save-new-activity'
                                  : 'save-edited-activity',
                            ),
                            label: _saving ? 'Guardando…' : 'Guardar',
                            color: palette.brandFill,
                            foreground: palette.onBrand,
                            onPressed: _saving ? null : _save,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(
  AppPalette palette, {
  double radius = AppSpacing.radius6,
  EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
    horizontal: AppSpacing.x3,
    vertical: AppSpacing.x2,
  ),
}) => InputDecoration(
  filled: true,
  fillColor: palette.fieldFill,
  contentPadding: contentPadding,
  constraints: const BoxConstraints(minHeight: AppSpacing.x12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(radius),
    borderSide: BorderSide.none,
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(radius),
    borderSide: BorderSide.none,
  ),
);

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.x3, bottom: AppSpacing.x1),
      child: Text(
        text,
        style: AppTypography.cardTitle.copyWith(color: palette.sheetInk),
      ),
    );
  }
}

class _AgendaDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;
  final FormFieldValidator<T>? validator;
  final bool enabled;

  const _AgendaDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final textStyle = AppTypography.cardTitle.copyWith(
      color: palette.fieldForeground,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label),
        DropdownButtonFormField<T>(
          isExpanded: true,
          initialValue: value,
          validator: validator,
          dropdownColor: Theme.of(context).colorScheme.surface,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: AppSpacing.icon16,
          ),
          iconEnabledColor: palette.fieldForeground,
          iconDisabledColor: palette.fieldForeground,
          style: textStyle,
          decoration: _fieldDecoration(palette),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    itemLabel(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              )
              .toList(),
          selectedItemBuilder: (context) => items
              .map(
                (item) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    itemLabel(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              )
              .toList(),
          onChanged: enabled
              ? (item) {
                  if (item != null) onChanged(item);
                }
              : null,
        ),
      ],
    );
  }
}

String _editableActivityType(String? value) {
  final normalized = value?.trim().toLowerCase().replaceAll(' ', '_');
  return switch (normalized) {
    'seguimiento' => 'seguimiento',
    'visita_presencial' => 'visita_presencial',
    'tarea' => 'tarea',
    _ => 'tarea',
  };
}

class _PickerButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const _PickerButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AppPressBounce(
      enabled: onPressed != null,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: palette.fieldFill,
          foregroundColor: palette.fieldForeground,
          minimumSize: const Size.fromHeight(AppSpacing.x12),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius8),
          ),
          textStyle: AppTypography.cardTitle,
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color foreground;
  final VoidCallback? onPressed;

  const _DialogButton({
    super.key,
    required this.label,
    required this.color,
    required this.foreground,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => AppPressBounce(
    enabled: onPressed != null,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: foreground,
        minimumSize: const Size.fromHeight(AppSpacing.x12),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius8),
        ),
        textStyle: AppTypography.button,
      ),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}
