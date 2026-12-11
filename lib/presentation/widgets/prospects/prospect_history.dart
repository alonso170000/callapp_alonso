import 'package:callerapp_frontend/presentation/models/call_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_history_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_call_history_panel.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_detail_widgets.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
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

  static const _panelColor = Color(0xFF713080);
  static const _fieldColor = Color(0xFF9139A8);

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  Widget _summaryField(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 2),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: _fieldColor,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
      ],
    ),
  );

  Widget _emailHistory(BuildContext context) {
    final palette = AppPalette.of(context);
    return ProspectDetailPanel(
      title: 'Historial de correos',
      headerColor: _panelColor,
      bodyColor: _panelColor,
      nested: true,
      initiallyExpanded: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: palette.nestedSurfaceFill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: emails
              .map(
                (email) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: palette.nestedSurfaceFill,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.mail_outline,
                          color: palette.nestedSurfaceInk,
                          size: 20,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                email.templateName,
                                style: TextStyle(
                                  fontFamily: 'BebasNeue',
                                  fontSize: 14,
                                  color: palette.nestedSurfaceInk,
                                ),
                              ),
                              Text(
                                email.description,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${_date(email.sentAt)}\n${email.sentAt.hour.toString().padLeft(2, '0')}:'
                          '${email.sentAt.minute.toString().padLeft(2, '0')}',
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 9),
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

  Color _hourColor(int weekday, int hour) {
    for (final entry in callHours) {
      if (entry.weekday == weekday && entry.hour == hour) {
        return entry.status == ProspectCallHourStatus.answered
            ? AppColors.prospectCallAnswered
            : AppColors.prospectCallUnanswered;
      }
    }
    return _fieldColor;
  }

  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 11, height: 11, color: color),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );

  Widget _callHistory(BuildContext context) {
    const days = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sa', 'Do'];
    return ProspectDetailPanel(
      title: 'Historial de llamadas por horario',
      headerColor: _panelColor,
      bodyColor: _panelColor,
      nested: true,
      initiallyExpanded: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(8, 9, 8, 10),
        decoration: BoxDecoration(
          color: AppPalette.of(context).nestedSurfaceFill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Row(
              children: [
                _periodLabel('2026'),
                const SizedBox(width: 6),
                _periodLabel('Octubre'),
                const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 39,
                    decoration: BoxDecoration(
                      color: _fieldColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Icon(Icons.chevron_left, color: Colors.white, size: 20),
                        Flexible(
                          child: Text(
                            'Semana 12 - 18',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'D Í A   D E   L A   S E M A N A',
              style: TextStyle(fontSize: 8, letterSpacing: 1.5),
            ),
            Row(
              children: [
                const SizedBox(width: 29),
                ...days.map(
                  (day) => Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11),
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
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    const SizedBox(width: 4),
                    for (var weekday = 1; weekday <= 7; weekday++)
                      Expanded(
                        child: Container(
                          height: 17,
                          margin: const EdgeInsets.only(right: 2),
                          decoration: BoxDecoration(
                            color: _hourColor(weekday, hour),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 15,
              runSpacing: 5,
              children: [
                _legend(AppColors.prospectCallAnswered, 'Atendida'),
                _legend(AppColors.prospectCallUnanswered, 'Rechazada'),
                _legend(_fieldColor, 'Sin actividad'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodLabel(String text) => Container(
    height: 39,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: _fieldColor,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 13),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ProspectDetailPanel(
        title: 'Historial de comentarios',
        headerColor: _panelColor,
        bodyColor: _panelColor,
        nested: true,
        initiallyExpanded: true,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppPalette.of(context).nestedSurfaceFill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              for (var index = 0; index < comments.length; index++) ...[
                ProspectHistoryCommentCard(comment: comments[index]),
                if (index < comments.length - 1) const SizedBox(height: 9),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      ProspectDetailPanel(
        title: 'Resumen de discovery',
        headerColor: _panelColor,
        bodyColor: _panelColor,
        nested: true,
        initiallyExpanded: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
          decoration: BoxDecoration(
            color: AppPalette.of(context).nestedSurfaceFill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _summaryField('Decisión', discoverySummary.decision),
              _summaryField('Disposición', discoverySummary.disposition),
              _summaryField('Dinero', discoverySummary.money),
              _summaryField('Pasó a TO', discoverySummary.transferredTo),
              _summaryField('Discovery Completo', discoverySummary.completed),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      _emailHistory(context),
      const SizedBox(height: 10),
      if (calls.isNotEmpty) ...[
        ProspectCallHistoryPanel(calls: calls, loading: false),
        const SizedBox(height: 10),
      ],
      _callHistory(context),
      if (sessionEntries.isNotEmpty) ...[
        const SizedBox(height: 10),
        ProspectDetailPanel(
          title: 'Registros de esta sesión',
          headerColor: _panelColor,
          bodyColor: _panelColor,
          nested: true,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppPalette.of(context).nestedSurfaceFill,
              borderRadius: BorderRadius.circular(10),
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

class ProspectHistoryCommentCard extends StatelessWidget {
  const ProspectHistoryCommentCard({super.key, required this.comment});
  final ProspectHistoryComment comment;
  static const _fieldColor = Color(0xFF9139A8);
  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/'
      '${value.month.toString().padLeft(2, '0')}/${value.year}';

  String _time(DateTime value) {
    final hour = value.hour > 12 ? value.hour - 12 : value.hour;
    final suffix = value.hour >= 12 ? 'pm' : 'am';
    return '${hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}$suffix';
  }

  Widget _resultBadge(ProspectContactResult result) {
    final (label, color) = switch (result) {
      ProspectContactResult.answered => ('Contestó', const Color(0xFF83F58F)),
      ProspectContactResult.unanswered => (
        'No Contestó',
        const Color(0xFFFF9CA2),
      ),
      ProspectContactResult.appointment => (
        'Cita programada',
        const Color(0xFF8EE9F5),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, color: AppColors.textDarkColor),
      ),
    );
  }

  Widget _commentCard(BuildContext context, ProspectHistoryComment comment) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 7),
        decoration: BoxDecoration(
          color: AppPalette.of(context).nestedSurfaceFill,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.prospectCallHighlight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    switch (comment.medium) {
                      'correo' => Iconsax.sms_copy,
                      'whatsapp' => Iconsax.whatsapp_copy,
                      'facebook' => Iconsax.facebook_copy,
                      'telefono' => Iconsax.call_calling_copy,
                      _ => Icons.message_outlined,
                    },
                    size: 15,
                    color: AppColors.textDarkColor,
                  ),
                ),
                ...comment.results.map(_resultBadge),
              ],
            ),
            const SizedBox(height: 7),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: _fieldColor,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                comment.comment,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${_date(comment.createdAt)}   ${_time(comment.createdAt)}',
              style: TextStyle(
                fontSize: 13,
                color: AppPalette.of(context).nestedSurfaceInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => _commentCard(context, comment);
}
