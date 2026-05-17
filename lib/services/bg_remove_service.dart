import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_background_remover/image_background_remover.dart';

class BgRemoveService {
  Future<File> removeBackground(File file) async {
    // 🔥 File read is cheap – keep simple
    final Uint8List inputBytes = await file.readAsBytes();

    // ✅ ONNX MUST RUN ON MAIN ISOLATE
    final ui.Image resultImage = await BackgroundRemover.instance.removeBg(
      inputBytes,
    );

    final byteData = await resultImage.toByteData(
      format: ui.ImageByteFormat.png,
    );

    if (byteData == null) {
      throw Exception("PNG conversion failed");
    }

    final File tempFile = File(
      "${Directory.systemTemp.path}/bg_preview_${DateTime.now().millisecondsSinceEpoch}.png",
    );

    await tempFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    return tempFile;
  }
}
