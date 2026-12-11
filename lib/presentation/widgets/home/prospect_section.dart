import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/home_models.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

import 'home_card_components.dart';
import 'prospect_tile.dart';

class ProspectSection extends StatelessWidget {
  final String title;
  final Color color;
  final List<ProspectItem> prospects;
  final bool showAddButton;
  final double height;
  final VoidCallback? onOpen;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onProspect;

  const ProspectSection({
    super.key,
    required this.title,
    required this.color,
    required this.prospects,
    this.showAddButton = false,
    this.height = 140,
    this.onOpen,
    this.onAdd,
    this.onProspect,
  });

  @override
  Widget build(BuildContext context) {
    return HomeTappableCard(
      color: AppColors.primaryColor,
      onTap: onOpen,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(
                        color: AppColors.whiteColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const HomeCardArrow(),
                ],
              ),

              SingleChildScrollView(
                padding: const EdgeInsets.only(top: AppSpacing.x2),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.x4,
                  children: [
                    if (showAddButton) _AddProspectTile(onTap: onAdd),
                    if (prospects.isEmpty)
                      Text(
                        'Sin prospectos',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.whiteColor,
                        ),
                      ),
                    for (var i = 0; i < prospects.length; i++)
                      InkWell(
                        onTap: onProspect == null ? null : () => onProspect!(i),
                        child: ProspectTile(item: prospects[i]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddProspectTile extends StatelessWidget {
  final VoidCallback? onTap;

  const _AddProspectTile({this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      width: 64,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Material(
            color: palette.cardAddFill,
            borderRadius: BorderRadius.circular(AppSpacing.radius12),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.add_rounded,
                  color: palette.cardAddForeground,
                  size: AppSpacing.icon40,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(
            'Agregar',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(
              color: AppColors.whiteColor,
            ),
          ),
        ],
      ),
    );
  }
}
