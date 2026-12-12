import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:callerapp_frontend/repositories/prospects_repository.dart';
import 'package:callerapp_frontend/presentation/models/first_follow_up_schedule.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_catalog_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/selected_lot_card.dart';
import 'package:callerapp_frontend/presentation/validators/prospect_validators.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';

class NewProspectSheet extends StatefulWidget {
  const NewProspectSheet({super.key, this.service, this.repository});
  final ProspectsService? service;
  final ProspectsRepository? repository;

  @override
  State<NewProspectSheet> createState() => _NewProspectSheetState();
}

class _NewProspectSheetState extends State<NewProspectSheet> {
  static const _statusOrder = [
    'Nuevo',
    'Contactado y validado',
    'Seguimiento',
    'Cotización',
    'Negociación',
    'Venta realizada',
  ];

  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{
    for (final name in [
      'Nombre',
      'Email',
      'Ciudad',
      'Teléfono',
      'Empresa donde trabaja',
      'Ocupación',
      'Comentarios acerca del prospecto',
      'Descripción del primer seguimiento',
    ])
      name: TextEditingController(),
  };
  final _qualification = <String, bool>{
    'Decisión': false,
    'Disposición': false,
    'Dinero': false,
    'Pasó a TO': false,
  };
  late final ProspectsService _service;
  late final ProspectsRepository _repository;
  List<Map<String, dynamic>> _origins = [], _statuses = [];
  List<Map<String, dynamic>> _developments = [];
  List<Map<String, dynamic>> _lots = [];
  int? _origin, _status, _development;
  int _lot = 0;
  int _stage = 0;
  String _priority = 'caliente';
  bool _firstFollowUp = false;
  String _activityType = 'seguimiento';
  String _contactMedium = 'llamada';
  String _location = 'Lote';
  int _reminderMinutes = 15;
  DateTime _activityDate = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );
  TimeOfDay _activityTime = const TimeOfDay(hour: 12, minute: 30);
  bool _loading = true, _saving = false;
  String? _error;
  String? _scheduleError;
  @override
  void initState() {
    super.initState();
    _service = widget.service ?? ProspectsService();
    _repository = widget.repository ?? ProspectsRepository(service: _service);
    _loadCatalogs();
  }

  Future<void> _loadCatalogs() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final catalogs = await _repository.loadCatalogs();
      final activeDevelopment = _service.activeDevelopment;
      List<Map<String, dynamic>> developments;
      try {
        developments = await _repository.loadDevelopments();
      } on ProspectsException {
        developments = activeDevelopment?['id'] is int
            ? [Map<String, dynamic>.from(activeDevelopment!)]
            : const [];
      }
      if (!mounted) return;
      final activeDevelopmentId = activeDevelopment?['id'] as int?;
      final selectedDevelopment =
          developments.any((item) => item['id'] == activeDevelopmentId)
          ? activeDevelopmentId
          : developments.firstOrNull?['id'] as int?;
      final lots = selectedDevelopment == null
          ? <Map<String, dynamic>>[]
          : selectedDevelopment == activeDevelopmentId
          ? catalogs.lots
          : await _repository.loadLots(selectedDevelopment);
      if (!mounted) return;
      setState(() {
        _origins = catalogs.origins;
        _statuses = _allowedStatuses(catalogs.statuses);
        _developments = developments;
        _development = selectedDevelopment;
        _lots = lots;
        final stages = LotCatalog.stageOptions(lots);
        _stage = stages.length == 1 ? stages.single.id : 0;
        _lot = 0;
        _origin = _origins.first['id'] as int;
        _status = _statuses.isEmpty
            ? null
            : (_statuses
                          .where(
                            (s) =>
                                (s['nombre'] as String).toLowerCase() ==
                                'nuevo',
                          )
                          .firstOrNull ??
                      _statuses.first)['id']
                  as int;
      });
    } on ProspectsException {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos cargar los orígenes. Conéctate una vez para '
              'descargarlos; después podrás crear prospectos sin conexión.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _allowedStatuses(
    List<Map<String, dynamic>> statuses,
  ) {
    final byName = <String, Map<String, dynamic>>{};
    for (final status in statuses) {
      final name = status['nombre'];
      if (name is! String) continue;
      final key = _statusKey(name);
      byName[key == 'validado' ? 'contactado y validado' : key] = status;
    }
    return [
      for (final name in _statusOrder)
        if (byName[_statusKey(name)] case final status?)
          {...status, 'nombre': name},
    ];
  }

  String _statusKey(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u');

  void _selectDevelopment(int developmentId) {
    _development = developmentId;
    _stage = 0;
    _lot = 0;
    _lots = [];
    _loading = true;
    _error = null;
    unawaited(_loadLotsForDevelopment(developmentId));
  }

  Future<void> _loadLotsForDevelopment(int developmentId) async {
    try {
      final lots = await _repository.loadLots(developmentId);
      if (mounted && _development == developmentId) {
        setState(() {
          _lots = lots;
          final stages = LotCatalog.stageOptions(lots);
          _stage = stages.length == 1 ? stages.single.id : 0;
        });
      }
    } on ProspectsException catch (error) {
      if (mounted && _development == developmentId) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted && _development == developmentId) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    if (widget.service == null) _service.dispose();
    if (widget.repository == null) _repository.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _origin == null || !_form.currentState!.validate()) {
      return;
    }
    String text(String name) => _fields[name]!.text.trim();
    final scheduledAt = DateTime(
      _activityDate.year,
      _activityDate.month,
      _activityDate.day,
      _activityTime.hour,
      _activityTime.minute,
    );
    final followUp = FirstFollowUpSchedule.fromBusinessTime(
      scheduledAt,
      reminderBefore: Duration(minutes: _reminderMinutes),
    );
    final scheduleError = _firstFollowUp ? followUp.validationError() : null;
    if (scheduleError != null) {
      setState(() => _scheduleError = scheduleError);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _scheduleError = null;
    });
    try {
      final fields = <String, dynamic>{
        'nombre': text('Nombre'),
        'correo': text('Email'),
        'telefono_normalizado': text('Teléfono').replaceAll(RegExp(r'\D'), ''),
        'ciudad': text('Ciudad'),
        'nombre_compania': text('Empresa donde trabaja'),
        'ocupacion': text('Ocupación'),
        'comentario': text('Comentarios acerca del prospecto'),
        'canal_id': _origin,
        if (_status != null) 'estatus_id': _status,
        'prioridad': _priority,
        if (_lot != 0) 'lote_id': _lot,
        'desarrollo_interes_id': _development,
        if (_firstFollowUp)
          'primer_seguimiento': {
            'tipo': _activityType,
            'programada_at': followUp.programadaAt,
            'recordatorio_at': followUp.recordatorioAt,
            if (_activityType != 'visita_presencial' ||
                text('Descripción del primer seguimiento').isNotEmpty)
              'descripcion': text('Descripción del primer seguimiento'),
            if (_activityType == 'visita_presencial')
              'ubicacion': _location == 'Lote' && _lot != 0
                  ? _lotLabel(_lot)
                  : _location,
            if (_activityType == 'seguimiento') 'medio': _contactMedium,
          },
        'calificacion': [
          if (_qualification['Decisión']!) 'decision',
          if (_qualification['Disposición']!) 'disposicion',
          if (_qualification['Dinero']!) 'dinero',
          if (_qualification['Pasó a TO']!) 'paso_to',
        ],
      };
      final status = _status == null
          ? null
          : _statuses.firstWhere((item) => item['id'] == _status);
      final origin = _origins.firstWhere((item) => item['id'] == _origin);
      final optimistic = ProspectRecord(
        name: text('Nombre'),
        phone: text('Teléfono'),
        email: text('Email'),
        city: text('Ciudad'),
        company: text('Empresa donde trabaja'),
        occupation: text('Ocupación'),
        comments: text('Comentarios acerca del prospecto'),
        status: status?['nombre'] as String? ?? 'Nuevo',
        temperature: switch (_priority) {
          'frio' => 'Frío',
          'tibio' => 'Tibio',
          _ => 'Caliente',
        },
        avatarColor: const Color(0xFFBF4242),
        statusColor: const Color(0xFFFFA3A6),
        origin: origin['nombre'] as String? ?? '',
        channelId: _origin,
        statusId: _status,
        interestDevelopmentId: _development,
        interestLotId: _lot == 0 ? null : _lot,
        interestLot: _lot == 0 ? 'Sin lote seleccionado' : _lotLabel(_lot),
        qualification: [
          if (_qualification['Decisión']!) 'decision',
          if (_qualification['Disposición']!) 'disposicion',
          if (_qualification['Dinero']!) 'dinero',
          if (_qualification['Pasó a TO']!) 'paso_to',
        ],
      );
      final result = widget.repository == null && widget.service != null
          ? null
          : await _repository.create(fields, optimisticProspect: optimistic);
      if (result == null) {
        await _service.create(fields);
      }
      if (mounted && result?.isPending == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Prospecto guardado. Se sincronizará cuando haya conexión.',
            ),
          ),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(AppPalette palette) =>
      _prospectFieldDecoration(palette);

  Widget _labeled(String label, {required Widget child}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [_FieldLabel(label), child],
  );
  Widget _field(
    String name, {
    bool required = false,
    bool numeric = false,
    int lines = 1,
  }) {
    final palette = AppPalette.of(context);
    return _labeled(
      '$name${required ? '*' : ''}',
      child: TextFormField(
        key: ValueKey('prospect-$name'),
        controller: _fields[name],
        style: AppTypography.cardTitle.copyWith(color: palette.fieldForeground),
        cursorColor: palette.fieldForeground,
        minLines: lines > 1 ? 2 : 1,
        maxLines: lines > 1 ? 4 : 1,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : name == 'Email'
            ? TextInputType.emailAddress
            : name == 'Teléfono'
            ? TextInputType.phone
            : lines > 1
            ? TextInputType.multiline
            : TextInputType.text,
        decoration: _decoration(palette).copyWith(
          prefixText: name == 'Precio completo del lote' ? '\$ ' : null,
        ),
        validator: numeric
            ? ProspectValidators.number
            : name == 'Email'
            ? ProspectValidators.email
            : name == 'Teléfono'
            ? ProspectValidators.phone
            : required
            ? ProspectValidators.requiredText
            : null,
      ),
    );
  }

  Widget _dateTimeButton(String label, VoidCallback onPressed) =>
      _PickerButton(label: label, onPressed: onPressed);

  String _lotLabel(int id) =>
      LotCatalog.lotLabel(_lots.firstWhere((lot) => lot['id'] == id));

  Map<String, dynamic>? get _selectedLot =>
      LotCatalog.findById(_lots, _lot == 0 ? null : _lot);

  String? get _developmentName {
    for (final development in _developments) {
      if (development['id'] == _development) {
        return development['nombre']?.toString();
      }
    }
    return null;
  }

  Future<void> _selectActivityDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _activityDate,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (mounted && selected != null) {
      setState(() {
        _activityDate = selected;
        _scheduleError = null;
      });
    }
  }

  Future<void> _selectActivityTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _activityTime,
    );
    if (mounted && selected != null) {
      setState(() {
        _activityTime = selected;
        _scheduleError = null;
      });
    }
  }

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.x4),
    child: Text(
      title,
      style: sheetSectionStyle.copyWith(
        color: AppPalette.of(context).sheetInk,
        fontSize: 16,
      ),
    ),
  );
  Widget _dropdown<T>(
    String label,
    T value,
    List<T> values,
    ValueChanged<T> change, {
    String Function(T)? format,
  }) => _ProspectDropdown<T>(
    label,
    value: value,
    values: values,
    format: (item) => format?.call(item) ?? '$item',
    onChanged: (value) => setState(() => change(value)),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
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
                      'Nuevo prospecto',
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
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _heading('Información del contacto'),
                        const SizedBox(height: AppSpacing.x2),
                        for (final name in [
                          'Nombre',
                          'Email',
                          'Ciudad',
                          'Teléfono',
                        ])
                          _field(name, required: name != 'Email'),
                        _field('Empresa donde trabaja'),
                        _field('Ocupación'),
                        _heading('Origen y estado'),
                        const SizedBox(height: AppSpacing.x2),
                        if (_loading)
                          LinearProgressIndicator(
                            color: palette.brandFill,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surface,
                          ),
                        if (_origins.isNotEmpty) ...[
                          _dropdown<int>(
                            'Origen*',
                            _origin!,
                            _origins.map((v) => v['id'] as int).toList(),
                            (v) => _origin = v,
                            format: (id) =>
                                _origins.firstWhere(
                                      (v) => v['id'] == id,
                                    )['nombre']
                                    as String,
                          ),
                          if (_statuses.isNotEmpty)
                            _dropdown<int>(
                              'Status*',
                              _status!,
                              _statuses.map((v) => v['id'] as int).toList(),
                              (v) => _status = v,
                              format: (id) =>
                                  _statuses.firstWhere(
                                        (v) => v['id'] == id,
                                      )['nombre']
                                      as String,
                            ),
                          _dropdown<String>(
                            'Prioridad*',
                            _priority,
                            const ['caliente', 'tibio', 'frio'],
                            (value) => _priority = value,
                            format: (value) => switch (value) {
                              'caliente' => 'Caliente',
                              'tibio' => 'Tibio',
                              'frio' => 'Frío',
                              _ => value,
                            },
                          ),
                        ],
                        if (_error != null) ...[
                          Text(
                            _error!,
                            style: AppTypography.body.copyWith(
                              color: palette.fieldErrorInk,
                            ),
                          ),
                          if (_origins.isEmpty)
                            AppPressBounce(
                              child: TextButton(
                                onPressed: _loadCatalogs,
                                child: const Text('Reintentar'),
                              ),
                            ),
                        ],
                        _heading('Califica tu lead'),
                        const SizedBox(height: AppSpacing.x2),
                        for (final label in _qualification.keys)
                          _QualificationToggle(
                            label: label,
                            value: _qualification[label]!,
                            onChanged: (value) =>
                                setState(() => _qualification[label] = value),
                          ),
                        _field('Comentarios acerca del prospecto', lines: 3),
                        _heading('Información de interés'),
                        const SizedBox(height: AppSpacing.x2),
                        if (_developments.isNotEmpty && _development != null)
                          _dropdown<int>(
                            'Desarrollo*',
                            _development!,
                            _developments
                                .map((item) => item['id'] as int)
                                .toList(),
                            _selectDevelopment,
                            format: (id) => _developments
                                .firstWhere(
                                  (item) => item['id'] == id,
                                )['nombre']
                                .toString(),
                          ),
                        if (LotCatalog.stageOptions(_lots).isNotEmpty)
                          _dropdown<int>(
                            'Etapa',
                            _stage,
                            [
                              0,
                              ...LotCatalog.stageOptions(_lots)
                                  .map((stage) => stage.id),
                            ],
                            (value) {
                              _stage = value;
                              if (_lot != 0 &&
                                  !LotCatalog.filterByStage(
                                    _lots,
                                    value,
                                  ).any((lot) => lot['id'] == _lot)) {
                                _lot = 0;
                              }
                            },
                            format: (id) => id == 0
                                ? 'Todas las etapas'
                                : LotCatalog.stageOptions(_lots)
                                      .firstWhere((stage) => stage.id == id)
                                      .label,
                          ),
                        _dropdown<int>(
                          'Lote',
                          _lot,
                          [
                            0,
                            ...LotCatalog.filterByStage(
                              _lots,
                              _stage,
                            ).map((lot) => lot['id'] as int),
                          ],
                          (value) => _lot = value,
                          format: (id) =>
                              id == 0 ? 'Sin lote seleccionado' : _lotLabel(id),
                        ),
                        if (_selectedLot case final lot?)
                          SelectedLotCard(
                            lot: lot,
                            backgroundColor: palette.brandFill,
                            foregroundColor: palette.onBrand,
                            developmentFallback: _developmentName,
                          ),
                        _heading('Primer seguimiento'),
                        const SizedBox(height: AppSpacing.x2),
                        KeyedSubtree(
                          key: const ValueKey('first-follow-up'),
                          child: _dropdown<bool>(
                            '¿Agendar primer seguimiento?',
                            _firstFollowUp,
                            const [false, true],
                            (value) {
                              _firstFollowUp = value;
                              _scheduleError = null;
                            },
                            format: (value) => value
                                ? 'Sí, agregar seguimiento'
                                : 'No, por ahora',
                          ),
                        ),
                        if (_firstFollowUp) ...[
                          _dropdown<String>(
                            'Tipo*',
                            _activityType,
                            const ['seguimiento', 'visita_presencial', 'tarea'],
                            (value) => _activityType = value,
                            format: (value) => switch (value) {
                              'seguimiento' => 'Seguimiento',
                              'visita_presencial' => 'Visita presencial',
                              'tarea' => 'Tarea',
                              _ => value,
                            },
                          ),
                          if (_activityType == 'seguimiento')
                            _dropdown<String>(
                              'Medio de contacto*',
                              _contactMedium,
                              const [
                                'llamada',
                                'whatsapp',
                                'facebook',
                                'correo',
                              ],
                              (value) => _contactMedium = value,
                              format: (value) => switch (value) {
                                'llamada' => 'Llamada',
                                'whatsapp' => 'WhatsApp',
                                'facebook' => 'Facebook',
                                'correo' => 'Correo',
                                _ => value,
                              },
                            ),
                          if (_activityType == 'visita_presencial')
                            _dropdown<String>('Lugar*', _location, const [
                              'Lote',
                              'Oficina',
                              'Otro',
                            ], (value) => _location = value),
                          _labeled(
                            'Fecha y hora*',
                            child: Wrap(
                              spacing: AppSpacing.x3,
                              runSpacing: AppSpacing.x3,
                              children: [
                                _dateTimeButton(
                                  '${_activityDate.day.toString().padLeft(2, '0')}/${_activityDate.month.toString().padLeft(2, '0')}/${_activityDate.year}',
                                  _selectActivityDate,
                                ),
                                _dateTimeButton(
                                  _activityTime.format(context),
                                  _selectActivityTime,
                                ),
                              ],
                            ),
                          ),
                          _dropdown<int>(
                            'Recordatorio*',
                            _reminderMinutes,
                            const [5, 15, 30, 60],
                            (value) {
                              _reminderMinutes = value;
                              _scheduleError = null;
                            },
                            format: (value) => '$value minutos antes',
                          ),
                          _field(
                            'Descripción del primer seguimiento',
                            required: _activityType != 'visita_presencial',
                            lines: 3,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_scheduleError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x4),
                      child: Text(
                        _scheduleError!,
                        style: AppTypography.body.copyWith(
                          color: palette.fieldErrorInk,
                        ),
                      ),
                    ),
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
                          key: const ValueKey('save-prospect'),
                          label: _saving ? 'Guardando…' : 'Guardar',
                          color: palette.brandFill,
                          foreground: palette.onBrand,
                          onPressed: _saving || _loading || _origin == null
                              ? null
                              : _save,
                        ),
                      ),
                    ],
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

