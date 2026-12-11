import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/presentation/screens/screens.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_detail_widgets.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_call_information.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_status.dart';
import 'package:callerapp_frontend/presentation/models/prospect_history_models.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/presentation/models/contact_medium.dart';
import 'package:callerapp_frontend/services/agenda_service.dart';
import 'package:callerapp_frontend/services/business_clock.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:callerapp_frontend/repositories/prospects_repository.dart';
import 'package:callerapp_frontend/data/local/pending_operations_store.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_bottom_sheet.dart';

class _FollowUpActivityDraft {
  const _FollowUpActivityDraft({
    required this.date,
    required this.medium,
    required this.reminderMinutes,
    required this.description,
  });

  final DateTime date;
  final String medium;
  final int reminderMinutes;
  final String description;
}

class ProspectFollowUpForm extends StatefulWidget {
  final ProspectRecord prospect;
  final ValueChanged<String> onSaved;
  final ProspectsService? prospectsService;
  final ProspectsRepository? repository;
  final bool telephoneCallCompleted;
  final AgendaActivity? sourceActivity;
  final ContactMedium? initialMedium;
  final Future<List<AgendaActivity>> Function()? loadActivities;
  final ValueChanged<AgendaActivity>? onOpenActivity;
  final ValueChanged<ProspectRecord>? onProspectUpdated;
  final ValueChanged<ContactMedium?>? onMediumChanged;
  final ValueChanged<AgendaActivity?>? onPendingActivityChanged;
  final bool initialContactSuccess;
  final bool readOnly;
  final bool callInProgress;
  final int? llamadaId;
  final int callResultRevision;
  final ValueChanged<bool>? onDirtyChanged;
  final int refreshRevision;
  const ProspectFollowUpForm({
    super.key,
    required this.prospect,
    required this.onSaved,
    this.prospectsService,
    this.repository,
    this.telephoneCallCompleted = false,
    this.sourceActivity,
    this.initialMedium,
    this.loadActivities,
    this.onOpenActivity,
    this.onProspectUpdated,
    this.onMediumChanged,
    this.onPendingActivityChanged,
    this.initialContactSuccess = false,
    this.readOnly = false,
    this.callInProgress = false,
    this.llamadaId,
    this.callResultRevision = 0,
    this.onDirtyChanged,
    this.refreshRevision = 0,
  });
  @override
  State<ProspectFollowUpForm> createState() => _ProspectFollowUpFormState();
}

class _ProspectFollowUpFormState extends State<ProspectFollowUpForm> {
  final _notes = TextEditingController();
  final _activityDescription = TextEditingController();
  final _activityForm = GlobalKey<FormState>();
  late final ProspectsService _service;
  late final ProspectsRepository _repository;
  late final AgendaService _agendaService;
  late String _status;
  late String _method;
  late String _priority = widget.prospect.temperature;
  bool _success = false;
  late bool _schedule;
  late DateTime _activityDate;
  late TimeOfDay _activityTime;
  String _activityMedium = 'llamada';
  int _reminderMinutes = 15;
  _FollowUpActivityDraft? _activityDraft;
  bool _saving = false;
  bool _loadingContext = true;
  bool _completionAcknowledged = false;
  bool _scheduleInitialized = false;
  String? _error;
  String? _contextError;
  List<AgendaActivity> _activeActivities = [];
  Map<String, dynamic>? _saved;
  String? _followUpOperationKey;
  ContactMedium? _lastNotifiedMedium;
  bool _hasNotifiedMedium = false;
  final Set<String> _dirtyControls = {};

  void _markDirty(String control) {
    if (widget.readOnly || _dirtyControls.contains(control)) return;
    setState(() => _dirtyControls.add(control));
    widget.onDirtyChanged?.call(true);
  }

  void _clearDirty() {
    if (_dirtyControls.isEmpty) return;
    setState(_dirtyControls.clear);
    widget.onDirtyChanged?.call(false);
  }

  bool get _requiresCompletedCall =>
      _selectedMedium == ContactMedium.llamada &&
      !widget.telephoneCallCompleted;
  bool get _hasRegisteredCallResult => widget.telephoneCallCompleted;

  void _showCallRequiredNotice() => setState(() {
    _error = 'Primero debes realizar una llamada.';
  });

