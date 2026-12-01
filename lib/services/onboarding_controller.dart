import 'package:callerapp_frontend/data/local/onboarding_store.dart';
import 'package:callerapp_frontend/services/permissions_service.dart';
import 'package:callerapp_frontend/services/platform_support.dart';
import 'package:flutter/foundation.dart';

class OnboardingController extends ChangeNotifier {
  OnboardingController({
    OnboardingStore? store,
    bool? isAndroid,
    PermissionsService? permissions,
  }) : _store = store ?? OnboardingStore(),
       _isAndroid = isAndroid ?? PlatformSupport.isAndroid,
       _permissions = permissions ?? PermissionsService.instance;

  static final instance = OnboardingController();

  final OnboardingStore _store;
  final bool _isAndroid;
  final PermissionsService _permissions;
  bool _completed = true;

  bool get completed => _completed;

  /// Lee el estado guardado del dispositivo.
  ///
  /// Solo Android muestra el onboarding. Cuando ya estaba completado se vuelve
  /// a mostrar si falta algún permiso requerido, para que las pantallas
  /// reaparezcan al reinstalar o al revocar accesos. Si no se puede leer el
  /// estado local se prefiere mostrar el flujo antes que omitirlo en silencio.
  Future<void> load() async {
    if (!_isAndroid) {
      _completed = true;
      notifyListeners();
      return;
    }
    _completed = await _resolveCompleted();
    notifyListeners();
  }

  Future<void> complete() async {
    _completed = true;
    notifyListeners();
    try {
      await _store.markCompleted();
    } catch (_) {
      // El onboarding nunca bloquea la aplicación por un fallo local.
    }
  }

  Future<bool> _resolveCompleted() async {
    try {
      if (!await _store.isCompleted()) return false;
    } catch (_) {
      return false;
    }
    return await _permissionsGranted();
  }

  Future<bool> _permissionsGranted() async {
    try {
      final snapshot = await _permissions.status();
      return snapshot.allGranted;
    } on PermissionsException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
