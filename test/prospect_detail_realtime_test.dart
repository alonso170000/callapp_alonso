import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/prospect_detail_screen.dart';
import 'package:callerapp_frontend/repositories/prospects_repository.dart';
import 'package:callerapp_frontend/services/data_change_bus.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const original = ProspectRecord(
    id: 17,
    name: 'Nombre anterior',
    phone: '9981111111',
    email: 'anterior@example.com',
    status: 'Nuevo',
    temperature: 'Tibio',
    avatarColor: Colors.teal,
    statusColor: Colors.orange,
  );

  testWidgets('DataChangeBus actualiza el detalle abierto', (tester) async {
    final repository = _RealtimeRepository(
      updated: original.copyWith(name: 'Nombre remoto'),
    );
    await tester.pumpWidget(_subject(original, repository));
    await tester.pumpAndSettle();
    expect(find.text('Nombre anterior'), findsWidgets);

    DataChangeBus.instance.notify(prospects: true, agenda: false);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('Nombre remoto'), findsWidgets);
    final prospectChip = find.widgetWithText(FilterChip, 'Prospecto');
    await tester.ensureVisible(prospectChip);
    await tester.tap(prospectChip);
    await tester.pumpAndSettle();
    final nameField = tester.widget<TextFormField>(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextFormField &&
            widget.controller?.text == 'Nombre remoto',
      ),
    );
    expect(nameField.controller?.text, 'Nombre remoto');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets(
    'DataChangeBus conserva el discovery sin guardar y actualiza el encabezado',
    (tester) async {
      final repository = _RealtimeRepository(
        updated: original.copyWith(name: 'Nombre remoto'),
      );
      await tester.pumpWidget(_subject(original, repository));
      await tester.pumpAndSettle();
      final discoveryTitle = find.text('Registrar discovery');
      await tester.ensureVisible(discoveryTitle);
      await tester.tap(discoveryTitle);
      await tester.pumpAndSettle();
      final notes = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.controller?.text == 'Discovery anterior',
      );
      await tester.ensureVisible(notes);
      await tester.enterText(notes, 'Texto local sin guardar');

      DataChangeBus.instance.notify(prospects: true, agenda: false);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('Nombre remoto'), findsWidgets);
      expect(find.text('Texto local sin guardar'), findsOneWidget);
      expect(find.text('Discovery remoto'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    },
  );

  testWidgets('la actualización silenciosa no muestra errores de red', (
    tester,
  ) async {
    final repository = _RealtimeRepository(
      updated: original,
      error: const ProspectsException('Sin conexión'),
    );
    await tester.pumpWidget(_subject(original, repository));
    await tester.pumpAndSettle();

    DataChangeBus.instance.notify(prospects: true, agenda: false);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('Sin conexión'), findsNothing);
    expect(find.text('Nombre anterior'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}

Widget _subject(ProspectRecord prospect, ProspectsRepository repository) =>
    MaterialApp(
      home: ProspectDetailScreen(
        prospect: prospect,
        prospectsRepository: repository,
        loadActivities: () async => const [],
        showCallReminder: (_) async {},
      ),
    );

class _RealtimeRepository extends ProspectsRepository {
  _RealtimeRepository({required this.updated, this.error});

  final ProspectRecord updated;
  final ProspectsException? error;
  bool refreshed = false;

  @override
  Future<List<ProspectRecord>> refresh() async {
    if (error case final error?) throw error;
    refreshed = true;
    return [updated];
  }

  @override
  Future<ProspectRecord?> refreshById(int id) async {
    final prospects = await refresh();
    for (final prospect in prospects) {
      if (prospect.id == id) return prospect;
    }
    return null;
  }

  @override
  Future<Map<String, dynamic>?> loadDiscovery(int prospectId) async => {
    'notas_adicionales': refreshed ? 'Discovery remoto' : 'Discovery anterior',
  };

  @override
  Future<List<Map<String, dynamic>>> loadDevelopments() async => const [];

  @override
  Future<List<Map<String, dynamic>>> loadLots(int developmentId) async =>
      const [];

  @override
  void dispose() {}
}
