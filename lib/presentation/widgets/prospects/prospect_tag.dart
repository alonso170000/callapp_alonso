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
    this.compact = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? AppSpacing.x1 : AppSpacing.x2,
      vertical: compact ? 0 : AppSpacing.x1,
    ),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppSpacing.radius4),
    ),
    child: Text(label, style: AppTypography.chip.copyWith(color: foreground)),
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