class _QualificationToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _QualificationToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Semantics(
      label: label,
      toggled: value,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(AppSpacing.radius8),
          child: SizedBox(
            height: AppSpacing.x12,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.cardTitle.copyWith(
                      color: palette.sheetInk,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 76,
                  height: 30,
                  padding: const EdgeInsets.all(AppSpacing.radius6),
                  decoration: BoxDecoration(
                    color: value ? palette.brandFill : palette.dangerFill,
                    borderRadius: BorderRadius.circular(AppSpacing.radius8),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 180),
                    alignment: value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: AppSpacing.x8,
                      height: 18,
                      decoration: BoxDecoration(
                        color: palette.onBrand,
                        borderRadius: BorderRadius.circular(AppSpacing.radius6),
                      ),
                      child: Icon(
                        value ? Icons.check_rounded : Icons.close_rounded,
                        size: 15,
                        color: palette.brandFill,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _prospectFieldDecoration(AppPalette palette) => InputDecoration(
  filled: true,
  fillColor: palette.fieldFill,
  contentPadding: const EdgeInsets.symmetric(
    horizontal: AppSpacing.x3,
    vertical: AppSpacing.x1,
  ),
  constraints: const BoxConstraints(minHeight: AppSpacing.x12),
  border: const OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radius8)),
    borderSide: BorderSide.none,
  ),
  enabledBorder: const OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radius8)),
    borderSide: BorderSide.none,
  ),
  errorMaxLines: 2,
);

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.x2, bottom: AppSpacing.x1),
      child: Text(
        text,
        style: AppTypography.cardTitle.copyWith(color: palette.sheetInk),
      ),
    );
  }
}

class _ProspectDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> values;
  final String Function(T) format;
  final ValueChanged<T> onChanged;

  const _ProspectDropdown(
    this.label, {
    required this.value,
    required this.values,
    required this.format,
    required this.onChanged,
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
          dropdownColor: Theme.of(context).colorScheme.surface,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: AppSpacing.icon16,
            color: palette.fieldForeground,
          ),
          style: textStyle,
          decoration: _prospectFieldDecoration(palette),
          items: values
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    format(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              )
              .toList(),
          selectedItemBuilder: (context) => values
              .map(
                (item) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    format(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              )
              .toList(),
          onChanged: (item) {
            if (item != null) onChanged(item);
          },
        ),
      ],
    );
  }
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
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: foreground,
        minimumSize: const Size.fromHeight(AppSpacing.x12),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius8),
        ),
        textStyle: AppTypography.button.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(label),
    ),
  );
}
