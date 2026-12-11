import 'package:flutter/material.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';

class HomeCardArrow extends StatelessWidget {
  const HomeCardArrow({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox.square(
      dimension: AppSpacing.x10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radius12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: AppSpacing.x8,
              height: AppSpacing.x8,
              color: palette.accentInk,
            ),
            Transform.scale(
              scale: 1.3,
              child: Icon(
                FluentIcons.arrow_square_up_right_24_filled,
                color: palette.accentFill,
                size: AppSpacing.x10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeTappableCard extends StatelessWidget {
  final Color color;
  final Widget child;
  final double? height;
  final VoidCallback? onTap;

  const HomeTappableCard({
    super.key,
    required this.color,
    required this.child,
    this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radius16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}
