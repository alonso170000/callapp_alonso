import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_avatar_badge.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_tag.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/colors/prospect_tag_colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';

/// Secciones plegables del detalle del prospecto: etiqueta del chip, título
/// del panel y colores con los que se pintan (se adaptan al modo claro/oscuro).
enum ProspectSection {
  followUp('Seguimiento', 'Registrar seguimiento'),
  discovery('Discovery', 'Registrar discovery'),
  scripts('Guiones', 'Guiones de llamadas'),
  data('Prospecto', 'Datos del prospecto'),
  history('Historial', 'Historial');

  const ProspectSection(this.label, this.title);

  final String label;
  final String title;

  static ProspectSection? byLabel(String label) {
    for (final section in values) {
      if (section.label == label) return section;
    }
    return null;
  }

  Color accent(AppPalette palette) => switch (this) {
    ProspectSection.followUp => palette.sectionFollowUp,
    ProspectSection.discovery => palette.sectionDiscovery,
    ProspectSection.scripts => palette.sectionScripts,
    ProspectSection.data => palette.sectionData,
    ProspectSection.history => palette.sectionHistory,
  };

  Color accentInk(AppPalette palette) => switch (this) {
    ProspectSection.history => palette.sectionHistoryInk,
    ProspectSection.followUp ||
    ProspectSection.discovery ||
    ProspectSection.scripts ||
    ProspectSection.data => AppColors.secondaryColor,
  };
}

class ProspectDetailHeader extends StatelessWidget {
  final ProspectRecord prospect;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback? onScheduleFollowUp;
  const ProspectDetailHeader({
    super.key,
    required this.prospect,
    required this.selected,
    required this.onToggle,
    this.onScheduleFollowUp,
  });

