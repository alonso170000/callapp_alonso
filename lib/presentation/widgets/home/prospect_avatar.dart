import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/home_models.dart';
import 'package:callerapp_frontend/presentation/widgets/lead_initials_avatar_widget.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';

class ProspectAvatar extends StatelessWidget {
  final ProspectItem item;

  const ProspectAvatar({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          LeadInitialsAvatarWidget(name: item.name, dimension: 64),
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
