import 'dart:async';

import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/models/agenda_models.dart';
import 'package:callerapp_frontend/presentation/models/prospect_history_models.dart';
import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_follow_up_form.dart';
import 'package:callerapp_frontend/resources/styles/app_palette.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/prospect_detail_screen.dart';
import 'package:callerapp_frontend/services/phone_call_service.dart';
import 'package:callerapp_frontend/services/call_log_service.dart';
import 'package:callerapp_frontend/services/call_session_controller.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingProspectsService extends ProspectsService {
  _RecordingProspectsService({this.history = const []});

  final List<ProspectHistoryComment> history;
  int? prospectId;
  Map<String, dynamic>? fields;

  @override
  Future<void> createFollowUp(
    int prospectId,
    Map<String, dynamic> fields, {
    String? operationKey,
  }) async {
    this.prospectId = prospectId;
    this.fields = fields;
  }

  @override
  Future<List<ProspectHistoryComment>> contactHistory(int id) async => history;
}

class _UnverifiableCallLogService extends CallLogService {
  @override
  Future<CallLogMatch?> latestFor(String phone, DateTime startedAt) async =>
      null;

  @override
  Future<bool?> isCallActive() async => null;
}

void main() {
  const prospect = ProspectRecord(
    id: 17,
    name: 'Ana real',
    phone: '9981234567',
    email: '',
    status: 'Nuevo',
    temperature: 'Caliente',
    avatarColor: Colors.teal,
    statusColor: Colors.orange,
  );

  testWidgets('inicia con el estatus actual y no ofrece estatus anteriores', (
    tester,
  ) async {
    const contactedProspect = ProspectRecord(
      id: 18,
      name: 'Prospecto validado',
      phone: '9981234567',
      email: '',
      status: 'Validado',
      temperature: 'Caliente',
      avatarColor: Colors.teal,
      statusColor: Colors.orange,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: contactedProspect,
              prospectsService: _RecordingProspectsService(),
              loadActivities: () async => [],
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final statusField = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>).first,
    );
    expect(statusField.initialValue, 'Contactado y validado');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    expect(find.text('Nuevo'), findsNothing);
    expect(find.text('Contactado y validado'), findsWidgets);
  });

  testWidgets('permite volver a un estatus posterior mientras no se guarde', (
    tester,
  ) async {
    const contactedProspect = ProspectRecord(
      id: 18,
      name: 'Prospecto validado',
      phone: '9981234567',
      email: '',
      status: 'Validado',
      temperature: 'Caliente',
      avatarColor: Colors.teal,
      statusColor: Colors.orange,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: contactedProspect,
              prospectsService: _RecordingProspectsService(),
              loadActivities: () async => [],
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final statusDropdown = find.byType(DropdownButtonFormField<String>).first;
    await tester.tap(statusDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cotización').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    expect(find.text('Nuevo'), findsNothing);
    expect(find.text('Contactado y validado'), findsWidgets);
    expect(find.text('Seguimiento'), findsWidgets);
    await tester.tap(find.text('Seguimiento').last);
    await tester.pumpAndSettle();

    final updatedStatus = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>).first,
    );
    expect(updatedStatus.initialValue, 'Seguimiento');
  });

  testWidgets('ajusta el selector cuando el estatus remoto avanza', (
    tester,
  ) async {
    var current = prospect;
    late StateSetter updateHost;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              updateHost = setState;
              return SingleChildScrollView(
                child: ProspectFollowUpForm(
                  prospect: current,
                  prospectsService: _RecordingProspectsService(),
                  loadActivities: () async => [],
                  onSaved: (_) {},
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    updateHost(() => current = prospect.copyWith(status: 'Seguimiento'));
    await tester.pump();

    final statusField = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>).first,
    );
    expect(statusField.initialValue, 'Seguimiento');
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelar conserva el medio de la actividad de llamada', (
    tester,
  ) async {
    final followUp = AgendaActivity(
      id: 8,
      prospectId: 17,
      type: 'seguimiento',
      medium: 'llamada',
      title: 'SEGUIMIENTO',
      prospect: prospect.name,
      description: 'Realizar llamada',
      date: DateTime(2026, 11, 20, 10),
      status: AgendaStatus.pending,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: prospect,
              sourceActivity: followUp,
              telephoneCallCompleted: true,
              loadActivities: () async => [followUp],
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cancel = find.widgetWithText(FilledButton, 'CANCELAR');
    await tester.ensureVisible(cancel);
    await tester.tap(cancel);
    await tester.pump();

    final method = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    expect(method.initialValue, 'Llamada telefónica');
    expect(method.onChanged, isNull);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'Programs a locked follow-up activity, summarizes it and saves both at $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final service = _RecordingProspectsService();
        var saved = 0;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ProspectFollowUpForm(
                  prospect: prospect,
                  prospectsService: service,
                  telephoneCallCompleted: true,
                  loadActivities: () async => [],
                  onSaved: (_) => saved++,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Llamada telefónica'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('no tiene una actividad pendiente'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('follow-up-activity-form')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('acknowledge-follow-up-completion')),
          findsNothing,
        );
        expect(find.text('Seguimiento'), findsWidgets);
        expect(find.text(prospect.name), findsWidgets);
        expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
        expect(find.text('Seleccionar fecha'), findsNothing);
        expect(find.text('Seleccionar hora'), findsNothing);
        final statusDropdown = find
            .byType(DropdownButtonFormField<String>)
            .first;
        await tester.ensureVisible(statusDropdown);
        await tester.tap(statusDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Contactado y validado').last);
        await tester.pumpAndSettle();
        final activityForm = find.byKey(
          const ValueKey('follow-up-activity-form'),
        );
        final completionNotice = find.byKey(
          const ValueKey('follow-up-completion-notice'),
        );
        expect(
          tester.getTopLeft(completionNotice).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(activityForm).dy),
        );

        await tester.enterText(
          find.byKey(const ValueKey('follow-up-activity-description')),
          'Confirmar propuesta',
        );
        await tester.enterText(
          find.byKey(const ValueKey('follow-up-notes')),
          'Se realizó el contacto con el prospecto.',
        );
        final saveActivity = find.byKey(
          const ValueKey('save-follow-up-activity'),
        );
        await tester.ensureVisible(saveActivity);
        await tester.tap(saveActivity);
        await tester.pump();
        expect(
          find.byKey(const ValueKey('follow-up-activity-summary')),
          findsOneWidget,
        );
        expect(find.text('Confirmar propuesta'), findsOneWidget);

        final editActivity = find.byKey(
          const ValueKey('edit-follow-up-activity'),
        );
        tester.widget<TextButton>(editActivity).onPressed!();
        await tester.pump();
        expect(
          find.byKey(const ValueKey('follow-up-activity-form')),
          findsOneWidget,
        );
        await tester.ensureVisible(saveActivity);
        await tester.tap(saveActivity);
        await tester.pump();

        final saveFollowUp = find.widgetWithText(FilledButton, 'GUARDAR').last;
        await tester.ensureVisible(saveFollowUp);
        await tester.tap(saveFollowUp);
        await tester.pumpAndSettle();
        expect(saved, 1);
        expect(service.prospectId, 17);
        expect(service.fields?['estatus'], 'Contactado y validado');
        expect(service.fields?['actividad'], isA<Map<String, dynamic>>());
        expect(service.fields?['actividad']['tipo'], 'seguimiento');
        expect(service.fields?['actividad']['prospecto_id'], 17);
        expect(service.fields?['actividad']['medio'], 'llamada');
        expect(
          service.fields?['actividad']['descripcion'],
          'Confirmar propuesta',
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Active call is non-blocking and locks follow-up saving', (
    tester,
  ) async {
    Uri? dialedUri;
    final controller = CallSessionController(
      callLog: _UnverifiableCallLogService(),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ProspectDetailScreen(
          prospect: prospect,
          callSession: controller,
          loadActivities: () async => [],
          phoneCallService: PhoneCallService(
            canLaunch: (_) async => true,
            launch: (uri) async {
              dialedUri = uri;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Llamar'));
    await tester.pumpAndSettle();
    expect(find.text('Antes de marcar'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'MARCAR'));
    await tester.pumpAndSettle();
    expect(dialedUri, Uri(scheme: 'tel', path: '9981234567'));
    // Al volver del marcador se verifica la llamada. En el entorno de pruebas
    // no hay canal nativo, así que se conserva la sesión como no verificable.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(controller.activeCall, isNotNull);
    expect(controller.activeCall!.verified, isTrue);
    expect(
      find.text(
        'Registra el resultado de la llamada antes de guardar el seguimiento.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await controller.cancel();
  });

  testWidgets(
    'Agenda source locks its medium, confirms completion and preserves a visit',
    (tester) async {
      final now = DateTime.now().add(const Duration(days: 1));
      final followUp = AgendaActivity(
        id: 9,
        prospectId: 17,
        type: 'seguimiento',
        medium: 'whatsapp',
        title: 'SEGUIMIENTO',
        prospect: prospect.name,
        description: 'Contactar por WhatsApp',
        date: now,
        status: AgendaStatus.pending,
      );
      final visit = AgendaActivity(
        id: 10,
        prospectId: 17,
        type: 'visita presencial',
        title: 'VISITA PRESENCIAL',
        prospect: prospect.name,
        description: 'Visitar el lote',
        date: now.add(const Duration(hours: 2)),
        status: AgendaStatus.pending,
      );
      final service = _RecordingProspectsService();
      AgendaActivity? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProspectFollowUpForm(
                prospect: prospect,
                prospectsService: service,
                sourceActivity: followUp,
                telephoneCallCompleted: true,
                loadActivities: () async => [followUp, visit],
                onOpenActivity: (activity) => opened = activity,
                onSaved: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Al guardar se completar'), findsOneWidget);
      final method = tester.widget<DropdownButtonFormField<String>>(
        find.byType(DropdownButtonFormField<String>).at(1),
      );
      expect(method.initialValue, 'WhatsApp');
      expect(method.onChanged, isNull);
      await tester.tap(
        find.bySemanticsLabel('¿Programar siguiente contacto?').last,
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('follow-up-activity-form')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.bySemanticsLabel('¿Programar siguiente contacto?').last,
      );
      await tester.pump();
      final other = find.byKey(const ValueKey('other-active-activity-10'));
      await tester.ensureVisible(other);
      await tester.tap(other);
      expect(opened?.id, 10);
      final detail = find.byKey(
        const ValueKey('open-follow-up-completion-activity'),
      );
      await tester.ensureVisible(detail);
      await tester.tap(detail);
      expect(opened?.id, 9);
      final acknowledge = find.byKey(
        const ValueKey('acknowledge-follow-up-completion'),
      );
      await tester.ensureVisible(acknowledge);
      await tester.tap(acknowledge);
      await tester.enterText(
        find.byKey(const ValueKey('follow-up-notes')),
        'Se confirmó la propuesta durante la llamada.',
      );
      final save = find.widgetWithText(FilledButton, 'GUARDAR').last;
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(service.fields?['actividad_origen_id'], 9);
      expect(service.fields?['medio'], 'whatsapp');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Agenda follow-up disables save and requests a call before registering',
    (tester) async {
      final followUp = AgendaActivity(
        id: 19,
        prospectId: 17,
        type: 'seguimiento',
        medium: 'telefono',
        title: 'SEGUIMIENTO',
        prospect: prospect.name,
        description: 'Realizar llamada',
        date: DateTime.now().add(const Duration(hours: 1)),
        status: AgendaStatus.pending,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProspectFollowUpForm(
                prospect: prospect,
                sourceActivity: followUp,
                loadActivities: () async => [followUp],
                onSaved: (_) => fail('Must remain blocked before the call'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final save = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'GUARDAR').last,
      );
      expect(save.onPressed, isNull);
      final saveArea = find.byKey(const ValueKey('follow-up-save-area'));
      await tester.ensureVisible(saveArea);
      await tester.tap(saveArea);
      await tester.pump();
      expect(find.text('Primero debes realizar una llamada.'), findsOneWidget);
    },
  );

  testWidgets('Manual phone follow-up also requires completing the call', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: prospect,
              loadActivities: () async => [],
              onSaved: (_) => fail('Debe permanecer bloqueado'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'GUARDAR').last,
    );
    expect(save.onPressed, isNull);
    final saveArea = find.byKey(const ValueKey('follow-up-save-area'));
    await tester.ensureVisible(saveArea);
    await tester.tap(saveArea);
    await tester.pump();
    expect(find.text('Primero debes realizar una llamada.'), findsOneWidget);
  });

  testWidgets('seguimiento de llamada descubierto también bloquea guardar', (
    tester,
  ) async {
    final followUp = AgendaActivity(
      id: 21,
      prospectId: 17,
      type: 'seguimiento',
      medium: 'llamada',
      title: 'SEGUIMIENTO',
      prospect: prospect.name,
      description: 'Realizar llamada',
      date: DateTime(2026, 11, 4, 10),
      status: AgendaStatus.pending,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: prospect,
              loadActivities: () async => [followUp],
              onSaved: (_) => fail('Debe permanecer bloqueado'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'GUARDAR').last,
    );
    expect(save.onPressed, isNull);
    final saveArea = find.byKey(const ValueKey('follow-up-save-area'));
    await tester.ensureVisible(saveArea);
    await tester.tap(saveArea);
    await tester.pump();
    expect(find.text('Primero debes realizar una llamada.'), findsOneWidget);
  });

  testWidgets(
    'Agenda follow-up through WhatsApp saves without requiring a call',
    (tester) async {
      final followUp = AgendaActivity(
        id: 20,
        prospectId: 17,
        type: 'seguimiento',
        medium: 'whatsapp',
        title: 'SEGUIMIENTO',
        prospect: prospect.name,
        description: 'Enviar información por WhatsApp',
        date: DateTime(2026, 11, 4, 10),
        status: AgendaStatus.pending,
      );
      final service = _RecordingProspectsService();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProspectFollowUpForm(
                prospect: prospect,
                prospectsService: service,
                sourceActivity: followUp,
                loadActivities: () async => [followUp],
                onSaved: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final acknowledge = find.byKey(
        const ValueKey('acknowledge-follow-up-completion'),
      );
      await tester.ensureVisible(acknowledge);
      await tester.tap(acknowledge);
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('follow-up-notes')),
        'Se envió la información solicitada por WhatsApp.',
      );

      final save = find.widgetWithText(FilledButton, 'GUARDAR').last;
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(find.text('Primero debes realizar una llamada.'), findsNothing);
      expect(service.fields?['actividad_origen_id'], 20);
      expect(service.fields?['medio'], 'whatsapp');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Call completion preserves the follow-up draft', (tester) async {
    var completed = false;
    late StateSetter updateHost;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              updateHost = setState;
              return SingleChildScrollView(
                child: ProspectFollowUpForm(
                  prospect: prospect,
                  prospectsService: _RecordingProspectsService(),
                  telephoneCallCompleted: completed,
                  loadActivities: () async => [],
                  onSaved: (_) {},
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('follow-up-notes')),
      'El prospecto pidió revisar la cotización mañana.',
    );
    updateHost(() => completed = true);
    await tester.pump();

    expect(
      find.text('El prospecto pidió revisar la cotización mañana.'),
      findsOneWidget,
    );
    expect(find.text('Llamada telefónica'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'sincroniza el éxito del contacto con el resultado de la llamada',
    (tester) async {
      var success = false;
      var revision = 0;
      late StateSetter updateHost;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                updateHost = setState;
                return SingleChildScrollView(
                  child: ProspectFollowUpForm(
                    prospect: prospect,
                    prospectsService: _RecordingProspectsService(),
                    telephoneCallCompleted: true,
                    initialContactSuccess: success,
                    callResultRevision: revision,
                    loadActivities: () async => [],
                    onSaved: (_) {},
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Semantics successToggle() => tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == '¿Hubo éxito en el contacto?',
        ),
      );

      expect(successToggle().properties.toggled, isFalse);
      expect(successToggle().properties.enabled, isFalse);

      updateHost(() {
        success = true;
        revision++;
      });
      await tester.pump();
      expect(successToggle().properties.toggled, isTrue);
      expect(successToggle().properties.enabled, isFalse);
      await tester.tap(
        find.bySemanticsLabel('¿Hubo éxito en el contacto?').last,
      );
      await tester.pump();
      expect(successToggle().properties.toggled, isTrue);

      updateHost(() {
        success = false;
        revision++;
      });
      await tester.pump();
      expect(successToggle().properties.toggled, isFalse);
      expect(successToggle().properties.enabled, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Empty interaction notes require confirmation before saving', (
    tester,
  ) async {
    final service = _RecordingProspectsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: prospect,
              prospectsService: service,
              telephoneCallCompleted: true,
              loadActivities: () async => [],
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.bySemanticsLabel('¿Programar siguiente contacto?').last,
    );
    await tester.pump();
    final save = find.widgetWithText(FilledButton, 'GUARDAR').last;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Notas de interaccion esta vacio ¿desea guardar el seguimiento?',
      ),
      findsOneWidget,
    );
    expect(service.fields, isNull);
    await tester.tap(find.widgetWithText(TextButton, 'CANCELAR'));
    await tester.pumpAndSettle();
    expect(service.fields, isNull);

    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'GUARDAR').last);
    await tester.pumpAndSettle();
    expect(service.fields, isNotNull);
  });

  testWidgets('Completed follow-up keeps the original form style read-only', (
    tester,
  ) async {
    final completed = AgendaActivity(
      id: 24,
      prospectId: 17,
      type: 'seguimiento',
      medium: 'whatsapp',
      title: 'SEGUIMIENTO',
      prospect: prospect.name,
      description: 'Confirmar propuesta',
      date: DateTime(2026, 10, 20, 10),
      status: AgendaStatus.completed,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: prospect,
              prospectsService: _RecordingProspectsService(),
              sourceActivity: completed,
              readOnly: true,
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Acerca del seguimiento'), findsOneWidget);
    expect(find.text('GUARDAR'), findsNothing);
    expect(find.text('CANCELAR'), findsNothing);
    final status = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>).first,
    );
    expect(status.onChanged, isNull);
    expect(
      tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(DropdownButtonFormField<String>).first,
              matching: find.text('Nuevo'),
            ),
          )
          .any(
            (text) => text.style?.color == AppPalette.light.nestedSurfaceInk,
          ),
      isTrue,
    );
  });

  testWidgets(
    'Completed phone follow-up accepts telefono and shows the recorded medium',
    (tester) async {
      final completed = AgendaActivity(
        id: 25,
        prospectId: 17,
        type: 'seguimiento',
        medium: 'telefono',
        title: 'SEGUIMIENTO',
        prospect: prospect.name,
        description: 'Realizar llamada',
        date: DateTime(2026, 10, 20, 10),
        status: AgendaStatus.completed,
      );
      final service = _RecordingProspectsService(
        history: [
          ProspectHistoryComment(
            activityId: 25,
            medium: 'whatsapp',
            comment: 'Se respondió por WhatsApp.',
            createdAt: DateTime(2026, 10, 20, 10),
            results: const [ProspectContactResult.answered],
          ),
        ],
      );
      final activities = Completer<List<AgendaActivity>>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProspectFollowUpForm(
                prospect: prospect,
                prospectsService: service,
                sourceActivity: completed,
                readOnly: true,
                loadActivities: () => activities.future,
                onSaved: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      final scheduleToggle = find
          .bySemanticsLabel('¿Programar siguiente contacto?')
          .last;
      expect(
        tester.widget<Semantics>(scheduleToggle).properties.toggled,
        isFalse,
      );

      activities.complete([completed]);
      await tester.pumpAndSettle();

      final medium = tester.widget<DropdownButtonFormField<String>>(
        find.byType(DropdownButtonFormField<String>).at(1),
      );
      expect(medium.initialValue, 'WhatsApp');
      expect(medium.onChanged, isNull);
      expect(find.text('Se respondió por WhatsApp.'), findsOneWidget);
      expect(
        tester.widget<Semantics>(scheduleToggle).properties.toggled,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reports a pending follow-up discovered from My Prospects', (
    tester,
  ) async {
    final pending = AgendaActivity(
      id: 26,
      prospectId: 17,
      type: 'seguimiento',
      medium: 'whatsapp',
      title: 'SEGUIMIENTO',
      prospect: prospect.name,
      description: 'Enviar información',
      date: DateTime(2026, 11, 14, 10),
      status: AgendaStatus.pending,
    );
    AgendaActivity? reported;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectFollowUpForm(
              prospect: prospect,
              prospectsService: _RecordingProspectsService(),
              loadActivities: () async => [pending],
              onPendingActivityChanged: (activity) => reported = activity,
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(reported?.id, 26);
    expect(reported?.medium, 'whatsapp');
    expect(tester.takeException(), isNull);
  });
}
