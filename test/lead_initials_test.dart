import 'package:callerapp_frontend/presentation/models/lead_initials.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the first letter of up to two name words', () {
    expect(leadInitials('Ana'), 'A');
    expect(leadInitials('Ana María López'), 'AM');
    expect(leadInitials('  juan   perez '), 'JP');
    expect(leadInitials(''), '?');
    expect(leadInitials(null), '?');
    expect(leadInitials('Érica Núñez'), 'ÉN');
  });
}
