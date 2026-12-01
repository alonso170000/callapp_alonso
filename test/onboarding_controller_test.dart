import 'package:callerapp_frontend/data/local/onboarding_store.dart';
import 'package:callerapp_frontend/services/onboarding_controller.dart';
import 'package:callerapp_frontend/services/permissions_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStore extends OnboardingStore {
  _FakeStore({this.completed = false});

  bool completed;
  bool failing = false;

  @override
  Future<bool> isCompleted() async {
    if (failing) throw Exception('base local no disponible');
    return completed;
  }

  @override
  Future<void> markCompleted() async {
    completed = true;
  }
}

class _FakePermissionsService extends PermissionsService {
  _FakePermissionsService({this.snapshot = PermissionSnapshot.unrestricted})
    : super(isAndroid: true);

  PermissionSnapshot snapshot;
  PermissionsException? failure;

  @override
  Future<PermissionSnapshot> status() async {
    final error = failure;
    if (error != null) throw error;
    return snapshot;
  }
}

void main() {
  test(
    'muestra el onboarding cuando el dispositivo no lo ha completado',
    () async {
      final store = _FakeStore();
      final permissions = _FakePermissionsService();
      final controller = OnboardingController(
        store: store,
        permissions: permissions,
        isAndroid: true,
      );

      await controller.load();

      expect(controller.completed, isFalse);
    },
  );

  test(
    'omite el onboarding si ya se completó y los permisos están concedidos',
    () async {
      final store = _FakeStore(completed: true);
      final permissions = _FakePermissionsService();
      final controller = OnboardingController(
        store: store,
        permissions: permissions,
        isAndroid: true,
      );

      await controller.load();

      expect(controller.completed, isTrue);
    },
  );

  test('vuelve a mostrar el onboarding si falta algún permiso', () async {
    final store = _FakeStore(completed: true);
    final permissions = _FakePermissionsService(
      snapshot: const PermissionSnapshot(
        notifications: true,
        exactAlarms: false,
        callLog: true,
        phoneState: true,
      ),
    );
    final controller = OnboardingController(
      store: store,
      permissions: permissions,
      isAndroid: true,
    );

    await controller.load();

    expect(controller.completed, isFalse);
  });

  test(
    'vuelve a mostrar el onboarding si no puede leer el estado local',
    () async {
      final store = _FakeStore(completed: true)..failing = true;
      final controller = OnboardingController(
        store: store,
        permissions: _FakePermissionsService(),
        isAndroid: true,
      );

      await controller.load();

      expect(controller.completed, isFalse);
    },
  );

  test(
    'vuelve a mostrar el onboarding si no puede consultar los permisos',
    () async {
      final store = _FakeStore(completed: true);
      final permissions = _FakePermissionsService()
        ..failure = const PermissionsException('sin canal');
      final controller = OnboardingController(
        store: store,
        permissions: permissions,
        isAndroid: true,
      );

      await controller.load();

      expect(controller.completed, isFalse);
    },
  );

  test('completar persiste el estado y desbloquea la app', () async {
    final store = _FakeStore();
    final controller = OnboardingController(
      store: store,
      permissions: _FakePermissionsService(),
      isAndroid: true,
    );

    await controller.load();
    expect(controller.completed, isFalse);

    await controller.complete();

    expect(controller.completed, isTrue);
    expect(await store.isCompleted(), isTrue);
  });

  test('fuera de Android el onboarding nunca bloquea', () async {
    final controller = OnboardingController(
      store: _FakeStore(),
      permissions: _FakePermissionsService(),
      isAndroid: false,
    );

    await controller.load();

    expect(controller.completed, isTrue);
  });
}
