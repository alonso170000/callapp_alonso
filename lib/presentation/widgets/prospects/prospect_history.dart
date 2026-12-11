import 'package:callerapp_frontend/presentation/models/call_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_history_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_call_history_panel.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_detail_widgets.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ProspectHistory extends StatelessWidget {
  final List<ProspectHistoryComment> comments;
  final ProspectDiscoverySummary discoverySummary;
  final List<ProspectEmailHistoryEntry> emails;
  final List<ProspectCallHourEntry> callHours;
  final List<ProspectCallRecord> calls;
  final List<String> sessionEntries;

  const ProspectHistory({
    super.key,
    required this.comments,
    required this.discoverySummary,
    required this.emails,
    required this.callHours,
    this.calls = const [],
    this.sessionEntries = const [],
  });

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  Widget _summaryField(BuildContext context, String label, String value) =>
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.x2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.label.copyWith(
                color: AppPalette.of(context).nestedSurfaceInk,
              ),
            ),
            const SizedBox(height: AppSpacing.x1),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.x2),
              decoration: BoxDecoration(
                color: AppPalette.of(context).nestedFieldFill,
                borderRadius: BorderRadius.circular(AppSpacing.radius8),
              ),
              child: Text(
                value,
                style: AppTypography.body.copyWith(
                  color: AppPalette.of(context).nestedSurfaceInk,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _emailHistory(BuildContext context) {
    final palette = AppPalette.of(context);
    return ProspectDetailPanel(
      title: 'Historial de correos',
      headerColor: palette.panelBodyFill,
      bodyColor: palette.panelBodyFill,
      nested: true,
      initiallyExpanded: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x2),
        decoration: BoxDecoration(
          color: palette.nestedSurfaceFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: Column(
          children: emails
              .map(
                (email) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.x3),
                    decoration: BoxDecoration(
                      color: palette.nestedFieldFill,
                      borderRadius: BorderRadius.circular(AppSpacing.radius12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.mail_outline,
                          color: palette.onSurface,
                          size: AppSpacing.icon20,
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                email.templateName,
                                style: AppTypography.bodyStrong.copyWith(
                                  color: palette.onSurface,
                                ),
                              ),
                              Text(
                                email.description,
                                style: AppTypography.bodySmall.copyWith(
                                  color: palette.nestedSurfaceInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Text(
                          '${_date(email.sentAt)}\n${email.sentAt.hour.toString().padLeft(2, '0')}:'
                          '${email.sentAt.minute.toString().padLeft(2, '0')}',
                          textAlign: TextAlign.end,
                          style: AppTypography.caption.copyWith(
                            color: palette.mutedInk,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Color _hourColor(BuildContext context, int weekday, int hour) {
    for (final entry in callHours) {
      if (entry.weekday == weekday && entry.hour == hour) {
        return entry.status == ProspectCallHourStatus.answered
            ? AppPalette.of(context).historyEffectivenessAnswered
            : AppPalette.of(context).historyEffectivenessUnanswered;
      }
    }
    return AppPalette.of(context).nestedFieldFill;
  }

  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: AppSpacing.x3, height: AppSpacing.x3, color: color),
      const SizedBox(width: AppSpacing.x1),
      Text(label, style: AppTypography.caption),
    ],
  );

  Widget _callHistory(BuildContext context) {
    const days = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sa', 'Do'];
    final palette = AppPalette.of(context);
    return ProspectDetailPanel(
      title: 'Historial de llamadas por horario',
      headerColor: palette.panelBodyFill,
      bodyColor: palette.panelBodyFill,
      nested: true,
      initiallyExpanded: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x2),
        decoration: BoxDecoration(
          color: palette.nestedSurfaceFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: Column(
          children: [
            Row(
              children: [
                _periodLabel(context, '2026'),
                const SizedBox(width: AppSpacing.x2),
                _periodLabel(context, 'Octubre'),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: Container(
                    height: AppSpacing.x10,
                    decoration: BoxDecoration(
                      color: palette.nestedFieldFill,
                      borderRadius: BorderRadius.circular(AppSpacing.radius8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Icon(
                          Icons.chevron_left,
                          color: palette.nestedSurfaceInk,
                          size: AppSpacing.icon20,
                        ),
                        Flexible(
                          child: Text(
                            'Semana 12 - 18',
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(
                              color: palette.nestedSurfaceInk,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: palette.nestedSurfaceInk,
                          size: AppSpacing.icon20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x2),
            Text(
              'D Í A   D E   L A   S E M A N A',
              style: AppTypography.caption.copyWith(
                color: palette.mutedInk,
                fontSize: 10,
              ),
            ),
            Row(
              children: [
                const SizedBox(width: 29),
                ...days.map(
                  (day) => Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        color: palette.nestedSurfaceInk,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            for (var hour = 0; hour < 24; hour++)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 29,
                      child: Text(
                        hour.toString().padLeft(2, '0'),
                        textAlign: TextAlign.right,
                        style: AppTypography.caption.copyWith(
                          color: palette.mutedInk,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    for (var weekday = 1; weekday <= 7; weekday++)
                      Expanded(
                        child: Container(
                          height: 17,
                          margin: const EdgeInsets.only(right: 2),
                          decoration: BoxDecoration(
                            color: _hourColor(context, weekday, hour),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.x2),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 15,
              runSpacing: 5,
              children: [
                _legend(palette.historyEffectivenessAnswered, 'Atendida'),
                _legend(palette.historyEffectivenessUnanswered, 'Rechazada'),
                _legend(palette.nestedFieldFill, 'Sin actividad'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodLabel(BuildContext context, String text) => Container(
    height: AppSpacing.x10,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppPalette.of(context).nestedFieldFill,
      borderRadius: BorderRadius.circular(AppSpacing.radius8),
    ),
    child: Text(
      text,
      style: AppTypography.label.copyWith(
        color: AppPalette.of(context).nestedSurfaceInk,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      children: [
        ProspectDetailPanel(
          title: 'Historial de comentarios',
          headerColor: palette.panelBodyFill,
          bodyColor: palette.panelBodyFill,
          nested: true,
          initiallyExpanded: true,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x2),
            decoration: BoxDecoration(
              color: palette.nestedSurfaceFill,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
            ),
            child: Column(
              children: [
                for (var index = 0; index < comments.length; index++) ...[
                  ProspectHistoryCommentCard(comment: comments[index]),
                  if (index < comments.length - 1)
                    const SizedBox(height: AppSpacing.x2),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x3),
        ProspectDetailPanel(
          title: 'Resumen de discovery',
          headerColor: palette.panelBodyFill,
          bodyColor: palette.panelBodyFill,
          nested: true,
          initiallyExpanded: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x2,
              AppSpacing.x2,
              AppSpacing.x2,
              0,
            ),
            decoration: BoxDecoration(
              color: palette.nestedSurfaceFill,
              borderRadius: BorderRadius.circular(AppSpacing.radius12),
            ),
            child: Column(
              children: [
                _summaryField(context, 'Decisión', discoverySummary.decision),
                _summaryField(
                  context,
                  'Disposición',
                  discoverySummary.disposition,
                ),
                _summaryField(context, 'Dinero', discoverySummary.money),
                _summaryField(
                  context,
                  'Pasó a TO',
                  discoverySummary.transferredTo,
                ),
                _summaryField(
                  context,
                  'Discovery Completo',
                  discoverySummary.completed,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x3),
        _emailHistory(context),
        const SizedBox(height: AppSpacing.x3),
        if (calls.isNotEmpty) ...[
          ProspectCallHistoryPanel(calls: calls, loading: false),
          const SizedBox(height: AppSpacing.x3),
        ],
        _callHistory(context),
        if (sessionEntries.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.x3),
          ProspectDetailPanel(
            title: 'Registros de esta sesión',
            headerColor: palette.panelBodyFill,
            bodyColor: palette.panelBodyFill,
            nested: true,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.x2),
              decoration: BoxDecoration(
                color: palette.nestedSurfaceFill,
                borderRadius: BorderRadius.circular(AppSpacing.radius12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: sessionEntries
                    .map((entry) => Text('• $entry'))
                    .toList(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class ProspectHistoryCommentCard extends StatelessWidget {
  const ProspectHistoryCommentCard({super.key, required this.comment});
  final ProspectHistoryComment comment;
  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  String _time(DateTime value) {
    final hour = value.hour > 12 ? value.hour - 12 : value.hour;
    final suffix = value.hour >= 12 ? 'pm' : 'am';
    return '${hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}$suffix';
  }

  Widget _resultBadge(BuildContext context, ProspectContactResult result) {
    final palette = AppPalette.of(context);
    final (label, color) = switch (result) {
      ProspectContactResult.answered => (
        'Contestó',
        palette.historyPillAnswered,
      ),
      ProspectContactResult.unanswered => (
        'No contestó',
        palette.historyPillUnanswered,
      ),
      ProspectContactResult.appointment => (
        'Cita programada',
        palette.historyPillAppointment,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x1,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTypography.label.copyWith(color: palette.historyPillInk),
      ),
    );
  }

  Widget _commentCard(BuildContext context, ProspectHistoryComment comment) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x3),
        decoration: BoxDecoration(
          color: AppPalette.of(context).nestedFieldFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.x1,
              runSpacing: AppSpacing.x1,
              children: [
                Container(
                  width: AppSpacing.x7,
                  height: AppSpacing.x7,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).historyMediumIcon,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    switch (comment.medium) {
                      'correo' => Iconsax.sms_copy,
                      'whatsapp' => Iconsax.whatsapp_copy,
                      'facebook' => Iconsax.facebook_copy,
                      'telefono' => Iconsax.call_calling_copy,
                      _ => Icons.message_outlined,
                    },
                    size: AppSpacing.icon16,
                    color: AppColors.whiteColor,
                  ),
                ),
                ...comment.results.map(
                  (result) => _resultBadge(context, result),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x2),
            SizedBox(
              width: double.infinity,
              child: Text(
                comment.comment,
                style: AppTypography.body.copyWith(
                  color: AppPalette.of(context).nestedSurfaceInk,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x1),
            Text(
              '${_date(comment.createdAt)}   ${_time(comment.createdAt)}',
              style: AppTypography.caption.copyWith(
                color: AppPalette.of(context).mutedInk,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => _commentCard(context, comment);
}