  @override
  void initState() {
    super.initState();
    _service = widget.prospectsService ?? ProspectsService();
    _repository = widget.repository ?? ProspectsRepository(service: _service);
    _agendaService = AgendaService();
    _status = ProspectStatus.followUpInitial(widget.prospect.status);
    _method = _initialMethod();
    _success = widget.initialContactSuccess;
    if (widget.sourceActivity?.medium != null) {
      _method = _methodForActivity(widget.sourceActivity!.medium!);
      _notifyMediumChanged(ContactMedium.parse(widget.sourceActivity!.medium));
    } else if (widget.initialMedium != null && !widget.telephoneCallCompleted) {
      _method = _methodForActivity(widget.initialMedium!.activityValue);
    }
    final initial =
        widget.prospect.nextContact ??
        businessNow().add(const Duration(days: 1));
    _activityDate = DateUtils.dateOnly(initial);
    _activityTime = TimeOfDay.fromDateTime(initial);
    _schedule = false;
    _completionAcknowledged = widget.prospect.id == null;
    _loadActivityContext();
    if (widget.readOnly) _loadSavedFollowUp();
  }

  @override
  void didUpdateWidget(covariant ProspectFollowUpForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.telephoneCallCompleted &&
        widget.telephoneCallCompleted &&
        widget.sourceActivity?.medium == null) {
      _method = 'Llamada telefónica';
    }
    if (widget.llamadaId != null) _method = 'Llamada telefónica';
    if (oldWidget.callResultRevision != widget.callResultRevision) {
      _success = widget.initialContactSuccess;
    }
    final statuses = ProspectStatus.availableFrom(widget.prospect.status);
    if (!statuses.contains(_status)) {
      _status = ProspectStatus.followUpInitial(widget.prospect.status);
    }
    _notifyCurrentMedium();
  }

  Future<void> _loadSavedFollowUp() async {
    final activityId = widget.sourceActivity?.id;
    final prospectId = widget.prospect.id;
    if (activityId == null || prospectId == null) return;
    try {
      final history = await _service.contactHistory(prospectId);
      ProspectHistoryComment? saved;
      for (final item in history) {
        if (item.activityId == activityId) {
          saved = item;
          break;
        }
      }
      if (!mounted || saved == null) return;
      setState(() {
        _method = _methodForActivity(saved!.medium);
        _success = saved.results.contains(ProspectContactResult.answered);
        _notes.text = saved.comment;
        _schedule = saved.nextActivityId != null;
      });
    } on ProspectsException {
      // La actividad mantiene sus datos disponibles si el historial falla.
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    _activityDescription.dispose();
    if (widget.prospectsService == null) _service.dispose();
    if (widget.repository == null) _repository.dispose();
    _agendaService.dispose();
    super.dispose();
  }

  Future<void> _loadActivityContext() async {
    if (widget.prospect.id == null) {
      if (mounted) {
        setState(() => _loadingContext = false);
        _notifyMediumChanged(null);
      }
      return;
    }
    try {
      final activities =
          await (widget.loadActivities?.call() ?? _agendaService.fetch());
      if (!mounted) return;
      final active = activities
          .where(
            (activity) =>
                activity.prospectId == widget.prospect.id &&
                (activity.status == AgendaStatus.pending ||
                    activity.status == AgendaStatus.overdue),
          )
          .toList();
      setState(() {
        _activeActivities = active;
        _loadingContext = false;
        final followUp = _followUpToComplete;
        if (followUp?.medium != null && !widget.readOnly) {
          _method = _methodForActivity(followUp!.medium!);
        } else {
          _initializeWithoutPendingActivity();
        }
      });
      widget.onPendingActivityChanged?.call(_pendingFollowUp);
      final medium = _followUpToComplete?.medium;
      _notifyMediumChanged(
        medium == null ? _selectedAvailableMedium : ContactMedium.parse(medium),
      );
    } on AgendaException catch (error) {
      if (mounted) {
        if (widget.sourceActivity != null) {
          setState(() {
            _activeActivities = [widget.sourceActivity!];
            _loadingContext = false;
          });
          return;
        }
        setState(() {
          _contextError = error.message;
          _loadingContext = false;
        });
        _notifyMediumChanged(null);
      }
    }
  }

  void _notifyMediumChanged(ContactMedium? medium) {
    if (_hasNotifiedMedium && medium == _lastNotifiedMedium) return;
    _hasNotifiedMedium = true;
    _lastNotifiedMedium = medium;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onMediumChanged?.call(medium);
    });
  }

  String _initialMethod() {
    if (widget.llamadaId != null || widget.telephoneCallCompleted) {
      return 'Llamada telefónica';
    }
    if (ContactMedium.llamada.isAvailable(widget.prospect)) {
      return 'Llamada telefónica';
    }
    if (ContactMedium.correo.isAvailable(widget.prospect)) return 'Correo';
    if (widget.prospect.phone.trim().isNotEmpty) return 'WhatsApp';
    return 'Llamada telefónica';
  }

  ContactMedium? get _selectedMedium => switch (_method) {
    'Llamada telefónica' => ContactMedium.llamada,
    'WhatsApp' => ContactMedium.whatsapp,
    'Facebook' => ContactMedium.facebook,
    'Correo' => ContactMedium.correo,
    _ => ContactMedium.parse(_method),
  };

  ContactMedium? get _selectedAvailableMedium {
    if (widget.prospect.phone.trim().isEmpty &&
        widget.prospect.email.trim().isEmpty) {
      return null;
    }
    return _selectedMedium;
  }

  void _notifyCurrentMedium() {
    if (widget.prospect.id == null || _contextError != null) {
      _notifyMediumChanged(null);
      return;
    }
    final fixed = ContactMedium.parse(_followUpToComplete?.medium);
    _notifyMediumChanged(fixed ?? _selectedAvailableMedium);
  }

  void _initializeWithoutPendingActivity() {
    _completionAcknowledged = true;
    if (!_scheduleInitialized && !widget.readOnly) {
      _schedule = true;
      _scheduleInitialized = true;
    }
    _activityMedium =
        (_selectedAvailableMedium ?? ContactMedium.llamada).backendValue;
  }

  AgendaActivity? get _followUpToComplete {
    final source = widget.sourceActivity;
    if (source != null && source.isFollowUp) return source;
    for (final activity in _activeActivities) {
      if (activity.isFollowUp) return activity;
    }
    return null;
  }

  AgendaActivity? get _pendingFollowUp {
    final source = widget.sourceActivity;
    if (source != null &&
        source.isFollowUp &&
        (source.status == AgendaStatus.pending ||
            source.status == AgendaStatus.overdue)) {
      return source;
    }
    for (final activity in _activeActivities) {
      if (activity.isFollowUp &&
          (activity.status == AgendaStatus.pending ||
              activity.status == AgendaStatus.overdue)) {
        return activity;
      }
    }
    return null;
  }

  List<AgendaActivity> get _otherActiveActivities => _activeActivities
      .where(
        (activity) =>
            !activity.isFollowUp && activity.id != widget.sourceActivity?.id,
      )
      .toList();

  String _methodForActivity(String medium) => switch (medium) {
    'llamada' || 'telefono' => 'Llamada telefónica',
    'whatsapp' => 'WhatsApp',
    'facebook' => 'Facebook',
    'correo' => 'Correo',
    _ => medium,
  };

  String _methodToRestore() {
    final savedMethod = _saved?['method'] as String?;
    if (savedMethod != null) return savedMethod;

    final activityMedium = _followUpToComplete?.medium;
    if (activityMedium != null) return _methodForActivity(activityMedium);

    return _initialMethod();
  }

  void _cancel() {
    setState(() {
      _status =
          _saved?['status'] ??
          ProspectStatus.followUpInitial(widget.prospect.status);
      _method = _methodToRestore();
      _activityMedium = (_selectedMedium ?? ContactMedium.llamada).backendValue;
      _priority = _saved?['priority'] ?? widget.prospect.temperature;
      _notes.text = _saved?['notes'] ?? '';
      _success =
          _saved?['success'] ??
          (_hasRegisteredCallResult ? widget.initialContactSuccess : false);
      _schedule = _saved?['schedule'] ?? (_followUpToComplete == null);
      _activityDraft = _saved?['activity'] as _FollowUpActivityDraft?;
    });
    _notifyCurrentMedium();
    _clearDirty();
  }

  Future<void> _pickDate() async {
    final now = businessNow();
    final date = await showDatePicker(
      context: context,
      initialDate: _activityDate.isBefore(DateUtils.dateOnly(now))
          ? DateUtils.dateOnly(now)
          : _activityDate,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 5),
    );
    if (!mounted || date == null) return;
    setState(() {
      _activityDate = date;
      _activityDraft = null;
    });
    _markDirty('Fecha y hora');
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _activityTime,
    );
    if (!mounted || time == null) return;
    setState(() {
      _activityTime = time;
      _activityDraft = null;
    });
    _markDirty('Fecha y hora');
  }

  String _dateLabel(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  InputDecoration _decoration([bool changed = false]) => InputDecoration(
    filled: true,
    fillColor: changed
        ? Color.alphaBlend(
            AppColors.accentColor.withValues(alpha: .2),
            AppPalette.of(context).nestedFieldFill,
          )
        : AppPalette.of(context).nestedFieldFill,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x3,
      vertical: AppSpacing.x3,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: changed
          ? BorderSide(color: AppPalette.of(context).fieldForeground, width: 2)
          : BorderSide.none,
    ),
  );
  Widget _label(String label, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
        ),
        const SizedBox(height: AppSpacing.x1),
        child,
      ],
    ),
  );
  Widget _select(
    String label,
    String value,
    List<String> values,
    ValueChanged<String> change, {
    bool enabled = true,
  }) => _label(
    label,
    DropdownButtonFormField<String>(
      key: ValueKey('$label$value'),
      initialValue: value,
      isExpanded: true,
      style: AppTypography.body.copyWith(
        color: AppPalette.of(context).nestedSurfaceInk,
      ),
      selectedItemBuilder: (context) => values
          .map(
            (value) => Text(
              value,
              style: AppTypography.body.copyWith(
                color: AppPalette.of(context).nestedSurfaceInk,
              ),
            ),
          )
          .toList(),
      dropdownColor: AppPalette.of(context).nestedFieldFill,
      icon: Icon(
        Icons.keyboard_arrow_down,
        color: AppPalette.of(context).nestedSurfaceInk,
        size: AppSpacing.icon24,
      ),
      decoration: _decoration(_dirtyControls.contains(label)),
      items: values
          .map((v) => DropdownMenuItem(value: v, child: Text(v)))
          .toList(),
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      onChanged: enabled && !widget.readOnly
          ? (v) {
              _markDirty(label);
              setState(() => change(v!));
            }
          : null,
    ),
  );
  Widget _toggle(
    String label,
    bool value,
    ValueChanged<bool> onChanged, {
    bool enabled = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x2),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.body.copyWith(
              color: AppPalette.of(context).nestedSurfaceInk,
            ),
          ),
        ),
        Semantics(
          toggled: value,
          label: label,
          enabled: enabled && !widget.readOnly,
          child: InkWell(
            onTap: widget.readOnly || !enabled
                ? null
                : () {
                    _markDirty(label);
                    onChanged(!value);
                  },
            child: Container(
              width: 72,
              height: 28,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: value
                    ? AppColors.primaryColor
                    : AppColors.destructiveColor,
                borderRadius: BorderRadius.circular(AppSpacing.radius8),
                border: _dirtyControls.contains(label)
                    ? Border.all(
                        color: AppPalette.of(context).fieldForeground,
                        width: 2,
                      )
                    : null,
              ),
              child: Container(
                width: AppSpacing.icon32,
                height: AppSpacing.x5,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(AppSpacing.radius4),
                ),
                child: Icon(
                  value ? Icons.check_rounded : Icons.close_rounded,
                  size: AppSpacing.icon16,
                  color: value
                      ? AppColors.primaryColor
                      : AppColors.destructiveColor,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _scheduleButton(String label, VoidCallback onPressed) =>
      AppPressBounce(
        enabled: !widget.readOnly,
        child: TextButton(
          style: TextButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: AppColors.whiteColor,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.x3,
              vertical: AppSpacing.x2,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: AppTypography.button,
          ),
          onPressed: widget.readOnly ? null : onPressed,
          child: Text(label, style: AppTypography.body),
        ),
      );

  Widget _lockedField(String label, String value) => _label(
    label,
    Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x3,
      ),
      decoration: BoxDecoration(
        color: AppPalette.of(context).nestedFieldFill.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(AppSpacing.radius8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              style: AppTypography.body.copyWith(
                color: AppPalette.of(context).nestedSurfaceInk,
              ),
            ),
          ),
          Icon(
            Icons.lock_outline,
            color: AppPalette.of(context).nestedSurfaceInk,
            size: AppSpacing.icon20,
          ),
        ],
      ),
    ),
  );

  DateTime get _scheduledActivity => DateTime(
    _activityDate.year,
    _activityDate.month,
    _activityDate.day,
    _activityTime.hour,
    _activityTime.minute,
  );

  void _saveActivityDraft() {
    if (!_activityForm.currentState!.validate()) return;
    final scheduled = _scheduledActivity;
    if (!scheduled.isAfter(businessNow())) {
      setState(() => _error = 'Selecciona una fecha y hora futuras.');
      return;
    }
    setState(() {
      _error = null;
      _activityDraft = _FollowUpActivityDraft(
        date: scheduled,
        medium: _activityMedium,
        reminderMinutes: _reminderMinutes,
        description: _activityDescription.text.trim(),
      );
    });
  }

  Future<void> _saveFollowUp() async {
    if (_saving || _saved != null) return;
    if (_loadingContext || _contextError != null) {
      setState(
        () => _error = 'No se pudo validar la actividad que será completada.',
      );
      return;
    }
    if (!_completionAcknowledged) {
      setState(
        () => _error = 'Confirma el aviso de la actividad antes de guardar.',
      );
      return;
    }
    if (_schedule && _activityDraft == null) {
      setState(
        () => _error = 'Guarda primero los datos de la siguiente actividad.',
      );
      return;
    }
    if (_notes.text.trim().isEmpty) {
      final confirmed = await showAppConfirmationSheet(
        context: context,
        title: 'Confirmar seguimiento',
        message:
            'Notas de interaccion esta vacio ¿desea guardar el seguimiento?',
        secondaryLabel: 'CANCELAR',
        primaryLabel: 'GUARDAR',
      );
      if (confirmed != true || !mounted) return;
    }
    if (widget.prospect.id == null) {
      _saved = {
        'status': _status,
        'method': _method,
        'priority': _priority,
        'notes': _notes.text,
        'success': _success,
        'schedule': _schedule,
        'activity': _activityDraft,
      };
      widget.onSaved(
        '$_status · $_method${_notes.text.trim().isEmpty ? '' : ' · ${_notes.text.trim()}'}',
      );
      _clearDirty();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seguimiento guardado en esta vista.')),
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final contactMedium = switch (_method) {
      'Correo' => 'correo',
      'WhatsApp' => 'whatsapp',
      'Facebook' => 'facebook',
      _ => 'telefono',
    };
    final priority = switch (_priority) {
      'Frío' => 'frio',
      'Tibio' => 'tibio',
      _ => 'caliente',
    };
    try {
      final activity = _schedule ? _activityDraft : null;
      final fields = <String, dynamic>{
        'estatus': _status,
        'prioridad': priority,
        'medio': contactMedium,
        'nota': _notes.text.trim(),
        'hubo_exito': _success,
        if (widget.llamadaId != null) 'llamada_id': widget.llamadaId,
        if (widget.sourceActivity?.id != null)
          'actividad_origen_id': widget.sourceActivity!.id,
        if (activity != null)
          'actividad': {
            'tipo': 'seguimiento',
            'prospecto_id': widget.prospect.id,
            'medio':
                ContactMedium.parse(activity.medium)?.activityValue ??
                activity.medium,
            'descripcion': activity.description,
            'programada_at': businessTimeToUtcIso8601(activity.date),
            'recordatorio_at': businessTimeToUtcIso8601(
              activity.date.subtract(
                Duration(minutes: activity.reminderMinutes),
              ),
            ),
          },
      };
      final result =
          widget.repository == null && widget.prospectsService != null
          ? null
          : await _repository.createFollowUp(
              widget.prospect,
              fields,
              operationKey: _followUpOperationKey ??=
                  PendingOperationsStore.newOperationKey(),
            );
      if (result == null) {
        await _service.createFollowUp(
          widget.prospect.id!,
          fields,
          operationKey: _followUpOperationKey ??=
              PendingOperationsStore.newOperationKey(),
        );
      }
      _saved = {
        'status': _status,
        'method': _method,
        'priority': _priority,
        'notes': _notes.text,
        'success': _success,
        'schedule': _schedule,
        'activity': _activityDraft,
      };
      if (result?.prospect case final updated?) {
        widget.onProspectUpdated?.call(updated);
      }
      widget.onSaved(
        '$_status · $_method${_notes.text.trim().isEmpty ? '' : ' · ${_notes.text.trim()}'}',
      );
      _clearDirty();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result?.isPending == true
                  ? 'Seguimiento guardado. Se sincronizará cuando haya conexión.'
                  : activity == null
                  ? 'Seguimiento guardado.'
                  : 'Seguimiento y siguiente actividad guardados.',
            ),
          ),
        );
      }
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _activityEditor() => Form(
    key: _activityForm,
    child: Container(
      key: const ValueKey('follow-up-activity-form'),
      margin: const EdgeInsets.only(top: AppSpacing.x2, bottom: AppSpacing.x2),
      padding: const EdgeInsets.all(AppSpacing.x2),
      decoration: BoxDecoration(
        color: AppPalette.of(context).nestedSurfaceFill,
        borderRadius: BorderRadius.circular(AppSpacing.radius12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _lockedField('Tipo', 'Seguimiento'),
          _lockedField('Prospecto', widget.prospect.name),
          _select(
            'Medio de contacto',
            _activityMedium,
            const ['llamada', 'whatsapp', 'facebook', 'correo'],
            (value) {
              _activityMedium = value;
              _activityDraft = null;
            },
          ),
          _label(
            'Fecha y hora',
            Wrap(
              spacing: 8,
              runSpacing: AppSpacing.x2,
              children: [
                _scheduleButton(_dateLabel(_activityDate), _pickDate),
                _scheduleButton(_activityTime.format(context), _pickTime),
              ],
            ),
          ),
          _select(
            'Recordatorio',
            _reminderMinutes.toString(),
            const ['5', '15', '30', '60'],
            (value) {
              _reminderMinutes = int.parse(value);
              _activityDraft = null;
            },
          ),
          _label(
            'Descripción',
            TextFormField(
              key: const ValueKey('follow-up-activity-description'),
              controller: _activityDescription,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              minLines: 3,
              maxLines: 6,
              style: AppTypography.body.copyWith(
                color: AppPalette.of(context).nestedSurfaceInk,
              ),
              decoration: _decoration(
                _dirtyControls.contains('Descripción de siguiente actividad'),
              ),
              onChanged: (_) {
                _markDirty('Descripción de siguiente actividad');
                setState(() => _activityDraft = null);
              },
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'La descripción es obligatoria'
                  : null,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: AppPressBounce(
              child: FilledButton(
                key: const ValueKey('save-follow-up-activity'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.whiteColor,
                  minimumSize: const Size.fromHeight(AppSpacing.x12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radius8),
                  ),
                  textStyle: AppTypography.button,
                ),
                onPressed: _saveActivityDraft,
                child: const Text('GUARDAR ACTIVIDAD'),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _activitySummary(_FollowUpActivityDraft activity) => Container(
    key: const ValueKey('follow-up-activity-summary'),
    width: double.infinity,
    margin: const EdgeInsets.only(top: AppSpacing.x2, bottom: AppSpacing.x2),
    padding: const EdgeInsets.all(AppSpacing.x3),
    decoration: BoxDecoration(
      color: AppColors.primaryColor,
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Seguimiento · ${widget.prospect.name}',
          style: AppTypography.bodyStrong.copyWith(
            color: AppColors.whiteColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '${_dateLabel(activity.date)} · ${TimeOfDay.fromDateTime(activity.date).format(context)} · ${activity.medium}',
          style: AppTypography.bodySmall.copyWith(color: AppColors.whiteColor),
        ),
        Text(
          activity.description,
          style: AppTypography.bodySmall.copyWith(color: AppColors.whiteColor),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: AppPressBounce(
            child: TextButton.icon(
              key: const ValueKey('edit-follow-up-activity'),
              onPressed: () => setState(() => _activityDraft = null),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('EDITAR'),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _activityContextNotice() {
    if (_loadingContext) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(
          color: AppPalette.of(context).nestedSurfaceFill,
        ),
      );
    }
    if (_contextError != null) {
      return Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(AppSpacing.x3),
        decoration: BoxDecoration(
          color: AppColors.destructiveColor,
          borderRadius: BorderRadius.circular(AppSpacing.radius8),
        ),
        child: Column(
          children: [
            Text(_contextError!),
            AppPressBounce(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _loadingContext = true;
                    _contextError = null;
                  });
                  _loadActivityContext();
                },
                child: Text(
                  'REINTENTAR',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final activity = _followUpToComplete;
    final message = activity == null
        ? 'Este prospecto no tiene una actividad pendiente. Al guardar se registrará el contacto; puedes programar el siguiente para no dejarlo sin seguimiento.'
        : widget.sourceActivity?.id == activity.id
        ? 'Al guardar se completará el seguimiento programado para el ${_dateLabel(activity.date)} a las ${TimeOfDay.fromDateTime(activity.date).format(context)}.'
        : 'Al guardar se completará el seguimiento programado para el ${_dateLabel(activity.date)} a las ${TimeOfDay.fromDateTime(activity.date).format(context)}.';
    return Container(
      key: const ValueKey('follow-up-completion-notice'),
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.x2, bottom: AppSpacing.x2),
      padding: const EdgeInsets.all(AppSpacing.x3),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(AppSpacing.radius8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            message,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.whiteColor,
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Wrap(
            alignment: WrapAlignment.start,
            spacing: 8,
            runSpacing: AppSpacing.x2,
            children: [
              if (activity != null && widget.onOpenActivity != null)
                AppPressBounce(
                  child: FilledButton.icon(
                    key: const ValueKey('open-follow-up-completion-activity'),
                    onPressed: () => widget.onOpenActivity!(activity),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.noticeActionFill,
                      foregroundColor: AppColors.whiteColor,
                      minimumSize: const Size(0, AppSpacing.x10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radius8),
                      ),
                      textStyle: AppTypography.label,
                    ),
                    icon: const Icon(Iconsax.document_text_copy),
                    label: const Text('Ver actividad'),
                  ),
                ),
              if (activity != null)
                AppPressBounce(
                  child: FilledButton.icon(
                    key: const ValueKey('acknowledge-follow-up-completion'),
                    onPressed: _completionAcknowledged
                        ? null
                        : () => setState(() {
                            _completionAcknowledged = true;
                            _error = null;
                          }),
                    style: FilledButton.styleFrom(
                      backgroundColor: _completionAcknowledged
                          ? AppColors.noticePrimaryActionDoneFill
                          : AppColors.noticePrimaryActionFill,
                      minimumSize: const Size(0, AppSpacing.x10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radius8),
                      ),
                      textStyle: AppTypography.label,
                    ),
                    icon: Icon(
                      _completionAcknowledged
                          ? Iconsax.tick_circle
                          : Icons.info_outline,
                      color: _completionAcknowledged
                          ? AppColors.noticePrimaryActionDoneInk
                          : AppColors.whiteColor,
                    ),
                    label: Text(
                      _completionAcknowledged ? 'Confirmado' : 'Entendido',
                      style: TextStyle(
                        color: _completionAcknowledged
                            ? AppColors.noticePrimaryActionDoneInk
                            : AppColors.whiteColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _otherActivityNotice(AgendaActivity activity) => InkWell(
    key: ValueKey('other-active-activity-${activity.id}'),
    onTap: widget.onOpenActivity == null
        ? null
        : () => widget.onOpenActivity!(activity),
    borderRadius: BorderRadius.circular(AppSpacing.radius12),
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppSpacing.x3),
      decoration: BoxDecoration(
        color: AppPalette.of(context).noticeFill,
        borderRadius: BorderRadius.circular(AppSpacing.radius12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppPalette.of(context).noticeInk),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Existe otra actividad pendiente: ${activity.title} · ${_dateLabel(activity.date)} ${TimeOfDay.fromDateTime(activity.date).format(context)}. No se modificará al guardar.',
            ),
          ),
          if (widget.onOpenActivity != null)
            Icon(Icons.chevron_right, color: AppPalette.of(context).noticeInk),
        ],
      ),
    ),
  );

  ButtonStyle _formButtonStyle(Color background) => FilledButton.styleFrom(
    backgroundColor: background,
    disabledBackgroundColor: background.withValues(alpha: .4),
    foregroundColor: AppColors.whiteColor,
    disabledForegroundColor: AppColors.whiteColor.withValues(alpha: .4),
    minimumSize: const Size.fromHeight(AppSpacing.x12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
    ),
    textStyle: AppTypography.button,
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ProspectDetailPanel(
        initiallyExpanded: true,
        nested: true,
        headerColor: AppPalette.of(context).panelHeaderFill,
        bodyColor: AppPalette.of(context).panelBodyFill,
        title: 'Acerca del seguimiento',
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.x2),
          decoration: BoxDecoration(
            color: AppPalette.of(context).nestedSurfaceFill,
            borderRadius: BorderRadius.circular(AppSpacing.radius12),
          ),
          child: Column(
            children: [
              _select(
                'Estatus de seguimiento',
                _status,
                ProspectStatus.availableFrom(widget.prospect.status),
                (v) => _status = v,
              ),
              _select(
                '¿Cómo intentaste contactarlo?',
                _method,
                ['Llamada telefónica', 'WhatsApp', 'Facebook', 'Correo'],
                (v) {
                  _method = v;
                  _activityMedium =
                      (_selectedMedium ?? ContactMedium.llamada).backendValue;
                  _notifyCurrentMedium();
                },
                enabled:
                    _followUpToComplete?.medium == null &&
                    widget.llamadaId == null,
              ),
              if (widget.prospect.phone.trim().isEmpty &&
                  widget.prospect.email.trim().isEmpty)
                Container(
                  key: const ValueKey('follow-up-missing-contact-data'),
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).noticeFill,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Sin teléfono ni correo registrados',
                    style: TextStyle(color: AppPalette.of(context).noticeInk),
                  ),
                ),
              _select('Prioridad del prospecto', _priority, [
                'Caliente',
                'Tibio',
                'Frío',
              ], (v) => _priority = v),
              const SizedBox(height: AppSpacing.x2),
              _toggle(
                '¿Hubo éxito en el contacto?',
                _success,
                (v) => setState(() => _success = v),
                enabled: !_hasRegisteredCallResult,
              ),
              const SizedBox(height: AppSpacing.x2),
              _label(
                'Notas de la interacción',
                TextField(
                  key: const ValueKey('follow-up-notes'),
                  controller: _notes,
                  onChanged: (_) => _markDirty('Notas de la interacción'),
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  readOnly: widget.readOnly,
                  minLines: 3,
                  maxLines: 6,
                  style: AppTypography.body.copyWith(
                    color: AppPalette.of(context).nestedSurfaceInk,
                  ),
                  decoration: _decoration(
                    _dirtyControls.contains('Notas de la interacción'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              _toggle(
                '¿Programar siguiente contacto?',
                _schedule,
                (v) => setState(() {
                  _schedule = v;
                  _error = null;
                }),
              ),
              if (_schedule && _activityDraft == null && !widget.readOnly)
                _activityEditor(),
              if (_schedule && _activityDraft != null)
                _activitySummary(_activityDraft!),
              if (!widget.readOnly) ...[
                _activityContextNotice(),
                for (final activity in _otherActiveActivities)
                  _otherActivityNotice(activity),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    key: const ValueKey('follow-up-save-error'),
                    style: TextStyle(
                      color: AppPalette.of(context).fieldErrorInk,
                    ),
                  ),
                ),
              if (!widget.readOnly) ...[
                if (widget.callInProgress)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Registra el resultado de la llamada antes de guardar el seguimiento.',
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppPressBounce(
                        enabled: !_saving,
                        child: FilledButton(
                          style: _formButtonStyle(AppColors.destructiveColor),
                          onPressed: _saving ? null : _cancel,
                          child: const Text('Cancelar'),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(
                      child: Semantics(
                        button: true,
                        enabled:
                            !_requiresCompletedCall &&
                            !widget.callInProgress &&
                            !_saving,
                        child: GestureDetector(
                          key: const ValueKey('follow-up-save-area'),
                          behavior: HitTestBehavior.opaque,
                          onTap: _requiresCompletedCall
                              ? _showCallRequiredNotice
                              : null,
                          child: AppPressBounce(
                            child: FilledButton(
                              style: _formButtonStyle(AppColors.primaryColor),
                              onPressed:
                                  _saving ||
                                      _requiresCompletedCall ||
                                      widget.callInProgress
                                  ? null
                                  : _saveFollowUp,
                              child: Text(_saving ? 'Guardando…' : 'Guardar'),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.x4),
      ProspectCallInformation(prospect: widget.prospect),
    ],
  );
}
