import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/home_models.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

import 'home_card_components.dart';

class MetricSummaryCard extends StatelessWidget {
  final DashboardMetric metric;
  final VoidCallback? onTap;

  const MetricSummaryCard({super.key, required this.metric, this.onTap});

  @override
  Widget build(BuildContext context) {
    return HomeTappableCard(
      color: AppColors.primaryColor,
      height: 168,
      onTap: onTap,
      child: Stack(
        children: [
          const Positioned(
            top: AppSpacing.x3,
            right: AppSpacing.x3,
            child: HomeCardArrow(),
          ),
          Positioned.fill(
            left: AppSpacing.x3,
            right: AppSpacing.x3,
            bottom: AppSpacing.x4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.value.toString(),
                  style: AppTypography.display.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    height: 0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                Text(
                  metric.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
