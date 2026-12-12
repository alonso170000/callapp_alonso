import 'dart:async';

import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/presentation/models/contact_medium.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/presentation/widgets/lead_initials_avatar_widget.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_comments_panel.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_tag.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/reactivation_tag.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/colors/prospect_tag_colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';
import 'package:callerapp_frontend/services/business_clock.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AgendaActivityDetail extends StatefulWidget {
  final AgendaActivity activity;
  final VoidCallback onClose;
  final VoidCallback onMessage;
  final VoidCallback onCall;
  final ValueChanged<ContactMedium>? onContact;
  final VoidCallback onOpenProspect;
  final VoidCallback onEdit;
  final VoidCallback onComplete;
  final VoidCallback onReschedule;
  final VoidCallback? onDelete;
  final Future<List<ProspectRecord>> Function()? loadProspects;
  final bool lockedByActiveCall;

  const AgendaActivityDetail({
    super.key,
    required this.activity,
    required this.onClose,
    required this.onMessage,
    required this.onCall,
    this.onContact,
    required this.onOpenProspect,
    required this.onEdit,
    required this.onComplete,
    required this.onReschedule,
    this.onDelete,
    this.loadProspects,
    this.lockedByActiveCall = false,
  });

  @override
  State<AgendaActivityDetail> createState() => _AgendaActivityDetailState();
}

class _AgendaActivityDetailState extends State<AgendaActivityDetail> {
  final _commentsKey = GlobalKey<ProspectCommentsPanelState>();
  ProspectRecord? _prospect;
  bool _prospectLookupStarted = false;
  Timer? _deleteTimer;
  bool _deleteExpired = false;

  static const _months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  static const _days = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  AgendaActivity get activity => widget.activity;
  VoidCallback get onClose => widget.onClose;
  VoidCallback get onOpenProspect => widget.onOpenProspect;
  VoidCallback get onEdit => widget.onEdit;
  VoidCallback get onComplete =>
      activity.isFollowUp ? widget.onOpenProspect : widget.onComplete;
  VoidCallback get onReschedule => widget.onReschedule;

  bool get _showLocation =>
      (activity.type ?? activity.title)
          .replaceAll('_', ' ')
          .trim()
          .toLowerCase() ==
      'visita presencial';

  String get _mediumLabel => switch (activity.medium) {
    'llamada' => 'Llamada',
    'whatsapp' => 'WhatsApp',
    'facebook' => 'Facebook',
    'correo' => 'Correo',
    _ => 'Sin definir',
  };

  bool get _isOpen =>
      activity.status == AgendaStatus.pending ||
      activity.status == AgendaStatus.overdue;

  bool get _canDelete =>
      !_deleteExpired &&
      widget.onDelete != null &&
      activity.deleteUntil != null &&
      DateTime.now().isBefore(activity.deleteUntil!);

  bool get _primaryEnabled =>
      !(widget.lockedByActiveCall &&
          activity.status != AgendaStatus.completed &&
          !activity.isFollowUp);

  Color get _statusColor => switch (activity.status) {
    AgendaStatus.completed => AppColors.agendaStatusCompleted,
    AgendaStatus.overdue => AppColors.agendaStatusOverdue,
    AgendaStatus.pending => AppColors.agendaStatusPending,
    AgendaStatus.cancelled => AppColors.agendaStatusCancelled,
  };

  String get _timeValue {
    final hour = activity.date.hour % 12 == 0 ? 12 : activity.date.hour % 12;
    return '${hour.toString().padLeft(2, '0')}:'
        '${activity.date.minute.toString().padLeft(2, '0')}';
  }

  String get _timePeriod => activity.date.hour < 12 ? 'AM' : 'PM';

  String get _lastContactLabel {
    final lastCall = _prospect?.lastCallAt;
    if (lastCall == null) return activity.lastContact;
    final days = DateUtils.dateOnly(businessNow())
        .difference(DateUtils.dateOnly(lastCall))
        .inDays;
    if (days <= 0) return 'Llamada · Hoy';
    return 'Llamada · Hace $days ${days == 1 ? 'día' : 'días'}';
  }

  @override
  void initState() {
    super.initState();
    _loadProspect();
    if (_canDelete) {
      _deleteTimer = Timer(
        activity.deleteUntil!.difference(DateTime.now()),
        () {
          if (mounted) setState(() => _deleteExpired = true);
        },
      );
    }
  }

