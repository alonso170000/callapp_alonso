import 'package:callerapp_frontend/presentation/widgets/prospects/prospect_discovery_form.dart';
import 'package:callerapp_frontend/repositories/prospects_repository.dart';
import 'package:callerapp_frontend/services/prospects_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingProspectsService extends ProspectsService {
  Map<String, dynamic>? fields;
  Map<String, dynamic>? discoveryData;
  final List<Map<String, dynamic>?> discoveryResponses = [];
  int discoveryCalls = 0;
  List<Map<String, dynamic>> lots = [
    {
      'id': 12,
      'numero_lote': 12,
      'dimensiones_m2': 120,
      'precio': 950000,
      'estatus': 'disponible',
      'desarrollo_nombre': 'Residencial Hada',
      'numero_etapa': 2,
      'tipo': 'Residencial',
      'estado': 'Quintana Roo',
      'municipio': 'Benito Juárez',
      'ubicacion': 'Cancún',
    },
  ];
  List<Map<String, dynamic>> developments = [
    {'id': 3, 'nombre': 'Residencial Hada', 'ubicacion': 'Cancún'},
  ];
  final lotsRequests = <int>[];
  List<Map<String, dynamic>> closers = [
    {'id': 4, 'nombre_completo': 'Cerradora Uno', 'rol': 'cerrador'},
    {'id': 8, 'nombre_completo': 'Cerrador Dos', 'rol': 'cerrador'},
  ];

  @override
  Future<Map<String, dynamic>?> discovery(int prospectId) async {
    final index = discoveryCalls++;
    if (index < discoveryResponses.length) return discoveryResponses[index];
    return discoveryData;
  }

  @override
  Future<List<Map<String, dynamic>>> availableDevelopments() async =>
      developments;

  @override
  Future<List<Map<String, dynamic>>> availableLots([int? developmentId]) async {
    expect(developmentId, isNotNull);
    lotsRequests.add(developmentId!);
    return lots;
  }

  @override
  Future<List<Map<String, dynamic>>> availableClosers() async => closers;

  @override
  Future<void> saveDiscoverySection(
    int prospectId,
    Map<String, dynamic> fields, {
    String? operationKey,
  }) async {
    expect(prospectId, 17);
    this.fields = fields;
  }
}

