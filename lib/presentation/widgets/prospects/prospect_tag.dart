import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/resources/colors/prospect_tag_colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';

class ProspectTag extends StatelessWidget {
  const ProspectTag({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x2,
      vertical: AppSpacing.x1,
    ),
    color: background,
    child: Text(label, style: AppTypography.tag.copyWith(color: foreground)),
  );
}

class ProspectStatusTag extends StatelessWidget {
  const ProspectStatusTag({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) => ProspectTag(
    label: labelCase(status),
    background: ProspectTagColors.status(status),
    foreground: ProspectTagColors.foreground(status),
  );
}
