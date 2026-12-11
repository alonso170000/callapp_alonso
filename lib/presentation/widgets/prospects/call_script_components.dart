import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class CallScriptBenefits extends StatelessWidget {
  final List<String> items;
  final Color? color;

  const CallScriptBenefits({super.key, required this.items, this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: color ?? AppPalette.of(context).scriptSpeechFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Iconsax.tick_circle_copy,
                    size: AppSpacing.icon16,
                    color: AppPalette.of(context).onSurface,
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.body.copyWith(
                        color: AppPalette.of(context).scriptSurfaceInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    ),
  );
}

/// Shared reading surfaces for the initial and follow-up call scripts.
class CallScriptSpeech extends StatelessWidget {
  final String text;
  const CallScriptSpeech({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppPalette.of(context).scriptSpeechFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius12),
    ),
    child: Text(
      text,
      style: AppTypography.body.copyWith(
        color: AppPalette.of(context).scriptSpeechInk,
        height: 1.45,
      ),
    ),
  );
}

class CallScriptNote extends StatelessWidget {
  final String text;
  final bool discovery;
  const CallScriptNote({super.key, required this.text, this.discovery = false});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppPalette.of(context).scriptNoteFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppPalette.of(context).nestedSurfaceInk,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Tarjeta de servicios compartida por ambas llamadas.
class CallScriptServiceCard extends StatelessWidget {
  final String title;
  final List<String> items;
  final String separator;

  const CallScriptServiceCard({
    super.key,
    required this.title,
    required this.items,
    this.separator = '',
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppPalette.of(context).nestedFieldFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius12),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x3,
            vertical: AppSpacing.x2,
          ),
          color: AppColors.secondaryColor,
          child: Text(
            title,
            style: AppTypography.body.copyWith(
              color: AppPalette.of(context).onBrand,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.x3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++)
                Text(
                  '${items[i]}${i < items.length - 1 ? separator : ''}',
                  style: AppTypography.body.copyWith(
                    color: AppPalette.of(context).nestedSurfaceInk,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Apila las secciones en móvil para mantener sus textos legibles.
class CallScriptColumns extends StatelessWidget {
  final List<Widget> children;
  const CallScriptColumns({super.key, required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      spacing: AppSpacing.x3,
      runSpacing: AppSpacing.x3,
      children: children
          .map(
            (child) => SizedBox(
              width: constraints.maxWidth < 540
                  ? constraints.maxWidth
                  : (constraints.maxWidth -
                            AppSpacing.x3 * (children.length - 1)) /
                        children.length,
              child: child,
            ),
          )
          .toList(),
    ),
  );
}
