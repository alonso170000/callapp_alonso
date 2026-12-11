import 'package:callerapp_frontend/presentation/models/lead_initials.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';

class LeadInitialsAvatarWidget extends StatelessWidget {
  const LeadInitialsAvatarWidget({
    super.key,
    required this.name,
    this.dimension,
    this.radius,
    this.backgroundColor = AppColors.secondaryColor,
    this.foregroundColor = AppColors.whiteColor,
  }) : assert(
         dimension == null || radius == null,
         'Provide dimension or radius, not both.',
       );

  final String? name;
  final double? dimension;
  final double? radius;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final size = dimension ?? (radius ?? 20) * 2;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            leadInitials(name),
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: AppTypography.bodyStrong.copyWith(
              color: foregroundColor,
              fontSize: size * .36,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
