import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';

import 'dart:async';
import 'dart:convert';

import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:callerapp_frontend/repositories/prospects_repository.dart';
import 'package:callerapp_frontend/presentation/models/discovery_catalog.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_catalog_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/selected_lot_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_detail_widgets.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

class ProspectDiscoveryForm extends StatefulWidget {
  final ValueChanged<String> onSaved;
  final int? prospectId;
  final ProspectRecord? prospect;
  final ProspectsService? prospectsService;
  final ProspectsRepository? repository;
  final bool readOnly;
  final bool canAssignCloser;
  final ValueChanged<bool>? onDirtyChanged;
  final ValueChanged<ProspectRecord>? onProspectUpdated;
  final int refreshRevision;

  const ProspectDiscoveryForm({
    super.key,
    required this.onSaved,
    this.prospectId,
    this.prospect,
    this.prospectsService,
    this.repository,
    this.readOnly = false,
    this.canAssignCloser = true,
    this.onDirtyChanged,
    this.onProspectUpdated,
    this.refreshRevision = 0,
  });

  @override
  State<ProspectDiscoveryForm> createState() => _ProspectDiscoveryFormState();
}

class _ProspectDiscoveryFormState extends State<ProspectDiscoveryForm> {
  String? _property;
  final Set<String> _locations = {};
  String? _purpose;
  String? _payment;
  String? _investmentTime;
  final Set<String> _keyFactors = {};
  String? _previousExperience;
  final Set<String> _decisionMakers = {};
  int? _selectedLotId;
  int _selectedStageId = 0;
  int? _selectedDevelopmentId;
  int? _selectedCloserId;
  bool _knowsArea = false;
  bool _boughtBefore = false;
  bool _acceptsPromotions = true;
  bool _hasSpecificLot = false;
  bool _sendToCloser = false;

  final _areaNotes = TextEditingController();
  final _budget = TextEditingController();
  final _otherFactor = TextEditingController();
  final _whereBought = TextEditingController();
  final _experienceReason = TextEditingController();
  final _participantsOther = TextEditingController();
  final _additionalNotes = TextEditingController();
  late final ProspectsService _service;
  late final ProspectsRepository _repository;
  List<Map<String, dynamic>> _lots = const [];
  List<Map<String, dynamic>> _developments = const [];
  List<Map<String, dynamic>> _closers = const [];
  Map<String, Object?>? _saved;
  bool _showNeedErrors = false;
  bool _showPaymentErrors = false;
  bool _showMotivatorErrors = false;
  bool _showExperienceErrors = false;
  bool _showProcessErrors = false;
  bool _loading = false;
  bool _lotsLoading = false;
  bool _developmentsLoading = false;
  bool _closersLoading = false;
  bool _showCloserError = false;
  String? _savingSection;
  String? _serviceError;
  String? _lotsError;
  final Set<String> _dirtyControls = {};
  int _discoveryLoadRevision = 0;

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

  static const _propertyCodes = {
    'Departamento': 'departamento',
    'Casa': 'casa',
    'Terreno': 'terreno',
    'Local comercial': 'local_comercial',
    'Solo inversión': 'inversion',
  };
  static const _paymentCodes = {
    'Contado': 'contado',
    'Crédito con la empresa': 'credito_empresa',
    'Crédito bancario': 'credito_bancario',
  };
  static const _investmentCodes = {
    'Inmediato': 'inmediato',
    '6 meses': '6 meses',
    '2 años': '2 años',
    '2 años en adelante': '2 años en adelante',
  };
  static const _experienceOptions = [
    'Muy buena',
    'Buena',
    'Regular',
    'Mala',
    'Muy mala',
  ];
  static const _experienceCodes = {
    'Muy buena': 'muy_buena',
    'Buena': 'buena',
    'Regular': 'regular',
    'Mala': 'mala',
    'Muy mala': 'muy_mala',
  };
  @override
  void initState() {
    super.initState();
    _service = widget.prospectsService ?? ProspectsService();
    _repository = widget.repository ?? ProspectsRepository(service: _service);
    if (widget.prospectId != null) {
      _loadDiscovery();
      _loadDevelopments();
      _loadClosers();
    }
  }