void main() {
  Widget buildSubject() => MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: ProspectDiscoveryForm(onSaved: (_) {}),
      ),
    ),
  );

  testWidgets('muestra los campos condicionales únicamente cuando aplican', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    expect(find.text('¿Qué conoce de la zona?'), findsNothing);
    expect(find.text('Otro factor *'), findsNothing);

    final knowsAreaToggle = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == '¿Usted conoce la zona?',
    );
    await tester.tap(knowsAreaToggle);
    await tester.pump();
    expect(find.text('¿Qué conoce de la zona?'), findsOneWidget);

    final otherChip = find.widgetWithText(FilterChip, 'Otro').first;
    await tester.ensureVisible(otherChip);
    await tester.tap(otherChip);
    await tester.pump();
    expect(find.text('Otro factor *'), findsOneWidget);

    await tester.tap(otherChip);
    await tester.pump();
    expect(find.text('Otro factor *'), findsNothing);
  });

  testWidgets('libera el campo de texto antes de abrir un desplegable', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    final knowsAreaToggle = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == '¿Usted conoce la zona?',
    );
    await tester.tap(knowsAreaToggle);
    await tester.pump();
    final textField = find.byType(TextField).first;
    await tester.tap(textField);
    await tester.pump();
    final editable = tester.widget<EditableText>(
      find.byType(EditableText).first,
    );
    expect(editable.focusNode.hasFocus, isTrue);

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pump();

    expect(editable.focusNode.hasFocus, isFalse);
  });

  testWidgets('ubicaciones y motivadores permiten selección múltiple', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    final quintanaRoo = find.widgetWithText(FilterChip, 'Quintana Roo');
    final yucatan = find.widgetWithText(FilterChip, 'Yucatán');
    await tester.tap(quintanaRoo);
    await tester.tap(yucatan);
    await tester.pump();

    expect(tester.widget<FilterChip>(quintanaRoo).selected, isTrue);
    expect(tester.widget<FilterChip>(yucatan).selected, isTrue);

    final plusvalia = find.widgetWithText(FilterChip, 'Plusvalía');
    final precio = find.widgetWithText(FilterChip, 'Precio');
    await tester.ensureVisible(plusvalia);
    await tester.tap(plusvalia);
    await tester.tap(precio);
    await tester.pump();

    expect(tester.widget<FilterChip>(plusvalia).selected, isTrue);
    expect(tester.widget<FilterChip>(precio).selected, isTrue);
  });

  testWidgets('impide guardar las secciones sin datos obligatorios', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.widgetWithText(FilledButton, 'GUARDAR').first);
    await tester.pump();

    expect(find.text('Seleccione un tipo de propiedad.'), findsOneWidget);
    expect(find.text('Seleccione al menos una ubicación.'), findsOneWidget);
    expect(find.text('Seleccione el objetivo de compra.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('guarda motivadores múltiples mediante el servicio', (
    tester,
  ) async {
    final service = _RecordingProspectsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectDiscoveryForm(
              prospectId: 17,
              prospectsService: service,
              repository: _CatalogRepository(service),
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final price = find.widgetWithText(FilterChip, 'Precio');
    final security = find.widgetWithText(FilterChip, 'Seguridad');
    final nearSea = find.widgetWithText(FilterChip, 'Cercanía al mar');
    await tester.ensureVisible(price);
    await tester.tap(price);
    await tester.tap(security);
    await tester.ensureVisible(nearSea);
    await tester.tap(nearSea);
    final save = find.widgetWithText(FilledButton, 'GUARDAR').at(2);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(service.fields, {
      'seccion': 'motivadores_compra',
      'motivo_compra': ['precio', 'seguridad', 'cercania_al_mar'],
      'otro_motivo_compra': null,
    });
  });

  testWidgets('carga un discovery guardado desde el CRM web', (tester) async {
    final service = _RecordingProspectsService()
      ..discoveryData = {
        'tipo_propiedad': 'casa',
        'ubicacion': ['Quintana Roo'],
        'motivo_propiedad': 'segunda residencia',
        'conoce_zona': 1,
        'notas_zona': 'Esta muy bien',
        'presupuesto': 10000,
        'forma_pago': 'credito_empresa',
        'tiempo_inversion': '2 años en adelante',
        'motivo_compra': [
          'Seguridad',
          'certeza juridica',
          'plusvalia',
          'precio',
          'ubicacion',
          'amenidades',
          'cercanía al mar',
          'exclusividad',
          'cuidado del medio ambiente',
          'retorno de inversion',
          'otro',
        ],
        'otro_motivo_compra': 'familia',
        'ha_comprado_inmuebles': 1,
        'donde_comprado': 'Chiapas',
        'experiencia_previa': 'regular',
        'detalles_experiencia': 'Habia mucho chiapaneco',
        'acepta_promociones': 1,
        'participantes_decision': ['otro'],
        'participantes_otro': 'vecina',
        'notas_adicionales': null,
      };
    await tester.pumpWidget(_buildDiscovery(service));
    await tester.pumpAndSettle();

    for (final label in [
      'Cercanía al mar',
      'Cuidado del medio ambiente',
      'Certeza jurídica',
      'Retorno de inversión',
      'Seguridad',
      'Plusvalía',
      'Precio',
      'Ubicación',
      'Amenidades',
      'Exclusividad',
      'Otro',
    ]) {
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, label).first)
            .selected,
        isTrue,
      );
    }
    final purpose = tester.widget<DropdownButtonFormField<String>>(
      find.byKey(const ValueKey('¿Para qué fin? *-Segunda residencia')),
    );
    expect(purpose.initialValue, 'Segunda residencia');
  });

  testWidgets('carga los códigos históricos guardados desde la app', (
    tester,
  ) async {
    final service = _RecordingProspectsService()
      ..discoveryData = {
        'motivo_compra': [
          'plusvalia',
          'cercania_al_mar',
          'medio_ambiente',
          'certeza_juridica',
          'retorno_inversion',
          'otro',
        ],
      };
    await tester.pumpWidget(_buildDiscovery(service));
    await tester.pumpAndSettle();

    for (final label in [
      'Plusvalía',
      'Cercanía al mar',
      'Cuidado del medio ambiente',
      'Certeza jurídica',
      'Retorno de inversión',
      'Otro',
    ]) {
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, label).first)
            .selected,
        isTrue,
      );
    }
  });

  testWidgets('reload vuelve a leer el discovery', (tester) async {
    final key = GlobalKey();
    final service = _RecordingProspectsService()
      ..discoveryResponses.addAll([
        {'notas_adicionales': 'Valor anterior'},
        {'notas_adicionales': 'Valor remoto'},
      ]);
    await tester.pumpWidget(_buildDiscovery(service, key: key));
    await tester.pumpAndSettle();
    expect(find.text('Valor anterior'), findsOneWidget);

    await (key.currentState as dynamic).reload();
    await tester.pumpAndSettle();

    expect(find.text('Valor remoto'), findsOneWidget);
    expect(service.discoveryCalls, 2);
  });

  testWidgets('reload no pisa cambios sin guardar', (tester) async {
    final key = GlobalKey();
    final service = _RecordingProspectsService()
      ..discoveryResponses.addAll([
        {'notas_adicionales': 'Valor anterior'},
        {'notas_adicionales': 'Valor remoto'},
      ]);
    await tester.pumpWidget(_buildDiscovery(service, key: key));
    await tester.pumpAndSettle();
    final notes = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.controller?.text == 'Valor anterior',
    );
    await tester.ensureVisible(notes);
    await tester.enterText(notes, 'Texto sin guardar');

    await (key.currentState as dynamic).reload();
    await tester.pumpAndSettle();

    expect(find.text('Texto sin guardar'), findsOneWidget);
    expect(service.discoveryCalls, 1);
  });

  for (final investmentCase in <(String, String?)>[
    ('6 meses', '6 meses'),
    ('2 años en adelante', '2 años en adelante'),
    ('Sin tiempo estimado', null),
  ]) {
    testWidgets(
      'capacidad de pago envía ${investmentCase.$2 ?? 'tiempo nulo'}',
      (tester) async {
        final service = _RecordingProspectsService();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ProspectDiscoveryForm(
                  prospectId: 17,
                  prospectsService: service,
                  repository: _CatalogRepository(service),
                  onSaved: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '1500000');
        final paymentDropdown = find.byKey(
          const ValueKey('¿Forma de pago preferida? *-null'),
        );
        await tester.ensureVisible(paymentDropdown);
        await tester.tap(paymentDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Contado').last);
        await tester.pumpAndSettle();

        if (investmentCase.$2 != null) {
          final investmentDropdown = find.byKey(
            const ValueKey('¿Tiempo estimado para utilizar su inversión?-null'),
          );
          await tester.ensureVisible(investmentDropdown);
          await tester.tap(investmentDropdown);
          await tester.pumpAndSettle();
          await tester.tap(find.text(investmentCase.$1).last);
          await tester.pumpAndSettle();
        }

        final save = find.widgetWithText(FilledButton, 'GUARDAR').at(1);
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();

        expect(service.fields, {
          'seccion': 'capacidad_pago',
          'presupuesto': 1500000.0,
          'forma_pago': 'contado',
          'tiempo_inversion': investmentCase.$2,
        });
      },
    );
  }

  testWidgets('experiencia previa oculta los detalles cuando no ha comprado', (
    tester,
  ) async {
    final service = _RecordingProspectsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectDiscoveryForm(
              prospectId: 17,
              prospectsService: service,
              repository: _CatalogRepository(service),
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('¿Dónde?'), findsNothing);
    expect(find.text('¿Qué experiencia tuvo? *'), findsNothing);
    expect(find.text('¿Por qué?'), findsNothing);

    final boughtBefore = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == '¿Ha comprado inmuebles antes?',
    );
    await tester.ensureVisible(boughtBefore);
    await tester.tap(boughtBefore);
    await tester.pump();
    expect(find.text('¿Dónde?'), findsOneWidget);
    expect(find.text('¿Qué experiencia tuvo? *'), findsOneWidget);
    expect(find.text('¿Por qué?'), findsNothing);

    final save = find.widgetWithText(FilledButton, 'GUARDAR').at(3);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Seleccione la experiencia que tuvo.'), findsOneWidget);
    expect(service.fields, isNull);
  });

  testWidgets('proceso pide lote solo si hay interés y muestra sus datos', (
    tester,
  ) async {
    final service = _RecordingProspectsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectDiscoveryForm(
              prospectId: 17,
              prospectsService: service,
              repository: _CatalogRepository(service),
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final developmentDropdown = tester
        .widgetList<DropdownButtonFormField<int>>(
          find.byType(DropdownButtonFormField<int>),
        )
        .firstWhere((widget) => widget.initialValue == 3);
    expect(developmentDropdown.onChanged, isNull);
    expect(service.lotsRequests, contains(3));

    expect(find.text('Seleccionar lote *'), findsNothing);
    expect(find.text('M² (Tamaño)'), findsNothing);
    expect(find.text('Precio web'), findsNothing);

    final specificLot = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == '¿Tiene interés en un lote específico?',
    );
    await tester.ensureVisible(specificLot);
    await tester.tap(specificLot);
    await tester.pumpAndSettle();

    expect(find.text('Seleccionar lote *'), findsOneWidget);
    expect(find.text('Seleccione un lote'), findsOneWidget);

    final lotDropdown = find.byType(DropdownButtonFormField<int>).last;
    await tester.ensureVisible(lotDropdown);
    await tester.tap(lotDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lote 12').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Desarrollo'), findsWidgets);
    expect(find.text('Residencial Hada'), findsWidgets);
    expect(find.text('Dimensiones'), findsOneWidget);
    expect(find.text('120 m²'), findsOneWidget);
    expect(find.text('Etapa 2'), findsWidgets);
    expect(find.text('Tipo de lote'), findsOneWidget);
    expect(find.text('Residencial'), findsOneWidget);
    expect(find.text(r'$ 950,000.00'), findsOneWidget);
    expect(find.text('Quintana Roo'), findsWidgets);
    expect(find.text('Benito Juárez'), findsOneWidget);
    expect(find.text('Cancún'), findsWidgets);
  });

  testWidgets('proceso guarda participantes múltiples y el lote elegido', (
    tester,
  ) async {
    final service = _RecordingProspectsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectDiscoveryForm(
              prospectId: 17,
              prospectsService: service,
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final couple = find.widgetWithText(FilterChip, 'Pareja');
    final advisor = find.widgetWithText(FilterChip, 'Asesor');
    await tester.ensureVisible(couple);
    await tester.tap(couple);
    await tester.tap(advisor);
    await tester.pump();

    expect(tester.widget<FilterChip>(couple).selected, isTrue);
    expect(tester.widget<FilterChip>(advisor).selected, isTrue);

    final other = find.widgetWithText(FilterChip, 'Otro').last;
    await tester.tap(other);
    await tester.pump();
    expect(find.text('Especificar *'), findsOneWidget);

    final save = find.widgetWithText(FilledButton, 'GUARDAR').at(4);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Especifique quién más interviene.'), findsOneWidget);
    expect(service.fields, isNull);
  });

  testWidgets('asignación muestra cerradores reales y guarda su id', (
    tester,
  ) async {
    final service = _RecordingProspectsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProspectDiscoveryForm(
              prospectId: 17,
              prospectsService: service,
              onSaved: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nombre del cerrador'), findsNothing);
    final toggle = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == '¿Enviar a cerrador?',
    );
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('Nombre del cerrador'), findsOneWidget);
    expect(find.text('Seleccionar cerrador'), findsOneWidget);

    final save = find.widgetWithText(FilledButton, 'GUARDAR').last;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Seleccione un cerrador.'), findsOneWidget);
    expect(service.fields, isNull);

    final dropdown = find.byType(DropdownButtonFormField<int>).last;
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrador Dos').last);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(service.fields, {
      'seccion': 'asignacion_cerrador',
      'cerrador_id': 8,
    });
  });
}

class _CatalogRepository extends ProspectsRepository {
  _CatalogRepository(this.service) : super(service: service);

  final _RecordingProspectsService service;

  @override
  Future<Map<String, dynamic>?> loadDiscovery(int prospectId) =>
      service.discovery(prospectId);

  @override
  Future<List<Map<String, dynamic>>> loadDevelopments() =>
      service.availableDevelopments();

  @override
  Future<List<Map<String, dynamic>>> loadLots(int developmentId) =>
      service.availableLots(developmentId);
}

Widget _buildDiscovery(_RecordingProspectsService service, {Key? key}) =>
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProspectDiscoveryForm(
            key: key,
            prospectId: 17,
            prospectsService: service,
            repository: _CatalogRepository(service),
            onSaved: (_) {},
          ),
        ),
      ),
    );
