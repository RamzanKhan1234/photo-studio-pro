import 'dart:io';

import 'package:path_provider/path_provider.dart';

class StorageHelper {
  static Future<Directory> getPhotoStudioDir() async {
    Directory baseDir;

    if (Platform.isAndroid) {
      baseDir = Directory('/storage/emulated/0/Pictures');
    } else {
      baseDir = await getApplicationDocumentsDirectory();
    }

    final dir = Directory('${baseDir.path}/PhotoStudioPro');

    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    return dir;
  }
}