  @override
  void didUpdateWidget(covariant ProspectDiscoveryForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      unawaited(reload());
    }
    final oldProspect = oldWidget.prospect;
    final prospect = widget.prospect;
    if (oldProspect == null || prospect == null) return;
    final developmentChanged =
        oldProspect.interestDevelopmentId != prospect.interestDevelopmentId;
    final lotChanged = oldProspect.interestLotId != prospect.interestLotId;
    if (!developmentChanged && !lotChanged) return;
    _discoveryLoadRevision++;
    if (developmentChanged &&
        !_dirtyControls.contains('Desarrollo de interés *')) {
      _selectedDevelopmentId = prospect.interestDevelopmentId;
      _selectedLotId = prospect.interestLotId;
      _hasSpecificLot = _selectedLotId != null;
      _selectedStageId = 0;
      _lots = const [];
      if (_selectedDevelopmentId != null) _loadLots();
    } else if (lotChanged &&
        !_dirtyControls.contains('Lote de interés *') &&
        !_dirtyControls.contains('¿Tiene interés en un lote específico?')) {
      _selectedLotId = prospect.interestLotId;
      _hasSpecificLot = _selectedLotId != null;
      final selectedLot = _selectedLot;
      _selectedStageId = selectedLot == null
          ? 0
          : LotCatalog.stageIdOf(selectedLot) ?? 0;
    }
  }

  /// Vuelve a leer catálogos y discovery desde el servidor.
  /// No sobrescribe secciones con cambios sin guardar.
  Future<void> reload() async {
    final id = widget.prospectId;
    if (!mounted || id == null || id < 1 || _dirtyControls.isNotEmpty) return;
    await _loadDevelopments();
    await _loadDiscovery();
  }

  @override
  void dispose() {
    _areaNotes.dispose();
    _budget.dispose();
    _otherFactor.dispose();
    _whereBought.dispose();
    _experienceReason.dispose();
    _participantsOther.dispose();
    _additionalNotes.dispose();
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
    contentPadding: const EdgeInsets.all(AppSpacing.x3),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
      borderSide: changed
          ? BorderSide(color: AppPalette.of(context).fieldForeground, width: 2)
          : BorderSide.none,
    ),
  );

  Widget _label(String text, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: AppTypography.bodyStrong.copyWith(
            fontWeight: FontWeight.w400,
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
    String? value,
    List<String> values,
    ValueChanged<String> change, {
    String? errorText,
  }) {
    final items = [...values];
    if (value != null && !items.contains(value)) items.add(value);
    return _label(
      label,
      DropdownButtonFormField<String>(
        key: ValueKey('$label-$value'),
        initialValue: value,
        isExpanded: true,
        dropdownColor: AppPalette.of(context).nestedFieldFill,
        icon: Icon(
          Icons.keyboard_arrow_down,
          color: AppPalette.of(context).nestedSurfaceInk,
          size: AppSpacing.icon24,
        ),
        style: AppTypography.bodyStrong.copyWith(
          color: AppPalette.of(context).nestedSurfaceInk,
          fontWeight: FontWeight.w400,
        ),
        decoration: _decoration(_dirtyControls.contains(label))
            .copyWith(errorText: errorText),
        hint: Text(
          'Seleccione una opción',
          style: AppTypography.bodyStrong.copyWith(
            color: AppPalette.of(context).fieldHint,
            fontWeight: FontWeight.w400,
          ),
        ),
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        onChanged: (item) {
          _markDirty(label);
          setState(() => change(item!));
        },
      ),
    );
  }

  Widget _multiSelectChips(
    String label,
    List<String> options,
    Set<String> selected, {
    String? errorText,
  }) => _label(
    label,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.start,
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: options.map((option) {
              final isSelected = selected.contains(option);
              return FilterChip(
                label: Text(option),
                selected: isSelected,
                showCheckmark: true,
                checkmarkColor: AppColors.whiteColor,
                selectedColor: AppColors.primaryColor,
                backgroundColor: AppPalette.of(context).nestedFieldFill,
                side: _dirtyControls.contains(label)
                    ? BorderSide(
                        color: AppPalette.of(context).fieldForeground,
                        width: 2,
                      )
                    : BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radius8),
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x3,
                ),
                labelStyle: AppTypography.bodyStrong.copyWith(
                  color: isSelected
                      ? AppColors.whiteColor
                      : AppPalette.of(context).nestedSurfaceInk,
                  fontWeight: FontWeight.w400,
                ),
                onSelected: _savingSection != null
                    ? null
                    : (value) {
                        _markDirty(label);
                        setState(() {
                          value
                              ? selected.add(option)
                              : selected.remove(option);
                          if (option == 'Otro' && !value) _otherFactor.clear();
                        });
                      },
              );
            }).toList(),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.x1),
          Text(
            errorText,
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    ),
  );

  Widget _text(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? prefixText,
    String? errorText,
    int minLines = 1,
  }) => _label(
    label,
    TextField(
      controller: controller,
      onChanged: (_) => _markDirty(label),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      minLines: minLines,
      maxLines: 3,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: AppTypography.bodyStrong.copyWith(
        color: AppPalette.of(context).nestedSurfaceInk,
        fontWeight: FontWeight.w400,
      ),
      decoration: _decoration(_dirtyControls.contains(label)).copyWith(
        prefixText: prefixText,
        prefixStyle: AppTypography.bodyStrong.copyWith(
          color: AppPalette.of(context).nestedSurfaceInk,
          fontWeight: FontWeight.w400,
        ),
        errorText: errorText,
      ),
    ),
  );

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyStrong.copyWith(
                  fontWeight: FontWeight.w400,
                  color: AppPalette.of(context).nestedSurfaceInk,
                ),
              ),
            ),
            Semantics(
              toggled: value,
              label: label,
              child: InkWell(
                onTap: _savingSection == null
                    ? () {
                        _markDirty(label);
                        onChanged(!value);
                      }
                    : null,
                borderRadius: BorderRadius.circular(AppSpacing.radius8),
                child: Container(
                  width: AppSpacing.x12 + AppSpacing.x6,
                  height: AppSpacing.icon32,
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  padding: const EdgeInsets.all(AppSpacing.x1),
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
                    height: AppSpacing.icon20,
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radius4),
                    ),
                    child: Icon(
                      value ? Icons.check : Icons.close,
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

  Widget _buttons(String section, VoidCallback cancel, VoidCallback save) =>
      widget.readOnly
      ? const SizedBox.shrink()
      : Row(
          children: [
            Expanded(
              child: AppPressBounce(
                enabled: _savingSection != section,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.destructiveColor,
                    disabledBackgroundColor: AppColors.destructiveColor
                        .withValues(alpha: .4),
                    foregroundColor: AppColors.whiteColor,
                    disabledForegroundColor: AppColors.whiteColor.withValues(
                      alpha: .4,
                    ),
                    minimumSize: const Size.fromHeight(AppSpacing.x10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radius8),
                    ),
                    textStyle: AppTypography.button,
                  ),
                  onPressed: _savingSection == null
                      ? () {
                          cancel();
                          _clearDirty();
                        }
                      : null,
                  child: const Text('Cancelar', style: TextStyle(fontSize: 14)),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            Expanded(
              child: AppPressBounce(
                enabled: _savingSection == null,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    disabledBackgroundColor: AppColors.primaryColor.withValues(
                      alpha: .4,
                    ),
                    foregroundColor: AppColors.whiteColor,
                    disabledForegroundColor: AppColors.whiteColor.withValues(
                      alpha: .4,
                    ),
                    minimumSize: const Size.fromHeight(AppSpacing.x10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radius8),
                    ),
                    textStyle: AppTypography.button,
                  ),
                  onPressed: _savingSection == null ? save : null,
                  child: _savingSection == section
                      ? const SizedBox.square(
                          dimension: AppSpacing.icon20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar', style: TextStyle(fontSize: 14)),
                ),
              ),
            ),
          ],
        );

  void _notify(String section) {
    _clearDirty();
    widget.onSaved('Discovery · $section');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$section guardado en esta vista.')));
  }

  void _restoreNeed() {
    setState(() {
      _property = _saved?['property'] as String?;
      _locations
        ..clear()
        ..addAll((_saved?['locations'] as List<String>?) ?? const []);
      _purpose = _saved?['purpose'] as String?;
      _knowsArea = (_saved?['knowsArea'] as bool?) ?? false;
      _areaNotes.text = (_saved?['areaNotes'] as String?) ?? '';
      _showNeedErrors = false;
    });
    _clearDirty();
  }

  List<String> _listValue(Object? value) {
    final decoded = value is String
        ? () {
            try {
              return jsonDecode(value);
            } on FormatException {
              return <Object?>[value];
            }
          }()
        : value;
    return decoded is List
        ? decoded.whereType<String>().toList(growable: false)
        : const [];
  }

  String? _labelForCode(Map<String, String> codes, Object? value) {
    final normalized = DiscoveryCatalog.normalize(value);
    if (normalized.isEmpty) return null;
    for (final entry in codes.entries) {
      if (DiscoveryCatalog.normalize(entry.value) == normalized ||
          DiscoveryCatalog.normalize(entry.key) == normalized) {
        return entry.key;
      }
    }
    return null;
  }

  Future<void> _loadDevelopments() async {
    setState(() => _developmentsLoading = true);
    try {
      final developments = await _repository.loadDevelopments();
      if (!mounted) return;
      setState(() {
        _developments = developments;
        if (_selectedDevelopmentId == null && developments.length == 1) {
          _selectedDevelopmentId = developments.single['id'] as int;
        } else if (_selectedDevelopmentId != null &&
            !developments.any((item) => item['id'] == _selectedDevelopmentId)) {
          _selectedDevelopmentId = null;
          _selectedStageId = 0;
          _selectedLotId = null;
        }
      });
      if (_selectedDevelopmentId != null) await _loadLots();
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _serviceError = error.message);
    } finally {
      if (mounted) setState(() => _developmentsLoading = false);
    }
  }

  Future<void> _loadLots() async {
    final developmentId = _selectedDevelopmentId;
    if (developmentId == null) {
      setState(() => _lots = const []);
      return;
    }
    setState(() {
      _lotsLoading = true;
      _lotsError = null;
    });
    try {
      final lots = await _repository.loadLots(developmentId);
      if (mounted) {
        setState(() {
          _lots = lots;
          final selectedLot = _selectedLot;
          final stages = LotCatalog.stageOptions(lots);
          _selectedStageId = selectedLot == null
              ? (stages.length == 1 ? stages.single.id : 0)
              : LotCatalog.stageIdOf(selectedLot) ?? 0;
        });
      }
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _lotsError = error.message);
    } finally {
      if (mounted) setState(() => _lotsLoading = false);
    }
  }

  Future<void> _loadClosers() async {
    setState(() => _closersLoading = true);
    try {
      final closers = await _service.availableClosers();
      if (mounted) setState(() => _closers = closers);
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _serviceError = error.message);
    } finally {
      if (mounted) setState(() => _closersLoading = false);
    }
  }

  Map<String, dynamic>? get _selectedLot =>
      LotCatalog.findById(_lots, _selectedLotId);

  int? get _developmentDropdownId =>
      _selectedDevelopmentId ??
      (_developments.length == 1 ? _developments.single['id'] as int : null);

  String _lotLabel(Map<String, dynamic> lot) => LotCatalog.lotLabel(lot);

  Future<void> _loadDiscovery() async {
    final revision = ++_discoveryLoadRevision;
    setState(() {
      _loading = true;
      _serviceError = null;
    });
    try {
      final data = await _repository.loadDiscovery(widget.prospectId!);
      if (!mounted || data == null || revision != _discoveryLoadRevision) {
        return;
      }
      setState(() {
        _property = _labelForCode(_propertyCodes, data['tipo_propiedad']);
        _locations
          ..clear()
          ..addAll(
            _listValue(data['ubicacion'])
                .map(DiscoveryCatalog.locationLabel)
                .whereType<String>(),
          );
        final rawPurpose = data['motivo_propiedad']?.toString().trim();
        _purpose =
            DiscoveryCatalog.purposeLabel(rawPurpose) ??
            (rawPurpose == null || rawPurpose.isEmpty ? null : rawPurpose);
        _knowsArea = data['conoce_zona'] == true || data['conoce_zona'] == 1;
        _areaNotes.text = data['notas_zona'] as String? ?? '';
        _budget.text = data['presupuesto']?.toString() ?? '';
        _payment = _labelForCode(_paymentCodes, data['forma_pago']);
        _investmentTime = _labelForCode(
          _investmentCodes,
          data['tiempo_inversion'],
        );
        _keyFactors
          ..clear()
          ..addAll(
            _listValue(data['motivo_compra'])
                .map(DiscoveryCatalog.keyFactorLabel)
                .whereType<String>(),
          );
        _otherFactor.text = data['otro_motivo_compra'] as String? ?? '';
        _boughtBefore =
            data['ha_comprado_inmuebles'] == true ||
            data['ha_comprado_inmuebles'] == 1;
        _whereBought.text = data['donde_comprado'] as String? ?? '';
        _previousExperience = _labelForCode(
          _experienceCodes,
          data['experiencia_previa'],
        );
        _experienceReason.text = data['detalles_experiencia'] as String? ?? '';
        _acceptsPromotions = data['acepta_promociones'] != false;
        final lotId = int.tryParse('${data['terreno_interes_id']}');
        _selectedLotId = lotId;
        _hasSpecificLot = lotId != null;
        _decisionMakers
          ..clear()
          ..addAll(
            _listValue(data['participantes_decision'])
                .map(DiscoveryCatalog.participantLabel)
                .whereType<String>(),
          );
        _participantsOther.text = data['participantes_otro'] as String? ?? '';
        _additionalNotes.text = data['notas_adicionales'] as String? ?? '';
        _selectedDevelopmentId = int.tryParse(
          '${data['desarrollo_interes_id']}',
        );
        _selectedCloserId = int.tryParse('${data['cerrador_id']}');
        _sendToCloser = _selectedCloserId != null;
        _saved = {
          'property': _property,
          'locations': _locations.toList(),
          'purpose': _purpose,
          'knowsArea': _knowsArea,
          'areaNotes': _areaNotes.text,
          'budget': _budget.text,
          'payment': _payment,
          'investmentTime': _investmentTime,
          'keyFactors': _keyFactors.toList(),
          'otherFactor': _otherFactor.text,
          'boughtBefore': _boughtBefore,
          'whereBought': _whereBought.text,
          'previousExperience': _previousExperience,
          'experienceReason': _experienceReason.text,
          'acceptsPromotions': _acceptsPromotions,
          'hasSpecificLot': _hasSpecificLot,
          'selectedLotId': _selectedLotId,
          'selectedDevelopmentId': _selectedDevelopmentId,
          'decisionMakers': _decisionMakers.toList(),
          'participantsOther': _participantsOther.text,
          'additionalNotes': _additionalNotes.text,
          'selectedCloserId': _selectedCloserId,
          'sendToCloser': _sendToCloser,
        };
      });
      if (_selectedDevelopmentId != null) await _loadLots();
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _serviceError = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _persist(
    String section,
    Map<String, dynamic> fields, {
    ProspectRecord? optimisticProspect,
  }) async {
    if (widget.prospectId == null) return true;
    setState(() {
      _savingSection = section;
      _serviceError = null;
    });
    try {
      final payload = <String, dynamic>{'seccion': section, ...fields};
      final prospect = widget.prospect;
      final result = prospect == null
          ? null
          : await _repository.saveDiscoverySection(
              prospect,
              payload,
              optimisticProspect: optimisticProspect,
            );
      if (prospect == null) {
        await _service.saveDiscoverySection(widget.prospectId!, payload);
        await _repository.rememberDiscovery(widget.prospectId!, payload);
      }
      if (mounted && result?.isPending == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Cambios guardados. Se sincronizarán cuando haya conexión.',
            ),
          ),
        );
      }
      return true;
    } on ProspectsException catch (error) {
      if (mounted) setState(() => _serviceError = error.message);
      return false;
    } finally {
      if (mounted) setState(() => _savingSection = null);
    }
  }

  double? get _budgetValue => double.tryParse(_budget.text.trim());

  Future<void> _saveCloserAssignment() async {
    setState(() => _showCloserError = true);
    if (_sendToCloser && _selectedCloserId == null) return;
    final saved = await _persist('asignacion_cerrador', {
      'cerrador_id': _sendToCloser ? _selectedCloserId : null,
    });
    if (!saved || !mounted) return;
    _saved = {
      ...?_saved,
      'sendToCloser': _sendToCloser,
      'selectedCloserId': _selectedCloserId,
    };
    setState(() => _showCloserError = false);
    _notify('Asignación a cerrador');
  }

  void _restoreCloserAssignment() => setState(() {
    _sendToCloser = (_saved?['sendToCloser'] as bool?) ?? false;
    _selectedCloserId = _saved?['selectedCloserId'] as int?;
    _showCloserError = false;
  });

  Future<void> _saveNeed() async {
    setState(() => _showNeedErrors = true);
    if (_property == null || _locations.isEmpty || _purpose == null) return;
    final saved = await _persist('necesidad_objetivo', {
      'tipo_propiedad': _propertyCodes[_property],
      'ubicacion': _locations.toList(),
      'motivo_propiedad': _purpose,
      'conoce_zona': _knowsArea,
      'notas_zona': _knowsArea ? _areaNotes.text.trim() : null,
    });
    if (!saved || !mounted) return;
    _saved = {
      ...?_saved,
      'property': _property,
      'locations': _locations.toList(),
      'purpose': _purpose,
      'knowsArea': _knowsArea,
      'areaNotes': _knowsArea ? _areaNotes.text.trim() : '',
    };
    _notify('Necesidad y objetivo');
  }

  Future<void> _savePayment() async {
    setState(() => _showPaymentErrors = true);
    if (_budgetValue == null || _budgetValue! <= 0 || _payment == null) return;
    final saved = await _persist('capacidad_pago', {
      'presupuesto': _budgetValue,
      'forma_pago': _paymentCodes[_payment],
      'tiempo_inversion': _investmentCodes[_investmentTime],
    });
    if (!saved || !mounted) return;
    _saved = {
      ...?_saved,
      'budget': _budget.text,
      'payment': _payment,
      'investmentTime': _investmentTime,
    };
    _notify('Capacidad y forma de pago');
  }

  Future<void> _saveMotivators() async {
    setState(() => _showMotivatorErrors = true);
    if (_keyFactors.isEmpty ||
        (_keyFactors.contains('Otro') && _otherFactor.text.trim().isEmpty)) {
      return;
    }
    final saved = await _persist('motivadores_compra', {
      'motivo_compra': _keyFactors
          .map(DiscoveryCatalog.keyFactorCode)
          .whereType<String>()
          .toList(),
      'otro_motivo_compra': _keyFactors.contains('Otro')
          ? _otherFactor.text.trim()
          : null,
    });
    if (!saved || !mounted) return;
    _saved = {
      ...?_saved,
      'keyFactors': _keyFactors.toList(),
      'otherFactor': _keyFactors.contains('Otro')
          ? _otherFactor.text.trim()
          : '',
    };
    _notify('Motivadores de compra');
  }

  Future<void> _saveExperience() async {
    setState(() => _showExperienceErrors = true);
    if (_boughtBefore && _previousExperience == null) return;
    final saved = await _persist('experiencia_previa', {
      'ha_comprado_inmuebles': _boughtBefore,
      'donde_comprado': _boughtBefore ? _whereBought.text.trim() : null,
      'experiencia_previa': _boughtBefore
          ? _experienceCodes[_previousExperience]
          : null,
      'detalles_experiencia': _boughtBefore
          ? _experienceReason.text.trim()
          : null,
    });
    if (!saved || !mounted) return;
    _saved = {
      ...?_saved,
      'boughtBefore': _boughtBefore,
      'whereBought': _boughtBefore ? _whereBought.text.trim() : '',
      'previousExperience': _boughtBefore ? _previousExperience : null,
      'experienceReason': _boughtBefore ? _experienceReason.text.trim() : '',
    };
    _notify('Experiencia previa');
  }

  void _restoreExperience() => setState(() {
    _boughtBefore = (_saved?['boughtBefore'] as bool?) ?? false;
    _whereBought.text = (_saved?['whereBought'] as String?) ?? '';
    _previousExperience = _saved?['previousExperience'] as String?;
    _experienceReason.text = (_saved?['experienceReason'] as String?) ?? '';
    _showExperienceErrors = false;
  });

  Future<void> _saveProcess() async {
    setState(() => _showProcessErrors = true);
    final needsDevelopment = _selectedDevelopmentId == null;
    final needsLot = _hasSpecificLot && _selectedLot == null;
    final needsOther =
        _decisionMakers.contains('Otro') &&
        _participantsOther.text.trim().isEmpty;
    if (needsDevelopment || _decisionMakers.isEmpty || needsLot || needsOther) {
      return;
    }
    final development = _developments.cast<Map<String, dynamic>?>().firstWhere(
      (item) => item?['id'] == _selectedDevelopmentId,
      orElse: () => null,
    );
    final lot = _selectedLot;
    final optimistic = widget.prospect?.copyWith(
      interestDevelopmentId: _selectedDevelopmentId,
      interestDevelopment:
          development?['nombre']?.toString() ??
          widget.prospect!.interestDevelopment,
      interestLotId: _hasSpecificLot ? _selectedLotId : null,
      interestLot: lot == null ? null : _lotLabel(lot),
      clearInterestLot: !_hasSpecificLot || _selectedLotId == null,
    );
    final saved = await _persist('proceso_seguimiento', {
      'acepta_promociones': _acceptsPromotions,
      'desarrollo_interes_id': _selectedDevelopmentId,
      'terreno_interes_id': _hasSpecificLot ? _selectedLotId : null,
      'participantes_decision': _decisionMakers
          .map(DiscoveryCatalog.participantCode)
          .whereType<String>()
          .toList(),
      'participantes_otro': _decisionMakers.contains('Otro')
          ? _participantsOther.text.trim()
          : null,
      'notas_adicionales': _additionalNotes.text.trim(),
    }, optimisticProspect: optimistic);
    if (!saved || !mounted) return;
    _saved = {
      ...?_saved,
      'acceptsPromotions': _acceptsPromotions,
      'hasSpecificLot': _hasSpecificLot,
      'selectedLotId': _hasSpecificLot ? _selectedLotId : null,
      'selectedDevelopmentId': _selectedDevelopmentId,
      'decisionMakers': _decisionMakers.toList(),
      'participantsOther': _decisionMakers.contains('Otro')
          ? _participantsOther.text.trim()
          : '',
      'additionalNotes': _additionalNotes.text.trim(),
    };
    if (optimistic != null) widget.onProspectUpdated?.call(optimistic);
    _notify('Proceso y seguimiento');
  }

  void _restoreProcess() {
    setState(() {
      _acceptsPromotions = (_saved?['acceptsPromotions'] as bool?) ?? true;
      _selectedDevelopmentId = _saved?['selectedDevelopmentId'] as int?;
      _hasSpecificLot = (_saved?['hasSpecificLot'] as bool?) ?? false;
      _selectedLotId = _saved?['selectedLotId'] as int?;
      final restoredLot = _selectedLot;
      _selectedStageId = restoredLot == null
          ? 0
          : LotCatalog.stageIdOf(restoredLot) ?? 0;
      _decisionMakers
        ..clear()
        ..addAll((_saved?['decisionMakers'] as List<String>?) ?? const []);
      _participantsOther.text = (_saved?['participantsOther'] as String?) ?? '';
      _additionalNotes.text = (_saved?['additionalNotes'] as String?) ?? '';
      _showProcessErrors = false;
    });
    _loadLots();
  }

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    absorbing: widget.readOnly,
    child: Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        if (_serviceError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.x2),
            child: Text(
              _serviceError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ProspectDetailPanel(
          title: 'Necesidad y objetivo',
          headerColor: AppPalette.of(context).panelHeaderFill,
          bodyColor: AppPalette.of(context).panelBodyFill,
          nested: true,
          initiallyExpanded: true,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x2),
            decoration: BoxDecoration(
              color: AppPalette.of(context).nestedSurfaceFill,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
            ),
            child: Column(
              children: [
                _select(
                  '¿Qué tipo de propiedad busca? *',
                  _property,
                  [
                    'Departamento',
                    'Casa',
                    'Terreno',
                    'Local comercial',
                    'Solo inversión',
                  ],
                  (value) => _property = value,
                  errorText: _showNeedErrors && _property == null
                      ? 'Seleccione un tipo de propiedad.'
                      : null,
                ),
                _multiSelectChips(
                  '¿Ubicación preferida? *',
                  DiscoveryCatalog.locations,
                  _locations,
                  errorText: _showNeedErrors && _locations.isEmpty
                      ? 'Seleccione al menos una ubicación.'
                      : null,
                ),
                _select(
                  '¿Para qué fin? *',
                  _purpose,
                  DiscoveryCatalog.purposes,
                  (value) => _purpose = value,
                  errorText: _showNeedErrors && _purpose == null
                      ? 'Seleccione el objetivo de compra.'
                      : null,
                ),
                _toggle(
                  '¿Usted conoce la zona?',
                  _knowsArea,
                  (value) => setState(() => _knowsArea = value),
                ),
                if (_knowsArea) _text('¿Qué conoce de la zona?', _areaNotes),
                _buttons('necesidad_objetivo', _restoreNeed, _saveNeed),
              ],
            ),
          ),
        ),
        if (widget.canAssignCloser) ...[
          const SizedBox(height: AppSpacing.x4),
          ProspectDetailPanel(
            title: 'Capacidad y forma de pago',
            headerColor: AppPalette.of(context).panelHeaderFill,
            bodyColor: AppPalette.of(context).panelBodyFill,
            nested: true,
            initiallyExpanded: true,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.x2),
              decoration: BoxDecoration(
                color: AppPalette.of(context).nestedSurfaceFill,
                borderRadius: BorderRadius.circular(AppSpacing.radius12),
              ),
              child: Column(
                children: [
                  _text(
                    '¿Cuál es su presupuesto? *',
                    _budget,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    prefixText: r'$ ',
                    errorText:
                        _showPaymentErrors &&
                            (_budgetValue == null || _budgetValue! <= 0)
                        ? 'Ingrese un presupuesto mayor a cero.'
                        : null,
                  ),
                  _select(
                    '¿Forma de pago preferida? *',
                    _payment,
                    ['Contado', 'Crédito con la empresa', 'Crédito bancario'],
                    (value) => _payment = value,
                    errorText: _showPaymentErrors && _payment == null
                        ? 'Seleccione una forma de pago.'
                        : null,
                  ),
                  _select(
                    '¿Tiempo estimado para utilizar su inversión?',
                    _investmentTime,
                    ['Inmediato', '6 meses', '2 años', '2 años en adelante'],
                    (value) => _investmentTime = value,
                  ),
                  _buttons(
                    'capacidad_pago',
                    () => setState(() {
                      _budget.text = (_saved?['budget'] as String?) ?? '';
                      _payment = _saved?['payment'] as String?;
                      _investmentTime = _saved?['investmentTime'] as String?;
                      _showPaymentErrors = false;
                    }),
                    _savePayment,
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.x4),
        ProspectDetailPanel(
          title: 'Motivadores de compra',
          headerColor: AppPalette.of(context).panelHeaderFill,
          bodyColor: AppPalette.of(context).panelBodyFill,
          nested: true,
          initiallyExpanded: true,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x2),
            decoration: BoxDecoration(
              color: AppPalette.of(context).nestedSurfaceFill,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
            ),
            child: Column(
              children: [
                _multiSelectChips(
                  'Selección múltiple *',
                  DiscoveryCatalog.keyFactors,
                  _keyFactors,
                  errorText: _showMotivatorErrors && _keyFactors.isEmpty
                      ? 'Seleccione al menos un factor.'
                      : null,
                ),
                if (_keyFactors.contains('Otro'))
                  _text(
                    'Otro factor *',
                    _otherFactor,
                    errorText:
                        _showMotivatorErrors && _otherFactor.text.trim().isEmpty
                        ? 'Especifique el otro factor.'
                        : null,
                  ),
                _buttons(
                  'motivadores_compra',
                  () => setState(() {
                    _keyFactors
                      ..clear()
                      ..addAll(
                        (_saved?['keyFactors'] as List<String>?) ?? const [],
                      );
                    _otherFactor.text =
                        (_saved?['otherFactor'] as String?) ?? '';
                    _showMotivatorErrors = false;
                  }),
                  _saveMotivators,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        ProspectDetailPanel(
          title: 'Experiencia previa',
          headerColor: AppPalette.of(context).panelHeaderFill,
          bodyColor: AppPalette.of(context).panelBodyFill,
          nested: true,
          initiallyExpanded: true,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x2),
            decoration: BoxDecoration(
              color: AppPalette.of(context).nestedSurfaceFill,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
            ),
            child: Column(
              children: [
                _toggle(
                  '¿Ha comprado inmuebles antes?',
                  _boughtBefore,
                  (value) => setState(() => _boughtBefore = value),
                ),
                if (_boughtBefore) ...[
                  _text('¿Dónde?', _whereBought),
                  _select(
                    '¿Qué experiencia tuvo? *',
                    _previousExperience,
                    _experienceOptions,
                    (value) => _previousExperience = value,
                    errorText:
                        _showExperienceErrors && _previousExperience == null
                        ? 'Seleccione la experiencia que tuvo.'
                        : null,
                  ),
                  if (_previousExperience != null)
                    _text('¿Por qué?', _experienceReason),
                ],
                _buttons(
                  'experiencia_previa',
                  _restoreExperience,
                  _saveExperience,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        ProspectDetailPanel(
          title: 'Proceso y seguimiento',
          headerColor: AppPalette.of(context).panelHeaderFill,
          bodyColor: AppPalette.of(context).panelBodyFill,
          nested: true,
          initiallyExpanded: true,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x2),
            decoration: BoxDecoration(
              color: AppPalette.of(context).nestedSurfaceFill,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
            ),
            child: Column(
              children: [
                _toggle(
                  '¿Acepta promociones?',
                  _acceptsPromotions,
                  (value) => setState(() => _acceptsPromotions = value),
                ),
                _label(
                  'Desarrollo de interés *',
                  DropdownButtonFormField<int>(
                    key: ValueKey(
                      'desarrollo-$_developmentDropdownId-${_developments.length}',
                    ),
                    initialValue:
                        _developments.any(
                          (development) =>
                              development['id'] == _developmentDropdownId,
                        )
                        ? _developmentDropdownId
                        : null,
                    isExpanded: true,
                    dropdownColor: AppPalette.of(context).nestedFieldFill,
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: AppPalette.of(context).nestedSurfaceInk,
                      size: AppSpacing.icon24,
                    ),
                    style: AppTypography.bodyStrong.copyWith(
                      color: AppPalette.of(context).nestedSurfaceInk,
                      fontWeight: FontWeight.w400,
                    ),
                    decoration:
                        _decoration(
                          _dirtyControls.contains('Desarrollo de interés *'),
                        ).copyWith(
                          errorText:
                              _showProcessErrors &&
                                  _selectedDevelopmentId == null
                              ? 'Seleccione un desarrollo.'
                              : null,
                          suffixIcon: _developments.length == 1
                              ? Icon(
                                  Icons.lock_outline,
                                  color: AppPalette.of(context)
                                      .nestedSurfaceInk,
                                  size: AppSpacing.icon20,
                                )
                              : null,
                        ),
                    hint: Text(
                      _developmentsLoading
                          ? 'Cargando desarrollos...'
                          : 'Seleccionar desarrollo',
                      style: AppTypography.bodyStrong.copyWith(
                        color: AppPalette.of(context).fieldHint,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    items: _developments
                        .map(
                          (development) => DropdownMenuItem<int>(
                            value: development['id'] as int,
                            child: Text(
                              development['nombre'] as String,
                              style: AppTypography.bodyStrong.copyWith(
                                color: AppPalette.of(context).nestedSurfaceInk,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                    onChanged: _developmentsLoading || _developments.length <= 1
                        ? null
                        : (value) {
                            _markDirty('Desarrollo de interés *');
                            setState(() {
                              _selectedDevelopmentId = value;
                              _selectedStageId = 0;
                              _selectedLotId = null;
                              _lots = const [];
                            });
                            _loadLots();
                          },
                  ),
                ),
                _toggle(
                  '¿Tiene interés en un lote específico?',
                  _hasSpecificLot,
                  (value) => setState(() {
                    _hasSpecificLot = value;
                    if (!value) _selectedLotId = null;
                  }),
                ),
                if (_hasSpecificLot && _selectedDevelopmentId != null) ...[
                  if (_lotsLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.x2),
                      child: LinearProgressIndicator(),
                    ),
                  if (_lotsError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                      child: Text(
                        _lotsError!,
                        style: AppTypography.caption.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (!_lotsLoading &&
                      _selectedLotId != null &&
                      _selectedLot == null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                      child: Text(
                        'El lote guardado ya no está disponible. Selecciona otro.',
                        style: AppTypography.caption.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (LotCatalog.stageOptions(_lots).isNotEmpty)
                    _label(
                      'Etapa',
                      DropdownButtonFormField<int>(
                        key: ValueKey(
                          'etapa-$_selectedStageId-${_lots.length}',
                        ),
                        initialValue: _selectedStageId,
                        isExpanded: true,
                        dropdownColor: AppPalette.of(context).nestedFieldFill,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: AppPalette.of(context).nestedSurfaceInk,
                          size: AppSpacing.icon24,
                        ),
                        style: AppTypography.bodyStrong.copyWith(
                          color: AppPalette.of(context).nestedSurfaceInk,
                          fontWeight: FontWeight.w400,
                        ),
                        decoration: _decoration(
                          _dirtyControls.contains('Etapa'),
                        ),
                        items: [
                          const DropdownMenuItem<int>(
                            value: 0,
                            child: Text('Todas las etapas'),
                          ),
                          ...LotCatalog.stageOptions(_lots).map(
                            (stage) => DropdownMenuItem<int>(
                              value: stage.id,
                              child: Text(stage.label),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          _markDirty('Etapa');
                          setState(() {
                            _selectedStageId = value ?? 0;
                            if (_selectedLotId != null &&
                                !LotCatalog.filterByStage(
                                  _lots,
                                  _selectedStageId,
                                ).any((lot) => lot['id'] == _selectedLotId)) {
                              _selectedLotId = null;
                            }
                          });
                        },
                      ),
                    ),
                  _label(
                    'Seleccionar lote *',
                    DropdownButtonFormField<int>(
                      key: ValueKey('lote-$_selectedLotId-${_lots.length}'),
                      // Se presenta la selección como hint para que Flutter no
                      // desplace el menú hasta ese índice al abrirlo. Así la
                      // lista siempre comienza en el primer lote disponible.
                      initialValue: null,
                      isExpanded: true,
                      dropdownColor: AppPalette.of(context).nestedFieldFill,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: AppPalette.of(context).nestedSurfaceInk,
                        size: AppSpacing.icon24,
                      ),
                      style: AppTypography.bodyStrong.copyWith(
                        color: AppPalette.of(context).nestedSurfaceInk,
                        fontWeight: FontWeight.w400,
                      ),
                      decoration:
                          _decoration(
                            _dirtyControls.contains('Seleccionar lote *'),
                          ).copyWith(
                            errorText:
                                _showProcessErrors &&
                                    _hasSpecificLot &&
                                    _selectedLot == null
                                ? 'Seleccione el lote de interés.'
                                : null,
                          ),
                      hint: Text(
                        _selectedLot != null
                            ? _lotLabel(_selectedLot!)
                            : _lots.isEmpty
                            ? 'No hay lotes disponibles'
                            : 'Seleccione un lote',
                        style: AppTypography.bodyStrong.copyWith(
                          color: AppPalette.of(context).fieldHint,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      items: LotCatalog.filterByStage(_lots, _selectedStageId)
                          .map(
                            (lot) => DropdownMenuItem<int>(
                              value: lot['id'] as int,
                              child: Text(_lotLabel(lot)),
                            ),
                          )
                          .toList(),
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      onChanged: _lots.isEmpty
                          ? null
                          : (value) {
                              _markDirty('Seleccionar lote *');
                              setState(() => _selectedLotId = value);
                            },
                    ),
                  ),
                  if (_selectedLot case final lot?)
                    SelectedLotCard(
                      lot: lot,
                      backgroundColor: AppPalette.of(context).nestedFieldFill,
                      foregroundColor: AppPalette.of(context).nestedSurfaceInk,
                      developmentFallback:
                          lot['desarrollo_nombre']?.toString() ??
                          _service.activeDevelopment?['nombre']?.toString(),
                    ),
                ],
                _multiSelectChips(
                  '¿Quién más interviene en la decisión? *',
                  DiscoveryCatalog.participants,
                  _decisionMakers,
                  errorText: _showProcessErrors && _decisionMakers.isEmpty
                      ? 'Seleccione al menos un participante.'
                      : null,
                ),
                if (_decisionMakers.contains('Otro'))
                  _text(
                    'Especificar *',
                    _participantsOther,
                    errorText:
                        _showProcessErrors &&
                            _participantsOther.text.trim().isEmpty
                        ? 'Especifique quién más interviene.'
                        : null,
                  ),
                _text('Notas adicionales', _additionalNotes, minLines: 3),
                _buttons('proceso_seguimiento', _restoreProcess, _saveProcess),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        ProspectDetailPanel(
          title: 'Asignación a cerrador',
          headerColor: AppPalette.of(context).panelHeaderFill,
          bodyColor: AppPalette.of(context).panelBodyFill,
          nested: true,
          initiallyExpanded: true,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x2),
            decoration: BoxDecoration(
              color: AppPalette.of(context).nestedSurfaceFill,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
            ),
            child: Column(
              children: [
                _toggle(
                  '¿Enviar a cerrador?',
                  _sendToCloser,
                  (value) => setState(() {
                    _sendToCloser = value;
                    if (!value) {
                      _selectedCloserId = null;
                      _showCloserError = false;
                    }
                  }),
                ),
                if (_sendToCloser)
                  _label(
                    'Nombre del cerrador',
                    DropdownButtonFormField<int>(
                      key: ValueKey(
                        'cerrador-$_selectedCloserId-${_closers.length}',
                      ),
                      initialValue:
                          _closers.any(
                            (closer) => closer['id'] == _selectedCloserId,
                          )
                          ? _selectedCloserId
                          : null,
                      isExpanded: true,
                      dropdownColor: AppPalette.of(context).nestedFieldFill,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: AppPalette.of(context).nestedSurfaceInk,
                        size: AppSpacing.icon24,
                      ),
                      style: AppTypography.bodyStrong.copyWith(
                        color: AppPalette.of(context).nestedSurfaceInk,
                        fontWeight: FontWeight.w400,
                      ),
                      decoration:
                          _decoration(
                            _dirtyControls.contains('Nombre del cerrador'),
                          ).copyWith(
                            errorText:
                                _showCloserError && _selectedCloserId == null
                                ? 'Seleccione un cerrador.'
                                : null,
                          ),
                      hint: Text(
                        _closersLoading
                            ? 'Cargando cerradores...'
                            : _closers.isEmpty
                            ? 'No hay cerradores disponibles'
                            : 'Seleccionar cerrador',
                        style: AppTypography.bodyStrong.copyWith(
                          color: AppPalette.of(context).fieldHint,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      items: _closers
                          .map(
                            (closer) => DropdownMenuItem<int>(
                              value: closer['id'] as int,
                              child: Text(closer['nombre_completo'] as String),
                            ),
                          )
                          .toList(),
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      onChanged: _closersLoading || _closers.isEmpty
                          ? null
                          : (value) {
                              _markDirty('Nombre del cerrador');
                              setState(() => _selectedCloserId = value);
                            },
                    ),
                  ),
                _buttons(
                  'asignacion_cerrador',
                  _restoreCloserAssignment,
                  _saveCloserAssignment,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
