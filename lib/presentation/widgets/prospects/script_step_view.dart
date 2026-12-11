import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:callerapp_frontend/presentation/models/guion_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/call_script_components.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/services/script_template.dart';

class ScriptStepView extends StatelessWidget {
  const ScriptStepView({
    super.key,
    required this.paso,
    required this.canGoBack,
    required this.onBack,
    required this.onNavigate,
    required this.onRestart,
    required this.prospectName,
    required this.asesorName,
    this.desarrolloName,
  });
  final GuionPaso paso;
  final bool canGoBack;
  final VoidCallback onBack;
  final ValueChanged<int> onNavigate;
  final VoidCallback onRestart;
  final String prospectName;
  final String asesorName;
  final String? desarrolloName;
  String _render(String text) => renderScriptText(
    text,
    nombre: prospectName,
    asesor: asesorName,
    desarrollo: desarrolloName,
  );
  IconData? _icon(String? icon) => switch (icon) {
    'inversion' => Iconsax.chart_2_copy,
    'vivienda' => Iconsax.home_2_copy,
    'renta' => Iconsax.key_copy,
    _ => null,
  };

  ButtonStyle _responseStyle(AppPalette palette) => OutlinedButton.styleFrom(
    backgroundColor: palette.nestedFieldFill,
    foregroundColor: palette.onSurface,
    minimumSize: const Size.fromHeight(AppSpacing.x11),
    side: BorderSide(color: palette.onSurface, width: 1.5),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius12),
    ),
    textStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
    iconSize: AppSpacing.icon24,
  );

  ButtonStyle _actionStyle(AppPalette palette) => FilledButton.styleFrom(
    backgroundColor: palette.scriptActionFill,
    foregroundColor: palette.scriptActionInk,
    minimumSize: const Size.fromHeight(AppSpacing.x11),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
    ),
    textStyle: AppTypography.button,
    iconColor: palette.scriptActionInk,
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final renderedContent = _render(paso.contenido);
    final renderedNote = paso.notaAsesor == null
        ? null
        : _render(paso.notaAsesor!);
    final renderedBullets = paso.vinetas.map(_render).toList();
    final unresolved =
        hasUnresolvedVariables(renderedContent) ||
        (renderedNote != null && hasUnresolvedVariables(renderedNote)) ||
        renderedBullets.any(hasUnresolvedVariables);
    final note = renderedNote == null || renderedNote.trim().isEmpty
        ? null
        : CallScriptNote(text: renderedNote);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (canGoBack)
              Semantics(
                label: 'Volver al paso anterior',
                button: true,
                child: AppPressBounce(
                  child: SizedBox.square(
                    dimension: AppSpacing.x10,
                    child: IconButton(
                      tooltip: 'Volver al paso anterior',
                      onPressed: onBack,
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: palette.scriptSurfaceInk,
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Text(
                paso.titulo,
                style: AppTypography.subtitle.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.scriptSurfaceInk,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x2),
        if (paso.notaPosicion == 'antes' && note != null) ...[
          note,
          const SizedBox(height: AppSpacing.x2),
        ],
        for (final paragraph in renderedContent.split(RegExp(r'\n\s*\n'))) ...[
          CallScriptSpeech(text: paragraph),
          const SizedBox(height: AppSpacing.x2),
        ],
        if (renderedBullets.isNotEmpty) ...[
          CallScriptBenefits(items: renderedBullets),
          const SizedBox(height: AppSpacing.x2),
        ],
        if (paso.notaPosicion != 'antes' && note != null) ...[
          note,
          const SizedBox(height: AppSpacing.x2),
        ],
        if (unresolved) ...[
          const CallScriptNote(
            text: 'Sustituye las variables entre llaves antes de leer.',
          ),
          const SizedBox(height: AppSpacing.x2),
        ],
        if (paso.opciones.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: AppSpacing.x2,
              runSpacing: AppSpacing.x2,
              children: paso.opciones
                  .map(
                    (option) => SizedBox(
                      width: constraints.maxWidth < 360
                          ? constraints.maxWidth
                          : (constraints.maxWidth - AppSpacing.x2) / 2,
                      child: AppPressBounce(
                        child: OutlinedButton.icon(
                          style: _responseStyle(palette),
                          onPressed: () => onNavigate(option.siguientePasoId),
                          icon: _icon(option.icono) == null
                              ? const SizedBox.shrink()
                              : Icon(_icon(option.icono)),
                          label: Text(
                            option.etiqueta,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          )
        else if (paso.siguientePasoId != null)
          SizedBox(
            width: double.infinity,
            child: AppPressBounce(
              child: FilledButton.icon(
                style: _actionStyle(palette),
                onPressed: () => onNavigate(paso.siguientePasoId!),
                iconAlignment: IconAlignment.end,
                icon: Icon(
                  Iconsax.arrow_right_3_copy,
                  color: palette.scriptActionInk,
                ),
                label: Text('Seguir leyendo', style: AppTypography.body.copyWith(fontWeight: FontWeight.w700) ),
              ),
            ),
          )
        else
          Center(
            child: Column(
              children: [
                AppPressBounce(
                  child: TextButton(
                    onPressed: onRestart,
                    child: Text(
                      'Volver al inicio',
                      style: AppTypography.body.copyWith(
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
