import 'package:callerapp_frontend/presentation/models/prospect_models.dart';
import 'package:callerapp_frontend/presentation/screens/main_screens/prospect_detail_screen.dart';
import 'package:callerapp_frontend/repositories/prospects_repository.dart';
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

  testWidgets('pull actualiza encabezado, formulario y discovery', (
    tester,
  ) async {
    final repository = _RefreshRepository(
      updated: original.copyWith(
        name: 'Nombre remoto',
        phone: '9982222222',
        email: 'remoto@example.com',
      ),
    );
    await tester.pumpWidget(_subject(original, repository));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Registrar discovery'));
    await tester.tap(find.text('Registrar discovery'));
    await tester.pumpAndSettle();
    expect(find.text('Discovery anterior'), findsOneWidget);

    await _pullToRefresh(tester);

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
    expect(find.text('Discovery remoto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pull sin conexión avisa y conserva los datos visibles', (
    tester,
  ) async {
    final repository = _RefreshRepository(
      updated: original,
      error: const ProspectsException('Sin conexión'),
    );
    await tester.pumpWidget(_subject(original, repository));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Registrar discovery'));
    await tester.tap(find.text('Registrar discovery'));
    await tester.pumpAndSettle();

    await _pullToRefresh(tester);

    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.text('Nombre anterior'), findsWidgets);
    expect(find.text('Discovery anterior'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

Future<void> _pullToRefresh(WidgetTester tester) async {
  final scrollable = find.descendant(
    of: find.byType(RefreshIndicator),
    matching: find.byType(SingleChildScrollView),
  );
  await tester.fling(scrollable.first, const Offset(0, 10000), 10000);
  await tester.pumpAndSettle();
  await tester.drag(scrollable.first, const Offset(0, 500));
  await tester.pumpAndSettle();
}

class _RefreshRepository extends ProspectsRepository {
  _RefreshRepository({required this.updated, this.error});

  final ProspectRecord updated;
  final ProspectsException? error;
  bool refreshed = false;

  @override
  Future<ProspectRecord?> refreshById(int id) async {
    if (error case final error?) throw error;
    refreshed = true;
    return updated;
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
