import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  static Future<bool> requestImagePermission() async {
    if (await Permission.photos.isGranted ||
        await Permission.storage.isGranted) {
      return true;
    }

    var status = await Permission.photos.request();

    if (status.isGranted) return true;

    var storage = await Permission.storage.request();
    if (storage.isGranted) return true;

    if (status.isPermanentlyDenied || storage.isPermanentlyDenied) {
      await openAppSettings();
    }

    return false;
  }

  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }

    return false;
  }
}
