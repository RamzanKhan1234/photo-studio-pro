import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageResizeService {
  Future<File> resizeImage(File file, int newW, int newH) async {
    final bytes = await file.readAsBytes();

    final Uint8List result = await compute(_resizeIsolate, {
      'bytes': bytes,
      'w': newW,
      'h': newH,
    });

    final Directory dir = Directory(
      "/storage/emulated/0/Pictures/PhotoStudioPro",
    );

    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final String outPath =
        "${dir.path}/resized_${DateTime.now().millisecondsSinceEpoch}.jpg";

    final outFile = File(outPath);
    await outFile.writeAsBytes(result, flush: true);

    return outFile;
  }
}

// 🔥 BACKGROUND ISOLATE FUNCTION
Uint8List _resizeIsolate(Map<String, dynamic> data) {
  final Uint8List bytes = data['bytes'];
  final int w = data['w'];
  final int h = data['h'];

  final image = img.decodeImage(bytes);
  if (image == null) {
    throw Exception("Decode failed");
  }

  final resized = img.copyResize(image, width: w, height: h);
  return Uint8List.fromList(img.encodeJpg(resized, quality: 90));
}