  Widget _dateBadge(BuildContext context, DateTime? date) {
    const days = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    if (date == null) return _textBadge(context, 'Sin fecha', fontSize: 16);
    return _badgeSurface(
      context,
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(days[date.weekday - 1], style: AppTypography.caption),
                    Text(
                      months[date.month - 1],
                      style: AppTypography.caption.copyWith(height: 1),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.x1),
                Text(
                  date.day.toString().padLeft(2, '0'),
                  textAlign: TextAlign.right,
                  style: AppTypography.title.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                ),
              ],
            ),
            Text('${date.year}', maxLines: 1, style: AppTypography.caption),
          ],
        ),
      ),
    );
  }

  Widget _timeBadge(BuildContext context, DateTime date) => _badgeSurface(
    context,
    FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${date.hour % 12 == 0 ? 12 : date.hour % 12}:${date.minute.toString().padLeft(2, '0')}',
            maxLines: 1,
            style: AppTypography.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
          Text(
            date.hour < 12 ? 'am' : 'pm',
            maxLines: 1,
            style: AppTypography.caption,
          ),
        ],
      ),
    ),
  );

  Widget _textBadge(
    BuildContext context,
    String text, {
    required double fontSize,
    double height = 0.95,
  }) {
    final isStaggered = text == 'Sin\nventa' || text == 'Venta\nrealizada';
    final lines = text.split('\n');

    return _badgeSurface(
      context,
      FittedBox(
        fit: BoxFit.scaleDown,
        child: isStaggered && lines.length == 2
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    lines[0],
                    style: AppTypography.title.copyWith(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w400,
                      height: height,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text(
                      lines[1], //
                      style: AppTypography.title.copyWith(
                        fontSize: fontSize,
                        height: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              )
            : Text(
                text,
                textAlign: TextAlign.center,
                style: AppTypography.title.copyWith(
                  fontSize: fontSize,
                  height: height,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _badgeSurface(BuildContext context, Widget child) {
    final palette = AppPalette.of(context);
    return Container(
      height: 56,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x2,
        vertical: AppSpacing.x1,
      ),
      decoration: BoxDecoration(
        color: palette.brandDeep,
        borderRadius: BorderRadius.circular(AppSpacing.radius12),
      ),
      child: DefaultTextStyle(
        style: AppTypography.bodySmall.copyWith(color: palette.onBrand),
        child: child,
      ),
    );
  }

  Widget _indicator(
    BuildContext context, {
    required Widget badge,
    String? label,
    Key? key,
  }) => Column(
    key: key,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      badge,
      const SizedBox(height: AppSpacing.x1),
      _indicatorLabel(context, label),
    ],
  );

  Widget _indicatorLabel(BuildContext context, String? label) => SizedBox(
    height: AppSpacing.icon16,
    child: label == null
        ? const SizedBox.shrink()
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: AppTypography.label.copyWith(
                color: AppPalette.of(context).onBrand,
              ),
            ),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final next = prospect.nextContact;
    final showNextTime = next != null && (next.hour != 0 || next.minute != 0);
    return Container(
      decoration: BoxDecoration(
        color: palette.brandFill,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          children: [
            Row(
              children: [
                AppPressBounce(
                  child: IconButton(
                    tooltip: 'Volver',
                    color: palette.headerForeground,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 40,
                      height: 40,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 24),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        prospect.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle.copyWith(
                          color: palette.onBrand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Wrap(
                        spacing: 4,
                        children: [
                          ProspectStatusTag(status: prospect.status),
                          if (prospect.isClient)
                            ProspectTag(
                              label: 'Cliente',
                              background: ProspectTagColors.client,
                              foreground: ProspectTagColors.clientForeground,
                            ),
                        ],
                      ),
                      if (prospect.assignedBy != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.x1),
                          child: Text(
                            'Asignado por ${prospect.assignedBy?.split(' ').take(2).join(' ')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: palette.onBrand.withValues(alpha: .8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ProspectAvatarBadge(prospect: prospect, radius: AppSpacing.x5),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: showNextTime ? 2 : 1,
                  child: Semantics(
                    button: true,
                    enabled: onScheduleFollowUp != null,
                    label: next == null
                        ? 'Agendar próximo contacto'
                        : 'Próximo contacto agendado',
                    child: InkWell(
                      key: const ValueKey('schedule-follow-up-indicator'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: onScheduleFollowUp,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: next == null
                                    ? _textBadge(
                                        context,
                                        'Sin agendar',
                                        fontSize: 16,
                                      )
                                    : _dateBadge(context, next),
                              ),
                              if (showNextTime) ...[
                                const SizedBox(width: AppSpacing.x3),
                                Expanded(
                                  child: KeyedSubtree(
                                    key: const ValueKey(
                                      'next-contact-time-indicator',
                                    ),
                                    child: _timeBadge(context, next),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.x1),
                          _indicatorLabel(context, 'Próximo contacto'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: _indicator(
                    context,
                    key: const ValueKey('assignment-date-indicator'),
                    label: 'Asignación',
                    badge: _dateBadge(context, prospect.assignedAt),
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: _indicator(
                    context,
                    key: const ValueKey('sale-indicator'),
                    label: 'Venta',
                    badge: _textBadge(
                      context,
                      prospect.status == 'Venta realizada'
                          ? 'Venta\nrealizada'
                          : 'Sin\nventa',
                      fontSize: 20,
                      height: 0.95,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ProspectSection.values
                    .map(
                      (section) => Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.x2),
                        child: FilterChip(
                          label: Text(section.label),
                          selected: selected.contains(section.label),
                          onSelected: (_) => onToggle(section.label),
                          showCheckmark: false,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          labelPadding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.x1,
                            horizontal: AppSpacing.x1,
                          ),
                          backgroundColor: AppColors.secondaryColor,
                          selectedColor: section.accent(palette),
                          labelStyle: AppTypography.chip.copyWith(
                            color: selected.contains(section.label)
                                ? section.accentInk(palette)
                                : AppColors.verdePastelColor,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProspectDetailPanel extends StatefulWidget {
  final String title;
  final Color headerColor;
  final Color bodyColor;

  /// Tinta del título y del contenido del encabezado.
  final Color? foreground;
  final Widget child;
  final bool initiallyExpanded;
  final bool nested;
  final int expansionRevision;
  final TextStyle? titleStyle;
  final double radius;
  final EdgeInsets headerPadding;
  const ProspectDetailPanel({
    super.key,
    required this.title,
    required this.headerColor,
    required this.bodyColor,
    this.foreground,
    required this.child,
    this.initiallyExpanded = false,
    this.nested = false,
    this.expansionRevision = 0,
    this.titleStyle,
    this.radius = AppSpacing.radius16,
    this.headerPadding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.x3,
      vertical: AppSpacing.x3,
    ),
  });
  @override
  State<ProspectDetailPanel> createState() => _ProspectDetailPanelState();
}

class _ProspectDetailPanelState extends State<ProspectDetailPanel> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  void didUpdateWidget(covariant ProspectDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expansionRevision != widget.expansionRevision) {
      _expanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final headerColor = widget.nested
        ? palette.panelBodyFill
        : widget.headerColor;
    final bodyColor = widget.nested ? palette.panelBodyFill : widget.bodyColor;
    return Material(
      color: bodyColor,
      borderRadius: BorderRadius.circular(widget.radius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Material(
            color: headerColor,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: widget.headerPadding,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: (widget.titleStyle ?? AppTypography.cardTitle)
                            .copyWith(
                              color: widget.foreground ?? palette.panelInk,
                            ),
                      ),
                    ),
                    Container(
                      width: widget.nested ? AppSpacing.x7 : AppSpacing.icon32,
                      height: widget.nested ? AppSpacing.x7 : AppSpacing.icon32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.panelArrowFill,
                        borderRadius: BorderRadius.circular(AppSpacing.radius8),
                      ),
                      child: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: palette.panelArrowForeground,
                        size: widget.nested
                            ? AppSpacing.icon20
                            : AppSpacing.icon20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Visibility(
            visible: _expanded,
            maintainState: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x2,
                0,
                AppSpacing.x2,
                AppSpacing.x2,
              ),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}
