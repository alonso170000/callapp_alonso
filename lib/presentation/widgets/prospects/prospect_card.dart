import 'package:callerapp_frontend/presentation/formatters/label_case.dart';
import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/colors/prospect_tag_colors.dart';
import 'package:flutter/material.dart';

import '../app_bottom_sheet.dart';

import 'package:callerapp_frontend/services/business_clock.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/contact_medium.dart';
import 'package:callerapp_frontend/presentation/models/prospect_action.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_avatar_badge.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/reactivation_tag.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_tag.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

class ProspectCard extends StatelessWidget {
  final ProspectRecord prospect;
  final VoidCallback? onTap;
  final ProspectAction action;
  final Future<void> Function(ContactMedium medium)? onContact;
  final VoidCallback? onContactOptions;
  const ProspectCard({
    super.key,
    required this.prospect,
    this.action = const ProspectAction(medium: ContactMedium.llamada),
    this.onTap,
    this.onContact,
    this.onContactOptions,
  });

  Future<void> _contact(BuildContext context, ContactMedium medium) async {
    await showAppBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                prospect.name,
                style: AppTypography.title.copyWith(
                  color: AppPalette.of(context).pageTitle,
                ),
              ),
              Text(
                medium == ContactMedium.llamada
                    ? 'Datos para llamar'
                    : 'Datos para ${medium.actionLabel.toLowerCase()}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppPalette.of(context).onSurface,
                ),
              ),
              const SizedBox(height: 12),
              SelectableText(prospect.phone),
              if (medium == ContactMedium.correo)
                SelectableText(prospect.email),
              const SizedBox(height: 12),
              Text(
                prospect.id == null
                    ? 'Contacto de ejemplo'
                    : 'Datos de contacto',
                style: AppTypography.bodySmall.copyWith(
                  color: AppPalette.of(context).mutedInk,
                ),
              ),
              AppPressBounce(
                child: TextButton.icon(
                  onPressed: prospect.phone.isEmpty
                      ? null
                      : () async {
                          await Clipboard.setData(
                            ClipboardData(text: prospect.phone),
                          );
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Número copiado')),
                            );
                          }
                        },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copiar teléfono'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = prospect.appointment ?? prospect.nextContact;
    final now = businessNow();
    final today = DateUtils.dateOnly(now);
    final dateColor = date != null && DateUtils.dateOnly(date).isBefore(today)
        ? AppColors.prospectTagOverdue
        : AppColors.prospectTagSchedule;
    final timeColor = date != null && date.isBefore(now)
        ? AppColors.prospectTagOverdue
        : AppColors.prospectTagSchedule;
    String two(int value) => value.toString().padLeft(2, '0');
    final temperatureColor = ProspectTagColors.priority(prospect.temperature);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.x3),
        decoration: BoxDecoration(
          color: AppPalette.of(context).brandFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProspectAvatarBadge(
                  prospect: prospect,
                  radius: AppSpacing.x4,
                  borderColor: prospect.isClient
                      ? AppColors.prospectClientAvatarBorder
                      : null,
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prospect.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      Text(
                        prospect.id != null && prospect.lastCallAt == null
                            ? 'Sin llamadas registradas'
                            : prospect.lastCallAt != null &&
                                  prospect.daysSinceContact == 0
                            ? 'Llamada · Hoy'
                            : prospect.daysSinceContact == 0
                            ? 'Sin contacto'
                            : 'Llamada · Hace ${prospect.daysSinceContact} ${prospect.daysSinceContact == 1 ? 'día' : 'días'}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.verdePastelColor
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                _action(context),
              ],
            ),
            const SizedBox(height: AppSpacing.x1),
            Text(
              prospect.note,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.whiteColor,
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                ProspectStatusTag(status: prospect.status),
                _tag(
                  labelCase(prospect.temperature),
                  temperatureColor,
                  foreground: ProspectTagColors.foreground(
                    prospect.temperature,
                  ),
                ),
                if (prospect.isReactivation) const ReactivationTag(),
                if (prospect.isClient)
                  ProspectTag(
                    label: 'Cliente',
                    background: ProspectTagColors.client,
                    foreground: ProspectTagColors.clientForeground,
                  ),
                if (date != null)
                  _tag(
                    '${two(date.day)}-${two(date.month)}-${date.year}',
                    dateColor,
                  ),
                if (date != null)
                  _tag(
                    '${two(date.hour % 12 == 0 ? 12 : date.hour % 12)}:${two(date.minute)} ${date.hour < 12 ? 'AM' : 'PM'}',
                    timeColor,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(BuildContext context) {
    final medium = action.medium;
    if (!action.hasActivity) {
      final label = 'Elegir medio de contacto para ${prospect.name}';
      return Semantics(
        button: true,
        label: label,
        child: AppPressBounce(
          child: IconButton(
            tooltip: label,
            onPressed:
                onContactOptions ??
                () => onContact != null
                    ? onContact!(medium)
                    : _contact(context, medium),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.accentColor,
              foregroundColor: AppColors.whiteColor,
              minimumSize: const Size.square(AppSpacing.x9),
              maximumSize: const Size.square(AppSpacing.x9),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radius8),
              ),
            ),
            icon: const Icon(Iconsax.more_copy, size: AppSpacing.icon20),
          ),
        ),
      );
    }
    final suffix =
        ' · Seguimiento ${action.isOverdue ? 'atrasado' : 'agendado'}';
    final icon = switch (medium) {
      ContactMedium.llamada => Iconsax.call_calling_copy,
      ContactMedium.whatsapp => Iconsax.whatsapp_copy,
      ContactMedium.facebook => Iconsax.facebook_copy,
      ContactMedium.correo => Iconsax.sms_copy,
    };
    final available =
        medium == ContactMedium.facebook || medium.isAvailable(prospect);
    return AppPressBounce(
      child: IconButton(
        tooltip: '${medium.actionLabel} a ${prospect.name}$suffix',
        onPressed: !available
            ? null
            : () async {
                final action = onContact;
                if (action != null) {
                  await action(medium);
                } else {
                  await _contact(context, medium);
                }
              },
        style: IconButton.styleFrom(
          backgroundColor: AppColors.accentColor,
          foregroundColor: AppColors.whiteColor,
          minimumSize: const Size.square(AppSpacing.x9),
          maximumSize: const Size.square(AppSpacing.x9),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius8),
          ),
        ),
        icon: Icon(icon, size: AppSpacing.icon20),
      ),
    );
  }

  Widget _tag(
    String text,
    Color color, {
    Color foreground = AppColors.textDarkColor,
  }) {
    return ProspectTag(label: text, background: color, foreground: foreground);
  }
}
