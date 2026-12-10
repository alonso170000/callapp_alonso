import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/home_models.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

import 'prospect_avatar.dart';

class ProspectTile extends StatelessWidget {
  final ProspectItem item;

  const ProspectTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [ProspectAvatar(item: item)],
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.label.copyWith(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w400,
              height: 10 / 12,
            ),
          ),
          if (item.timeLabel != null) ...[
            const SizedBox(height: AppSpacing.x1),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x2,
                vertical: AppSpacing.x1,
              ),
              decoration: BoxDecoration(
                color: AppColors.notificationFollowUp,
                borderRadius: BorderRadius.circular(AppSpacing.radius12),
              ),
              child: Text(
                item.timeLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label.copyWith(
                  color: AppColors.textDarkColor,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
