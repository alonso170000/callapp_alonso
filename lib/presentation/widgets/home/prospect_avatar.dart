import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/home_models.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

class ProspectAvatar extends StatelessWidget {
  final ProspectItem item;

  const ProspectAvatar({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final initials = item.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final fallback = Center(
      child: Text(
        initials,
        style: AppTypography.headline.copyWith(
          color: AppColors.verdePastelColor,
          fontSize: 20,
        ),
      ),
    );
    return SizedBox.square(
      dimension: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: ColoredBox(
            color: AppColors.verdePastelColor,
              child: item.avatarUrl == null || item.avatarUrl!.isEmpty
                  ? fallback
                  : Image.network(
                      item.avatarUrl!,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => fallback,
                    ),
            ),
          ),
          if (item.marker case final marker?)
            Positioned(
              right: 0,
              bottom: 0,
              child: Semantics(
                label: marker == ProspectActivityMarker.overdue
                    ? 'Actividad atrasada'
                    : 'Actividad pendiente',
                child: Container(
                  key: Key('prospect-activity-marker-${item.name}'),
                  width: AppSpacing.icon20,
                  height: AppSpacing.icon20,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: AppSpacing.icon16,
                    height: AppSpacing.icon16,
                    decoration: BoxDecoration(
                      color: marker == ProspectActivityMarker.overdue
                          ? AppColors.homeActivityOverdue
                          : AppColors.homeActivityPending,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
