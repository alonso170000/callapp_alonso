import 'package:callerapp_frontend/presentation/models/discovery_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normaliza motivadores del CRM web y códigos de la app', () {
    expect(DiscoveryCatalog.keyFactorLabel('Seguridad'), 'Seguridad');
    expect(DiscoveryCatalog.keyFactorLabel('seguridad'), 'Seguridad');
    expect(
      DiscoveryCatalog.keyFactorLabel('cercanía al mar'),
      'Cercanía al mar',
    );
    expect(
      DiscoveryCatalog.keyFactorLabel('cercania_al_mar'),
      'Cercanía al mar',
    );
    expect(
      DiscoveryCatalog.keyFactorLabel('cuidado del medio ambiente'),
      'Cuidado del medio ambiente',
    );
    expect(
      DiscoveryCatalog.keyFactorLabel('medio_ambiente'),
      'Cuidado del medio ambiente',
    );
    expect(
      DiscoveryCatalog.keyFactorLabel('certeza juridica'),
      'Certeza jurídica',
    );
    expect(
      DiscoveryCatalog.keyFactorLabel('certeza_juridica'),
      'Certeza jurídica',
    );
    expect(
      DiscoveryCatalog.keyFactorLabel('retorno de inversion'),
      'Retorno de inversión',
    );
    expect(
      DiscoveryCatalog.keyFactorLabel('retorno_inversion'),
      'Retorno de inversión',
    );
    expect(DiscoveryCatalog.keyFactorLabel('otro'), 'Otro');
  });

  test('normaliza fines, participantes y ubicaciones', () {
    expect(
      DiscoveryCatalog.purposeLabel('segunda residencia'),
      'Segunda residencia',
    );
    expect(DiscoveryCatalog.purposeLabel('Inversión'), 'Inversión');
    expect(DiscoveryCatalog.participantLabel('solo'), 'Solo decide él/ella');
    expect(
      DiscoveryCatalog.participantLabel('Solo decide él/ella'),
      'Solo decide él/ella',
    );
    expect(DiscoveryCatalog.locationLabel('quintana_roo'), 'Quintana Roo');
  });

  test('serializa códigos canónicos y conserva motivadores nuevos', () {
    expect(
      DiscoveryCatalog.keyFactorCode('Cercanía al mar'),
      'cercania_al_mar',
    );
    expect(DiscoveryCatalog.keyFactorCode('Factor Nuevo'), 'factor nuevo');
    expect(DiscoveryCatalog.participantCode('desconocido'), isNull);
  });
}
