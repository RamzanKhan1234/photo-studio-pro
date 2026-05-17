import 'package:camera/camera.dart';

class CameraService {
  CameraController? controller;
  List<CameraDescription>? cameras;
  int currentIndex = 0;

  Future<void> initCamera({int cameraIndex = 0}) async {
    cameras = await availableCameras();
    if (cameras == null || cameras!.isEmpty) {
      throw Exception('No cameras available');
    }
    currentIndex = cameraIndex.clamp(0, cameras!.length - 1);
    controller = CameraController(
      cameras![currentIndex],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await controller!.initialize();
  }

  Future<void> switchCamera() async {
    if (cameras == null || cameras!.length < 2) return;
    currentIndex = (currentIndex + 1) % cameras!.length;
    await controller?.dispose();
    controller = CameraController(
      cameras![currentIndex],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await controller!.initialize();
  }

  void dispose() {
    controller?.dispose();
    controller = null;
  }
}
