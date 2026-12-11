import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_catalog_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/selected_lot_card.dart';
import 'package:callerapp_frontend/presentation/validators/profile_validators.dart';
import 'package:callerapp_frontend/repositories/prospects_repository.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:callerapp_frontend/services/phone_number.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/presentation/models/prospect_type.dart';

class ProspectDataForm extends StatefulWidget {
  final ProspectRecord prospect;
  final ValueChanged<String> onSaved;
  final ProspectsService? prospectsService;
  final ProspectsRepository? repository;
  final bool readOnly;
  final ValueChanged<ProspectRecord>? onProspectUpdated;
  final ValueChanged<bool>? onDirtyChanged;
  final int refreshRevision;

  const ProspectDataForm({
    super.key,
    required this.prospect,
    required this.onSaved,
    this.prospectsService,
    this.repository,
    this.readOnly = false,
    this.onProspectUpdated,
    this.onDirtyChanged,
    this.refreshRevision = 0,
  });

  @override
  State<ProspectDataForm> createState() => _ProspectDataFormState();
}

class _ProspectDataFormState extends State<ProspectDataForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.prospect.name);
  late final _city = TextEditingController(text: widget.prospect.city);
  late final _phone = TextEditingController(text: widget.prospect.phone);
  late final _email = TextEditingController(text: widget.prospect.email);
  late final _company = TextEditingController(text: widget.prospect.company);
  late final _occupation = TextEditingController(
    text: widget.prospect.occupation,
  );
  late final _origin = TextEditingController(text: widget.prospect.origin);
  late final _prospectType = TextEditingController(
    text: prospectTypeLabel(widget.prospect.tipoProspecto),
  );
  late final _comment = TextEditingController(
    text: widget.prospect.comments ?? '',
  );
  Map<String, String>? _saved;
  int? _savedDevelopmentId, _savedLotId;
  late final ProspectsService _service;
  late final ProspectsRepository _repository;
  List<Map<String, dynamic>> _developments = const [];
  List<Map<String, dynamic>> _lots = const [];
  late int? _developmentId = widget.prospect.interestDevelopmentId;
  late int? _lotId = widget.prospect.interestLotId;
  int _stageId = 0;
  bool _loading = false;
  bool _saving = false;
  String? _error;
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

  Map<String, dynamic>? get _selectedLot => LotCatalog.findById(_lots, _lotId);

  String? get _developmentName {
    for (final development in _developments) {
      if (development['id'] == _developmentId) {
        return development['nombre']?.toString();
      }
    }
    return widget.prospect.interestDevelopment;
  }

  @override
  void initState() {
    super.initState();
    _savedDevelopmentId = widget.prospect.interestDevelopmentId;
    _savedLotId = widget.prospect.interestLotId;
    _service = widget.prospectsService ?? ProspectsService();
    _repository = widget.repository ?? ProspectsRepository(service: _service);
    _loadInterests();
  }

  @override
  void didUpdateWidget(covariant ProspectDataForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision &&
        _dirtyControls.isEmpty) {
      final prospect = widget.prospect;
      _name.text = prospect.name;
      _city.text = prospect.city;
      _phone.text = prospect.phone;
      _email.text = prospect.email;
      _company.text = prospect.company;
      _occupation.text = prospect.occupation;
      _origin.text = prospect.origin;
      _prospectType.text = prospectTypeLabel(prospect.tipoProspecto);
      _comment.text = prospect.comments ?? '';
      _developmentId = prospect.interestDevelopmentId;
      _lotId = prospect.interestLotId;
      _savedDevelopmentId = _developmentId;
      _savedLotId = _lotId;
      _saved = null;
      _stageId = 0;
      _lots = const [];
      unawaited(_loadInterests());
      return;
    }
    final developmentChanged =
        oldWidget.prospect.interestDevelopmentId !=
        widget.prospect.interestDevelopmentId;
    final lotChanged =
        oldWidget.prospect.interestLotId != widget.prospect.interestLotId;
    if (!developmentChanged && !lotChanged) return;
    if (developmentChanged &&
        !_dirtyControls.contains('Desarrollo de interés')) {
      _developmentId = widget.prospect.interestDevelopmentId;
      _savedDevelopmentId = _developmentId;
      _lotId = widget.prospect.interestLotId;
      _savedLotId = _lotId;
      _stageId = 0;
      _lots = const [];
      if (_developmentId != null) _loadInterests();
    } else if (lotChanged && !_dirtyControls.contains('Lote de interés')) {
      _lotId = widget.prospect.interestLotId;
      _savedLotId = _lotId;
      final selectedLot = LotCatalog.findById(_lots, _lotId);
      _stageId = selectedLot == null
          ? 0
          : LotCatalog.stageIdOf(selectedLot) ?? 0;
    }
  }

  Future<void> _loadInterests() async {
    setState(() => _loading = true);
    try {
      final developments = await _repository.loadDevelopments();
      if (!mounted) return;
      _developmentId ??= developments.length == 1
          ? developments.single['id'] as int
          : null;
      final lots = _developmentId == null
          ? <Map<String, dynamic>>[]
          : await _repository.loadLots(_developmentId!);
      if (mounted) {
        setState(() {
          _developments = developments;
          _lots = lots;
          final selectedLot = LotCatalog.findById(lots, _lotId);
          final stages = LotCatalog.stageOptions(lots);
          _stageId = selectedLot == null
              ? (stages.length == 1 ? stages.single.id : 0)
              : LotCatalog.stageIdOf(selectedLot) ?? 0;
        });
      }
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<TextEditingController> get _controllers => [
    _name,
    _city,
    _phone,
    _email,
    _company,
    _occupation,
    _origin,
    _prospectType,
    _comment,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    if (widget.prospectsService == null) _service.dispose();
    if (widget.repository == null) _repository.dispose();
    super.dispose();
  }

  InputDecoration _decoration([bool changed = false]) => InputDecoration(
    filled: true,
    fillColor: changed
        ? Color.alphaBlend(
            AppPalette.of(context).headerBadgeForeground.withValues(alpha: .2),
            AppPalette.of(context).nestedFieldFill,
          )
        : AppPalette.of(context).nestedFieldFill,
    isDense: true,
    constraints: const BoxConstraints(minHeight: AppSpacing.x10),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x3,
      vertical: AppSpacing.x2,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
      borderSide: changed
          ? BorderSide(color: AppColors.accentColor, width: 2)
          : BorderSide.none,
    ),
    errorStyle: AppTypography.caption.copyWith(
      color: AppPalette.of(context).fieldErrorInk,
    ),
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    bool readOnly = false,
    int maxLines = 1,
    Key? fieldKey,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
        ),
        const SizedBox(height: AppSpacing.x1),
        TextFormField(
          key: fieldKey,
          controller: controller,
          onChanged: (_) => _markDirty(label),
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          readOnly: readOnly || widget.readOnly,
          maxLines: maxLines,
          style: AppTypography.body.copyWith(
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
          decoration: _decoration(_dirtyControls.contains(label)),
        ),
      ],
    ),
  );

  Widget _dropdown(
    String label,
    int? value,
    List<Map<String, dynamic>> items,
    String Function(Map<String, dynamic>) text,
    ValueChanged<int?>? changed, {
    bool openFromFirstItem = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
        ),
        const SizedBox(height: AppSpacing.x1),
        DropdownButtonFormField<int>(
          initialValue: openFromFirstItem
              ? null
              : items.any((item) => item['id'] == value)
              ? value
              : null,
          isExpanded: true,
          decoration: _decoration(_dirtyControls.contains(label)),
          dropdownColor: AppPalette.of(context).nestedFieldFill,
          style: AppTypography.body.copyWith(
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
          hint: openFromFirstItem && items.any((item) => item['id'] == value)
              ? Text(
                  style: AppTypography.body.copyWith(
                    color: AppPalette.of(context).nestedSurfaceInk,
                  ),
                  text(items.firstWhere((item) => item['id'] == value)),
                )
              : null,
          items: items
              .map(
                (item) => DropdownMenuItem<int>(
                  value: item['id'] as int,
                  child: Text(
                    text(item),
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(
                      color: AppPalette.of(context).nestedSurfaceInk,
                    ),
                  ),
                ),
              )
              .toList(),
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          onChanged: widget.readOnly || changed == null
              ? null
              : (value) {
                  _markDirty(label);
                  changed(value);
                },
        ),
      ],
    ),
  );

  void _cancel() {
    setState(() {
      _name.text = _saved?['name'] ?? widget.prospect.name;
      _city.text = _saved?['city'] ?? widget.prospect.city;
      _phone.text = _saved?['phone'] ?? widget.prospect.phone;
      _email.text = _saved?['email'] ?? widget.prospect.email;
      _company.text = _saved?['company'] ?? widget.prospect.company;
      _occupation.text = _saved?['occupation'] ?? widget.prospect.occupation;
      _origin.text = _saved?['origin'] ?? widget.prospect.origin;
      _comment.text = _saved?['comment'] ?? widget.prospect.comments ?? '';
      _developmentId =
          _savedDevelopmentId ?? widget.prospect.interestDevelopmentId;
      _lotId = _savedLotId ?? widget.prospect.interestLotId;
      final selectedLot = LotCatalog.findById(_lots, _lotId);
      _stageId = selectedLot == null
          ? 0
          : LotCatalog.stageIdOf(selectedLot) ?? 0;
      _formKey.currentState?.reset();
    });
    _clearDirty();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.prospect.id == null ||
        widget.prospect.channelId == null ||
        widget.prospect.statusId == null ||
        _developmentId == null) {
      setState(
        () => _error = 'Faltan datos para guardar. Actualiza el prospecto.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final qualification = widget.prospect.qualification
          .where((value) => value.trim().isNotEmpty)
          .toList();
      final fields = <String, dynamic>{
        'nombre': _name.text.trim(),
        'ciudad': _city.text.trim(),
        'telefono_normalizado': PhoneNumber.digits(_phone.text),
        'correo': _email.text.trim(),
        'nombre_compania': _company.text.trim(),
        'ocupacion': _occupation.text.trim(),
        'canal_id': widget.prospect.channelId,
        'estatus_id': widget.prospect.statusId,
        'campania_id': widget.prospect.campaignId,
        'comentario': _comment.text.trim(),
        if (qualification.isNotEmpty) 'calificacion': qualification,
        'desarrollo_interes_id': _developmentId,
        'lote_id': _lotId,
      };
      final development = _developments
          .cast<Map<String, dynamic>?>()
          .firstWhere(
            (item) => item?['id'] == _developmentId,
            orElse: () => null,
          );
      final lot = _lots.cast<Map<String, dynamic>?>().firstWhere(
        (item) => item?['id'] == _lotId,
        orElse: () => null,
      );
      final optimistic = widget.prospect.copyWith(
        name: _name.text.trim(),
        city: _city.text.trim(),
        phone: PhoneNumber.digits(_phone.text),
        email: _email.text.trim(),
        company: _company.text.trim(),
        occupation: _occupation.text.trim(),
        comments: _comment.text.trim(),
        interestDevelopmentId: _developmentId,
        interestDevelopment:
            development?['nombre']?.toString() ??
            widget.prospect.interestDevelopment,
        interestLotId: _lotId,
        clearInterestLot: _lotId == null,
        interestLot: _lotId == null
            ? 'Sin lote seleccionado'
            : lot?['numero_lote'] == null
            ? widget.prospect.interestLot
            : LotCatalog.lotLabel(lot!),
      );
      final result =
          widget.repository == null && widget.prospectsService != null
          ? null
          : await _repository.update(
              widget.prospect,
              fields,
              optimisticProspect: optimistic,
            );
      if (result == null) {
        await _service.update(widget.prospect.id!, fields);
      }
      _saved = {
        'name': _name.text.trim(),
        'city': _city.text.trim(),
        'phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'company': _company.text.trim(),
        'occupation': _occupation.text.trim(),
        'origin': _origin.text.trim(),
        'comment': _comment.text.trim(),
      };
      _savedDevelopmentId = _developmentId;
      _savedLotId = _lotId;
      if (!mounted) return;
      widget.onProspectUpdated?.call(result?.prospect ?? optimistic);
      widget.onSaved('Prospecto · Datos actualizados');
      _clearDirty();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result?.isPending == true
                ? 'Datos guardados. Se sincronizarán cuando haya conexión.'
                : 'Datos del prospecto actualizados.',
          ),
        ),
      );
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.x3),
    decoration: BoxDecoration(
      color: AppPalette.of(context).nestedSurfaceFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius12),
    ),
    child: Form(
      key: _formKey,
      child: Column(
        children: [
          _field(
            'Nombre',
            _name,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'El nombre es obligatorio'
                : null,
          ),
          _field('Ciudad', _city),
          _field(
            'Teléfono',
            _phone,
            fieldKey: const Key('prospect_phone_field'),
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d+\s()-]')),
            ],
            validator: (value) =>
                ProfileValidators.field(value, field: 'Teléfono'),
          ),
          _field(
            'Email',
            _email,
            keyboardType: TextInputType.emailAddress,
            validator: (value) =>
                ProfileValidators.field(value, field: 'Correo'),
          ),
          _field('Empresa', _company),
          _field('Ocupación', _occupation),
          _field(
            'Origen del prospecto',
            _origin,
            readOnly: true,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'El origen es obligatorio'
                : null,
          ),
          _field(
            'Tipo de prospecto',
            _prospectType,
            readOnly: true,
            fieldKey: const Key('prospect_type_field'),
          ),
          _field(
            'Comentario',
            _comment,
            maxLines: 3,
            fieldKey: const Key('prospect_comment_field'),
          ),
          if (_loading) const LinearProgressIndicator(),
          _dropdown(
            'Desarrollo de interés',
            _developmentId,
            _developments,
            (item) => item['nombre'] as String,
            _developments.length <= 1 || _saving
                ? null
                : (value) async {
                    setState(() {
                      _developmentId = value;
                      _stageId = 0;
                      _lotId = null;
                      _lots = const [];
                    });
                    if (value != null) {
                      try {
                        final lots = await _repository.loadLots(value);
                        if (mounted) {
                          setState(() {
                            _lots = lots;
                            final stages = LotCatalog.stageOptions(lots);
                            _stageId = stages.length == 1
                                ? stages.single.id
                                : 0;
                          });
                        }
                      } on ProspectsException catch (error) {
                        if (mounted) setState(() => _error = error.message);
                      }
                    }
                  },
          ),
          if (LotCatalog.stageOptions(_lots).isNotEmpty)
            _dropdown(
              'Etapa',
              _stageId,
              [
                {'id': 0, 'nombre': 'Todas las etapas'},
                ...LotCatalog.stageOptions(_lots)
                    .map((stage) => {'id': stage.id, 'nombre': stage.label}),
              ],
              (item) => item['nombre'] as String,
              _saving
                  ? null
                  : (value) => setState(() {
                      _stageId = value ?? 0;
                      if (_lotId != null &&
                          !LotCatalog.filterByStage(
                            _lots,
                            _stageId,
                          ).any((lot) => lot['id'] == _lotId)) {
                        _lotId = null;
                      }
                    }),
            ),
          _dropdown(
            'Lote de interés',
            _lotId ?? 0,
            [
              {'id': 0, 'numero_lote': null},
              ...LotCatalog.filterByStage(_lots, _stageId),
            ],
            (item) => item['id'] == 0
                ? 'Sin lote seleccionado'
                : LotCatalog.lotLabel(item),
            _saving
                ? null
                : (value) => setState(() => _lotId = value == 0 ? null : value),
            openFromFirstItem: true,
          ),
          if (_lotId != null && _selectedLot == null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x2),
              child: Text(
                'El lote guardado ya no está disponible. Selecciona otro.',
                style: AppTypography.caption.copyWith(
                  color: AppPalette.of(context).fieldErrorInk,
                ),
              ),
            ),
          if (_selectedLot case final lot?)
            SelectedLotCard(
              lot: lot,
              backgroundColor: AppPalette.of(context).nestedFieldFill,
              foregroundColor: AppPalette.of(context).nestedSurfaceInk,
              developmentFallback: _developmentName,
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x2),
              child: Text(
                _error!,
                style: AppTypography.caption.copyWith(
                  color: AppPalette.of(context).fieldErrorInk,
                ),
              ),
            ),
          if (!widget.readOnly) ...[
            const SizedBox(height: AppSpacing.x3),
            Row(
              children: [
                Expanded(
                  child: AppPressBounce(
                    enabled: !_saving,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.destructiveColor,
                        disabledBackgroundColor: AppColors.destructiveColor
                            .withValues(alpha: .4),
                        foregroundColor: AppColors.whiteColor,
                        disabledForegroundColor: AppColors.whiteColor
                            .withValues(alpha: .4),
                        minimumSize: const Size.fromHeight(AppSpacing.x11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius8,
                          ),
                        ),
                        textStyle: AppTypography.button,
                      ),
                      onPressed: _saving ? null : _cancel,
                      child: const Text('Cancelar', style: TextStyle(fontSize: 14)),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: AppPressBounce(
                    enabled: !_saving,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        disabledBackgroundColor: AppColors.primaryColor
                            .withValues(alpha: .4),
                        foregroundColor: AppColors.whiteColor,
                        disabledForegroundColor: AppColors.whiteColor
                            .withValues(alpha: .4),
                        minimumSize: const Size.fromHeight(AppSpacing.x11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius8,
                          ),
                        ),
                        textStyle: AppTypography.button,
                      ),
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Guardando…' : 'Guardar', style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}
