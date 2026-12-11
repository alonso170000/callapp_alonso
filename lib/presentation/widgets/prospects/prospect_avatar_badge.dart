import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/widgets/lead_initials_avatar_widget.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:flutter/material.dart';

/// Avatar con iniciales de un prospecto.
class ProspectAvatarBadge extends StatelessWidget {
  final ProspectRecord prospect;
  final double radius;
  final Color? borderColor;

  const ProspectAvatarBadge({
    super.key,
    required this.prospect,
    this.radius = 16,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: borderColor == null ? EdgeInsets.zero : const EdgeInsets.all(2),
      decoration: BoxDecoration(shape: BoxShape.circle, color: borderColor),
      child: LeadInitialsAvatarWidget(
        name: prospect.name,
        radius: radius,
        backgroundColor: AppColors.secondaryColor,
        foregroundColor: AppColors.verdePastelColor,
      ),
    );
  }
}
