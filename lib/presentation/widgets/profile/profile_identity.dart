import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/presentation/models/profile_models.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';

class ProfileIdentity extends StatelessWidget {
  final ProfileData profile;
  final String? role;

  const ProfileIdentity({super.key, required this.profile, this.role});

  Widget _badge(
    String text, {
    required Color background,
    required Color foreground,
    required TextStyle style,
    EdgeInsetsGeometry padding = const EdgeInsets.all(AppSpacing.x3),
  }) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppSpacing.radius6),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: style.copyWith(color: foreground),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final compactName = profile.name.split(' ').take(2).join(' ');
    final roleValue = role?.trim().isNotEmpty == true
        ? role!.trim()
        : profile.rol.trim();
    final displayedRole = roleValue.isEmpty ||
            roleValue.toLowerCase() == 'no disponible'
        ? 'No disponible'
        : titleCase(roleValue);
    final chipStyle = AppTypography.cardTitle.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x5),
              child: CircleAvatar(
                radius: AppSpacing.x12,
                backgroundColor: palette.brandFill,
                child: Icon(
                  Icons.person_rounded,
                  size: AppSpacing.x12 + AppSpacing.x6,
                  color: palette.onBrandSoft,
                ),
              ),
            ),
            _badge(
              titleCase(compactName),
              background: palette.accentFill,
              foreground: palette.onBrand,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.x3,
                vertical: AppSpacing.x2,
              ),
              style: AppTypography.title.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x2),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            _badge(
              profile.phone,
              background: palette.brandFill,
              foreground: palette.onBrand,
              style: chipStyle,
            ),
            _badge(
              profile.email,
              background: palette.brandFill,
              foreground: palette.onBrand,
              style: chipStyle,
            ),
            _badge(
              displayedRole,
              background: palette.brandFill,
              foreground: palette.onBrand,
              style: chipStyle,
            ),
          ],
        ),
      ],
    );
  }
}
