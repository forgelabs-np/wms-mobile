import 'package:permission_handler/permission_handler.dart';

/// Thin wrapper around [permission_handler] for the permissions the app
/// needs (camera + location). Kept behind a class so screens can be tested
/// with a fake implementation.
class PermissionService {
  const PermissionService();

  Future<bool> isCameraGranted() => Permission.camera.isGranted;

  Future<bool> isLocationGranted() => Permission.location.isGranted;

  Future<bool> requestCamera() => Permission.camera.request().isGranted;

  Future<bool> requestLocation() => Permission.location.request().isGranted;

  Future<bool> openSettings() async {
    return openAppSettings();
  }
}