  @override
  void dispose() {
    _deleteTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadProspect() async {
    if (_prospectLookupStarted || activity.prospectId == null) return;
    _prospectLookupStarted = true;
    final loader = widget.loadProspects;
    ProspectsService? service;
    try {
      final records = await (loader != null
          ? loader()
          : (service = ProspectsService()).fetch());
      if (!mounted) return;
      final matches = records.where(
        (record) => record.id == activity.prospectId,
      );
      if (matches.isNotEmpty) setState(() => _prospect = matches.first);
    } catch (_) {
      // Conserva los datos de la actividad si el prospecto no está disponible.
    } finally {
      service?.dispose();
    }
  }

  Widget _sectionTitle(String title, AppPalette palette) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
      child: Text(
        title,
        style: AppTypography.title.copyWith(
          color: palette.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  Widget _infoCard(
    String value,
    String label,
    String detail,
    String keyName,
    AppPalette palette,
  ) => Container(
    key: ValueKey('activity-info-$keyName'),
    height: AppStyles.agendaInfoCardHeight,
    padding: const EdgeInsets.all(AppSpacing.x3),
    decoration: BoxDecoration(
      color: palette.brandFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AppTypography.metric.copyWith(
                color: palette.onBrandSoft,
                fontSize: AppSpacing.x10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x2),
        Text(
          detail,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.label.copyWith(
            color: palette.onBrandSoft,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: AppSpacing.x1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.cardTitle.copyWith(
            color: palette.onBrandSoft,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _prospectCard(AppPalette palette) => Container(
    padding: const EdgeInsets.all(AppSpacing.x3),
    decoration: BoxDecoration(
      color: palette.brandDeep,
      borderRadius: BorderRadius.circular(AppSpacing.radius20),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LeadInitialsAvatarWidget(
          name: _prospect?.name ?? activity.prospect,
          radius: 18,
        ),
        const SizedBox(width: AppSpacing.x2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity.prospect,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle.copyWith(
                  color: palette.onBrand,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _lastContactLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label.copyWith(
                  color: palette.onBrand,
                  fontWeight: FontWeight.w400,
                ),
              ),
              if (activity.tags.isNotEmpty ||
                  activity.isReactivation ||
                  _prospect?.isClient == true) ...[
                const SizedBox(height: AppSpacing.x1),
                Wrap(
                  spacing: AppSpacing.x1,
                  runSpacing: AppSpacing.x1,
                  children: [
                    ...activity.tags.map(
                      (tag) => ProspectTag(
                        label: labelCase(tag),
                        background: ProspectTagColors.background(tag),
                        foreground: ProspectTagColors.foreground(tag),
                      ),
                    ),
                    if (_prospect?.isClient == true &&
                        !activity.tags.any(
                          (tag) => tag.trim().toLowerCase() == 'cliente',
                        ))
                      ProspectTag(
                        label: 'Cliente',
                        background: ProspectTagColors.client,
                        foreground: ProspectTagColors.clientForeground,
                      ),
                    if (activity.isReactivation)
                      const ReactivationTag(compact: false),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.x2),
        AppPressBounce(
          child: IconButton(
            tooltip: 'Ver prospecto',
            onPressed: onOpenProspect,
            style: IconButton.styleFrom(
              backgroundColor: palette.accentFill,
              foregroundColor: palette.onBrand,
              fixedSize: const Size.square(AppSpacing.x9),
              minimumSize: const Size.square(AppSpacing.x9),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radius8),
              ),
            ),
            icon: const Icon(
              Icons.arrow_outward_rounded,
              size: 28,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _header(AppPalette palette) => Stack(
    children: [
      Positioned.fill(
        bottom: AppSpacing.x11,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.brandFill,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppSpacing.radius32),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.x4,
          AppSpacing.x4,
          AppSpacing.x4,
          0,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppPressBounce(
                  child: IconButton(
                    tooltip: 'Cerrar detalle',
                    onPressed: onClose,
                    color: palette.onBrand,
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: AppSpacing.x7,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        labelCase(activity.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppTypography.title.copyWith(
                          color: palette.onBrand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Container(
                        key: ValueKey('agenda-status-${activity.status.name}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.x3,
                          vertical: AppSpacing.x1 / 2,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius4,
                          ),
                        ),
                        child: Text(
                          activity.status.label,
                          style: AppTypography.label.copyWith(
                            color: AppColors.textDarkColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x5),
            _prospectCard(palette),
          ],
        ),
      ),
    ],
  );

  List<_ActivityInfo> get _activityInfo => [
    _ActivityInfo(
      value: '${activity.date.day}',
      label: 'Fecha',
      keyName: 'fecha',
      detail:
          '${_days[activity.date.weekday - 1]} ${_months[activity.date.month - 1]} ${activity.date.year}',
    ),
    _ActivityInfo(
      value: _timeValue,
      label: 'Hora',
      detail: _timePeriod,
      keyName: 'hora',
    ),
    if (_showLocation)
      _ActivityInfo(
        value: activity.location,
        label: 'Ubicación',
        detail: 'Lugar de la actividad',
        keyName: 'ubicacion',
      ),
    _ActivityInfo(
      value: activity.hasReminder
          ? '${activity.reminderMinutes}'
          : 'Sin recordatorio',
      label: 'Recordatorio',
      detail: activity.hasReminder ? 'Minutos antes' : 'No programado',
      keyName: 'recordatorio',
    ),
    if (activity.isFollowUp)
      _ActivityInfo(
        value: _mediumLabel,
        label: 'Medio',
        detail: 'Canal de contacto',
        keyName: 'medio',
      ),
  ];

  Widget _infoGrid(AppPalette palette) {
    final items = _activityInfo;
    return Column(
      children: [
        for (var index = 0; index < items.length; index += 2) ...[
          Row(
            children: [
              Expanded(
                child: _infoCard(
                  items[index].value,
                  items[index].label,
                  items[index].detail,
                  items[index].keyName,
                  palette,
                ),
              ),
              const SizedBox(width: AppSpacing.x4),
              Expanded(
                child: index + 1 < items.length
                    ? _infoCard(
                        items[index + 1].value,
                        items[index + 1].label,
                        items[index + 1].detail,
                        items[index + 1].keyName,
                        palette,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          if (index + 2 < items.length) const SizedBox(height: AppSpacing.x4),
        ],
      ],
    );
  }

  Widget _secondaryAction(
    String label,
    IconData icon,
    VoidCallback? onPressed,
    AppPalette palette,
  ) => Expanded(
    child: AppPressBounce(
      enabled: onPressed != null,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.x10),
          backgroundColor: palette.brandDeep,
          foregroundColor: palette.onBrandSoft,
          disabledBackgroundColor: palette.brandDeep.withValues(alpha: 0.45),
          disabledForegroundColor: palette.onBrandSoft.withValues(alpha: 0.45),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2),
          textStyle: AppTypography.cardTitle.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: Icon(icon, size: AppSpacing.icon16),
        label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.calendarSurface,
      child: Column(
        children: [
          _header(palette),
          Expanded(
            child: RefreshIndicator(
              notificationPredicate: (notification) =>
                  activity.isFollowUp &&
                  activity.prospectId != null &&
                  notification.depth == 0,
              onRefresh: () =>
                  _commentsKey.currentState?.refresh() ?? Future<void>.value(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.only(bottom: AppSpacing.x5),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.x5),
                      _sectionTitle('Datos de la actividad', palette),
                      _infoGrid(palette),
                      const SizedBox(height: AppSpacing.x5),
                      _sectionTitle('Descripción', palette),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.x3,
                          vertical: AppSpacing.x2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.brandFill,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radius12,
                          ),
                        ),
                        child: Text(
                          activity.description,
                          style: AppTypography.cardTitle.copyWith(
                            color: palette.onBrand,
                            height: 1.5,
                          ),
                        ),
                      ),
                      if (activity.isFollowUp) ...[
                        const SizedBox(height: AppSpacing.x5),
                        if (activity.prospectId != null)
                          ProspectCommentsPanel(
                            key: _commentsKey,
                            prospectId: activity.prospectId!,
                            title: 'Historial de comentarios',
                            agendaStyle: true,
                          )
                        else
                          Text(
                            'Esta actividad no tiene un prospecto asociado.',
                            style: AppTypography.body.copyWith(
                              color: palette.onSurface,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x3,
              AppSpacing.x4,
              AppSpacing.x4,
            ),
            child: Column(
              children: [
                if (widget.lockedByActiveCall) ...[
                  Container(
                    key: const ValueKey('activity-call-lock-notice'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.x3),
                    decoration: BoxDecoration(
                      color: palette.noticeFill,
                      borderRadius: BorderRadius.circular(AppSpacing.radius8),
                    ),
                    child: Text(
                      'Llamada en curso con ${activity.prospect}. No puedes editar, reprogramar, completar ni cancelar esta actividad hasta registrar o descartar la llamada.',
                      style: AppTypography.body.copyWith(
                        color: palette.noticeInk,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                ],
                if (_isOpen ||
                    (activity.status == AgendaStatus.completed &&
                        activity.isFollowUp))
                  SizedBox(
                    width: double.infinity,
                    child: AppPressBounce(
                      enabled: _primaryEnabled,
                      child: FilledButton(
                        onPressed: _primaryEnabled
                            ? (activity.status == AgendaStatus.completed
                                  ? onOpenProspect
                                  : onComplete)
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, AppSpacing.x10),
                          backgroundColor: palette.brandFill,
                          foregroundColor: palette.onBrand,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radius8,
                            ),
                          ),
                          textStyle: AppTypography.cardTitle.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  activity.status == AgendaStatus.completed
                                      ? 'Ver seguimiento'
                                      : 'Atender actividad',
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.x2),
                            const Icon(
                              Icons.chevron_right,
                              size: AppSpacing.icon16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_isOpen) ...[
                  const SizedBox(height: AppSpacing.x3),
                  Row(
                    children: [
                      _secondaryAction(
                        'Editar',
                        Iconsax.edit_copy,
                        widget.lockedByActiveCall ? null : onEdit,
                        palette,
                      ),
                      const SizedBox(width: AppSpacing.x3),
                      _secondaryAction(
                        'Cancelar',
                        Iconsax.calendar_remove_copy,
                        widget.lockedByActiveCall ? null : onReschedule,
                        palette,
                      ),
                      if (_canDelete) const SizedBox(width: AppSpacing.x3),
                      if (_canDelete)
                        _secondaryAction(
                          'Eliminar',
                          Iconsax.trash_copy,
                          widget.lockedByActiveCall ? null : widget.onDelete!,
                          palette,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityInfo {
  const _ActivityInfo({
    required this.value,
    required this.label,
    required this.detail,
    required this.keyName,
  });

  final String value;
  final String label;
  final String detail;
  final String keyName;
}
