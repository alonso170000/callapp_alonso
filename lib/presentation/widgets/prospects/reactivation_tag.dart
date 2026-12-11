import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_tag.dart';
import 'package:flutter/widgets.dart';

class ReactivationTag extends StatelessWidget {
  final bool compact;

  const ReactivationTag({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) => ProspectTag(
    key: const ValueKey('reactivation-tag'),
    label: 'Reactivación',
    background: AppColors.prospectTagReactivation,
    foreground: AppColors.prospectTagReactivationInk,
    compact: compact,
  );
}
