import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/widgets/notifications/notifications_sheet.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/services/notification_service.dart';

class HomeHeader extends StatelessWidget {
  final String userName;
  final String title;
  final ValueChanged<AgendaActivity>? onNotificationActivity;

  const HomeHeader({
    super.key,
    required this.userName,
    this.title = 'Bienvenido',
    this.onNotificationActivity,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.headline.copyWith(
                  color: palette.pageTitle,
                ),
              ),
              const SizedBox(height: AppSpacing.x1),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x3,
                  vertical: AppSpacing.x1,
                ),
                decoration: BoxDecoration(
                  color: palette.greetingPillFill,
                  borderRadius: BorderRadius.circular(AppSpacing.radius8),
                ),
                child: Text(
                  userName.split(' ').take(2).join(' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    color: palette.onBrand,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.x1),
        _UserAvatar(onNotificationActivity: onNotificationActivity),
      ],
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({this.onNotificationActivity});

  final ValueChanged<AgendaActivity>? onNotificationActivity;

  Future<void> _openNotifications(BuildContext context) async {
    final activity = await showNotificationsSheet(context);
    if (activity != null) onNotificationActivity?.call(activity);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: NotificationService.instance,
      builder: (context, _) {
        final unread = NotificationService.instance.unreadCount;
        return SizedBox(
          width: 76,
          height: 76,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                right: AppSpacing.x1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.verdePastelColor,
                      size: 56,
                    ),
                  ),
                ),
              ),
              Positioned(
                key: unread > 0
                    ? const ValueKey('notification-unread-badge')
                    : null,
                right: 0,
                bottom: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: unread > 0
                        ? AppColors.homeNotificationBadge
                        : AppColors.accentColor,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(
                        color: Theme.of(context).colorScheme.surface,
                        width: 2,
                      ),
                    ),
                  ),
                  child: AppPressBounce(
                    child: IconButton(
                      tooltip: 'Notificaciones',
                      padding: EdgeInsets.zero,
                      onPressed: () => _openNotifications(context),
                      icon: unread > 0
                          ? Text(
                              unread > 99 ? '99+' : '$unread',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.whiteColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                            )
                          : const Icon(
                              Iconsax.notification,
                              color: AppColors.whiteColor,
                              size: AppSpacing.icon16,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
