import 'dart:async';

import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/presentation/models/notification_models.dart';
import 'package:callerapp_frontend/presentation/widgets/app_bottom_sheet.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/styles/styles.dart';
import 'package:callerapp_frontend/services/business_clock.dart';
import 'package:callerapp_frontend/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

Future<AgendaActivity?> showNotificationsSheet(BuildContext context) =>
    showAppBottomSheet<AgendaActivity>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      clipBehavior: Clip.antiAlias,
      builder: (_) => const _NotificationsSheet(),
    );

class _NotificationsSheet extends StatefulWidget {
  const _NotificationsSheet();

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  Timer? _elapsedTimer;
  final NotificationInboxFilter _filter = NotificationInboxFilter.all;

  @override
  void initState() {
    super.initState();
    _elapsedTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    super.dispose();
  }

  String _sectionLabel(DateTime value, DateTime now) {
    final date = DateUtils.dateOnly(value);
    final today = DateUtils.dateOnly(now);
    if (date == today) return 'Hoy';
    if (date == today.subtract(const Duration(days: 1))) return 'Ayer';
    const months = [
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
    return '${date.day} de ${months[date.month - 1]} de ${date.year}';
  }

  Widget _dismissBackground(AppPalette palette) => Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: AppSpacing.x6),
    decoration: BoxDecoration(
      color: palette.dangerFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.delete_outline,
          size: AppSpacing.icon20,
          color: palette.onBrand,
        ),
        Text(
          'Eliminar',
          style: AppTypography.label.copyWith(
            color: palette.onBrand,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _dismissible(
    ActivityNotification notification,
    DateTime now,
    AppPalette palette,
  ) => Dismissible(
    key: ValueKey('dismiss-notification-${notification.activityId}'),
    direction: DismissDirection.endToStart,
    onDismissed: (_) =>
        NotificationService.instance.dismiss(notification.activityId),
    background: _dismissBackground(palette),
    child: _NotificationCard(
      notification: notification,
      now: now,
      onTap: () async {
        await NotificationService.instance.markRead(notification.activityId);
        if (mounted) Navigator.pop(context, notification.activity);
      },
    ),
  );

  List<Widget> _notificationSections(
    List<ActivityNotification> notifications,
    DateTime now,
    AppPalette palette,
  ) {
    final groups = <String, List<ActivityNotification>>{};
    for (final notification in notifications) {
      final label = _sectionLabel(notification.reminderAt, now);
      groups.putIfAbsent(label, () => []).add(notification);
    }

    final widgets = <Widget>[];
    for (final group in groups.entries) {
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: AppSpacing.x4));
      }
      widgets.add(
        Text(
          group.key,
          textAlign: TextAlign.left,
          style: AppTypography.cardTitle.copyWith(
            color: palette.notificationGroupInk,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      );
      widgets.add(const SizedBox(height: AppSpacing.x2));
      for (var index = 0; index < group.value.length; index++) {
        if (index > 0) widgets.add(const SizedBox(height: AppSpacing.x2));
        widgets.add(_dismissible(group.value[index], now, palette));
      }
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: AnimatedBuilder(
      animation: NotificationService.instance,
      builder: (context, _) {
        final palette = AppPalette.of(context);
        final service = NotificationService.instance;
        final notifications = service.reminders.where((notification) {
          return switch (_filter) {
            NotificationInboxFilter.all => true,
            NotificationInboxFilter.unread => !notification.isRead,
            NotificationInboxFilter.read => notification.isRead,
          };
        }).toList();
        final now = businessNow();

        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .78,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              AppSpacing.x2,
              AppSpacing.x4,
              AppSpacing.x6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const SizedBox.square(dimension: AppSpacing.x9),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(
                      child: Text(
                        'Notificaciones',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: sheetHeadingStyle.copyWith(
                          color: palette.sheetInk,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    SizedBox.square(
                      dimension: AppSpacing.x8,
                      child: AppPressBounce(
                        child: IconButton(
                          tooltip: 'Cerrar notificaciones',
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.close_rounded,
                            size: AppSpacing.icon20,
                            color: palette.sheetInk,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!service.enabled || service.permissionGranted == false) ...[
                  const SizedBox(height: AppSpacing.x4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.x3),
                    decoration: BoxDecoration(
                      color: palette.noticeFill,
                      borderRadius: BorderRadius.circular(AppSpacing.radius8),
                    ),
                    child: Text(
                      !service.enabled
                          ? 'Las notificaciones están desactivadas desde tu perfil.'
                          : 'Permite las notificaciones en el dispositivo para recibir alertas en tiempo real.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: palette.noticeInk,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.x4),
                if (notifications.isEmpty)
                  const Flexible(child: _EmptyNotifications())
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(top: AppSpacing.x4),
                      children: _notificationSections(
                        notifications,
                        now,
                        palette,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.x1),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppPressBounce(
                    child: IconButton(
                      key: const ValueKey('mark-all-notifications-read'),
                      tooltip: 'Marcar todas como leídas',
                      onPressed:
                          service.reminders.any(
                            (notification) => !notification.isRead,
                          )
                          ? service.markAllRead
                          : null,
                      color: AppColors.notificationDoneIcon,
                      disabledColor: AppColors.notificationDoneIcon.withValues(
                        alpha: .4,
                      ),
                      icon: const Icon(Icons.done_all, size: AppSpacing.icon20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x3,
          vertical: AppSpacing.x6,
        ),
        child: Column(
          children: [
            Icon(
              Iconsax.notification_copy,
              size: AppSpacing.x12,
              color: palette.brandFill,
            ),
            const SizedBox(height: AppSpacing.x4),
            Text(
              'No tienes notificaciones recientes',
              textAlign: TextAlign.center,
              style: AppTypography.cardTitle.copyWith(
                color: palette.sheetInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(
              'Aquí verás los recordatorios de tu agenda y los prospectos que se te asignen.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(color: palette.mutedInk),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.now,
    required this.onTap,
  });

  final ActivityNotification notification;
  final DateTime now;
  final VoidCallback onTap;

  String _two(int value) => value.toString().padLeft(2, '0');

  String get _medium => switch (notification.activity.medium) {
    'llamada' => 'Llamada',
    'whatsapp' => 'Whatsapp',
    'facebook' => 'Facebook',
    'correo' => 'Correo',
    _ => '',
  };

  String get _elapsed {
    final elapsed = now.difference(notification.reminderAt);
    if (elapsed.inDays > 0) return '${elapsed.inDays}d';
    if (elapsed.inHours > 0) return '${elapsed.inHours}h';
    return '${elapsed.inMinutes.clamp(0, 59)}m';
  }

  Widget _tag({
    Key? key,
    required String label,
    required Color background,
    required Color foreground,
  }) => Container(
    key: key,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x3,
      vertical: AppSpacing.x1 / 2,
    ),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppSpacing.radius4),
    ),
    child: Text(
      label,
      style: AppTypography.label.copyWith(
        color: foreground,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final activity = notification.activity;
    final date = activity.date;
    final hasProspect =
        activity.prospect.trim().isNotEmpty &&
        activity.prospect.toLowerCase() != 'actividad personal';

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radius16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDarkColor.withValues(alpha: .05),
            offset: const Offset(0, AppSpacing.x1),
            blurRadius: AppSpacing.x3,
          ),
        ],
      ),
      child: Material(
        color: palette.brandFill,
        borderRadius: BorderRadius.circular(AppSpacing.radius16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('notification-${notification.activityId}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        key: ValueKey(
                          'notification-title-${notification.activityId}',
                        ),
                        labelCase(notification.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle.copyWith(
                          color: AppColors.agendaInkWarning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x1),
                    if (!notification.isRead) ...[
                      Container(
                        key: ValueKey(
                          'new-notification-${notification.activityId}',
                        ),
                        width: AppSpacing.x2 + AppSpacing.x1 / 2,
                        height: AppSpacing.x2 + AppSpacing.x1 / 2,
                        decoration: BoxDecoration(
                          color: palette.onBrandSoft,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.x1),
                    ],
                    Text(
                      _elapsed,
                      style: AppTypography.label.copyWith(
                        color: palette.onBrand,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                if (hasProspect) ...[
                  const SizedBox(height: AppSpacing.x2),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x3,
                        vertical: AppSpacing.x1 / 2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: palette.onBrand),
                        borderRadius: BorderRadius.circular(AppSpacing.radius4),
                      ),
                      child: Text(
                        titleCase(activity.prospect),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(
                          color: palette.onBrand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.x2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: AppSpacing.x1,
                        runSpacing: AppSpacing.x1,
                        children: [
                          if (_medium.isNotEmpty)
                            _tag(
                              key: ValueKey(
                                'notification-medium-${notification.activityId}',
                              ),
                              label: _medium,
                              background: palette.accentFill,
                              foreground: palette.accentInk,
                            ),
                          _tag(
                            key: ValueKey(
                              'notification-date-${notification.activityId}',
                            ),
                            label:
                                '${_two(date.day)}/${_two(date.month)}/${date.year}',
                            background: AppColors.notificationTagTeal,
                            foreground: AppColors.textDarkColor,
                          ),
                          _tag(
                            key: ValueKey(
                              'notification-time-${notification.activityId}',
                            ),
                            label: '${_two(date.hour)}:${_two(date.minute)}',
                            background: AppColors.notificationTagTeal,
                            foreground: AppColors.textDarkColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
