import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';

class ProfileSettingRow extends StatelessWidget {
  final String title;
  final String value;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onPressed;

  const ProfileSettingRow({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.actionLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle.copyWith(
                  color: palette.onBrandSoft,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.x1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label.copyWith(
                  color: palette.onBrand,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        if (icon != null && actionLabel != null) ...[
          const SizedBox(width: AppSpacing.x2),
          AppPressBounce(
            enabled: onPressed != null,
            child: IconButton(
              tooltip: actionLabel,
              onPressed: onPressed,
              constraints: const BoxConstraints(
                minWidth: AppSpacing.x10,
                minHeight: AppSpacing.x10,
              ),
              padding: EdgeInsets.zero,
              icon: Container(
                width: AppSpacing.x9,
                height: AppSpacing.x9,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.accentFill,
                  borderRadius: BorderRadius.circular(AppSpacing.radius8),
                ),
                child: Icon(
                  icon,
                  size: AppSpacing.icon20,
                  color: palette.accentInk,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
