import 'package:callerapp_frontend/presentation/widgets/app_press_bounce.dart';
import 'package:flutter/material.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:callerapp_frontend/presentation/models/prospect_history_models.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/resources/styles/app_spacing.dart';
import 'package:callerapp_frontend/resources/styles/app_typography.dart';
import 'package:callerapp_frontend/resources/colors/colors.dart';

import 'prospect_detail_widgets.dart';
import 'prospect_history.dart';

class ProspectCommentsPanel extends StatefulWidget {
  const ProspectCommentsPanel({
    super.key,
    required this.prospectId,
    this.loadComments,
    this.title,
    this.agendaStyle = false,
  });
  final int prospectId;
  final Future<List<ProspectHistoryComment>> Function()? loadComments;
  final String? title;
  final bool agendaStyle;
  @override
  State<ProspectCommentsPanel> createState() => ProspectCommentsPanelState();
}

class ProspectCommentsPanelState extends State<ProspectCommentsPanel> {
  Future<void> refresh() async {
    final comments = _load();
    setState(() {
      _comments = comments;
    });
    try {
      await comments;
    } catch (_) {
      /* FutureBuilder displays the error. */
    }
  }

  final _service = ProspectsService();
  late Future<List<ProspectHistoryComment>> _comments;
  Future<List<ProspectHistoryComment>> _load() =>
      widget.loadComments?.call() ?? _service.contactHistory(widget.prospectId);
  @override
  void initState() {
    super.initState();
    _comments = _load();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return ProspectDetailPanel(
      title: widget.title ?? 'Historial de contactos previos',
      headerColor: palette.panelBodyFill,
      bodyColor: palette.panelBodyFill,
      nested: true,
      initiallyExpanded: true,
      titleStyle: widget.agendaStyle
          ? AppTypography.title.copyWith(fontWeight: FontWeight.w400)
          : null,
      radius: widget.agendaStyle ? AppSpacing.radius12 : AppSpacing.radius16,
      headerPadding: widget.agendaStyle
          ? const EdgeInsets.all(AppSpacing.x2)
          : const EdgeInsets.symmetric(
              horizontal: AppSpacing.x3,
              vertical: AppSpacing.x3,
            ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.x2),
        decoration: BoxDecoration(
          color: palette.nestedSurfaceFill,
          borderRadius: BorderRadius.circular(AppSpacing.radius12),
        ),
        child: FutureBuilder<List<ProspectHistoryComment>>(
          future: _comments,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              );
            }
            if (snapshot.hasError) {
              return Column(
                children: [
                  Text(
                    snapshot.error is ProspectsException
                        ? (snapshot.error as ProspectsException).message
                        : 'No se pudo cargar el historial.',
                  ),
                  AppPressBounce(
                    child: TextButton(
                      onPressed: () => setState(() {
                        _comments = _load();
                      }),
                      child: const Text('Reintentar'),
                    ),
                  ),
                ],
              );
            }
            final comments = snapshot.data ?? [];
            if (comments.isEmpty) {
              return Text(
                'Sin comentarios registrados.',
                style: AppTypography.body.copyWith(
                  color: palette.nestedSurfaceInk,
                ),
              );
            }
            return Column(
              children: [
                for (final comment in comments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                    child: ProspectHistoryCommentCard(comment: comment),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
