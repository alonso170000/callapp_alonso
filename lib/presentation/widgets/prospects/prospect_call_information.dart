import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_detail_widgets.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

class ProspectCallInformation extends StatelessWidget {
  final ProspectRecord prospect;

  const ProspectCallInformation({super.key, required this.prospect});

  String _duration(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60);
    return '${minutes}min ${seconds}s';
  }

  Widget _field(BuildContext context, String label, Widget value) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
        ),
        const SizedBox(height: AppSpacing.x1),
        value,
      ],
    ),
  );

  Widget _value(BuildContext context, String text, {bool compact = false}) =>
      Container(
        width: compact ? null : double.infinity,
        constraints: const BoxConstraints(minHeight: AppSpacing.x12),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x3,
          vertical: AppSpacing.x3,
        ),
        decoration: BoxDecoration(
          color: AppPalette.of(context).nestedFieldFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius8),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body.copyWith(
            fontSize: 16,
            color: AppPalette.of(context).nestedSurfaceInk,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final duration = prospect.lastCallDuration;
    final callAt = prospect.lastCallAt;
    return ProspectDetailPanel(
      title: 'Información de la llamada',
      headerColor: AppPalette.of(context).panelHeaderFill,
      bodyColor: AppPalette.of(context).panelBodyFill,
      nested: true,
      initiallyExpanded: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x2),
        decoration: BoxDecoration(
          color: AppPalette.of(context).nestedSurfaceFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: callAt == null
            ? Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                child: Text(
                  'Sin llamada registrada.',
                  style: AppTypography.body.copyWith(
                    color: AppPalette.of(context).nestedSurfaceInk,
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _field(
                    context,
                    'Duración de llamada',
                    _value(
                      context,
                      duration == null ? 'No registrada' : _duration(duration),
                    ),
                  ),
                  _field(
                    context,
                    'Estado de llamada',
                    _value(
                      context,
                      prospect.lastCallStatus ?? prospect.lastContactResult,
                    ),
                  ),
                  _field(
                    context,
                    'Fecha/hora',
                    Wrap(
                      spacing: 8,
                      runSpacing: AppSpacing.x2,
                      children: [
                        _value(
                          context,
                          MaterialLocalizations.of(context)
                              .formatCompactDate(callAt),
                          compact: true,
                        ),
                        _value(
                          context,
                          TimeOfDay.fromDateTime(callAt).format(context),
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  if (prospect.lastCallAudioName?.trim().isNotEmpty == true)
                    _field(
                      context,
                      'Audio registrado',
                      _value(context, prospect.lastCallAudioName!.trim()),
                    ),
                ],
              ),
      ),
    );
  }
}
