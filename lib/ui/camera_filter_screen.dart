import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img_pkg;

import '../services/camera_service.dart';
import '../utils/filters.dart';
import '../utils/permission_helper.dart';
import '../utils/storage_helper.dart';

class CameraRealtimeScreen extends StatefulWidget {
  const CameraRealtimeScreen({super.key});

  @override
  State<CameraRealtimeScreen> createState() => _CameraRealtimeScreenState();
}

class _CameraRealtimeScreenState extends State<CameraRealtimeScreen> {
  final CameraService _cameraService = CameraService();

  String selectedFilter = 'NONE';
  bool _processing = false;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  // ---------------- INIT WITH CAMERA PERMISSION ----------------
  Future<void> _init() async {
    final allowed = await PermissionHelper.requestCameraPermission();
    if (!allowed) {
      setState(() => _permissionDenied = true);
      return;
    }

    await _cameraService.initCamera();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
  }

  // ---------------- FILTER MATRIX ----------------
  List<double> _matrixFor(String name) {
    return {
          'NONE': ColorMatrices.none,
          'GRAY': ColorMatrices.gray,
          'SEPIA': ColorMatrices.sepia,
          'INVERT': ColorMatrices.invert,
          'BRIGHT': ColorMatrices.bright,
          'DARK': ColorMatrices.dark,
          'SATURATE': ColorMatrices.saturate,
        }[name] ??
        ColorMatrices.none;
  }

  // ---------------- CAMERA PREVIEW ----------------
  Widget _buildFullCamera() {
    final controller = _cameraService.controller!;

    return Positioned.fill(
      child: ColorFiltered(
        colorFilter: ColorFilter.matrix(_matrixFor(selectedFilter)),
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize!.height,
            height: controller.value.previewSize!.width,
            child: CameraPreview(controller),
          ),
        ),
      ),
    );
  }

  // ---------------- CAPTURE + SAVE (SAFE) ----------------
  Future<void> _captureAndSave() async {
    if (_processing) return;

    if (_cameraService.controller == null ||
        !_cameraService.controller!.value.isInitialized) {
      return;
    }

    final allowed = await PermissionHelper.requestImagePermission();
    if (!allowed) return;

    setState(() => _processing = true);

    try {
      final raw = await _cameraService.controller!.takePicture();
      final bytes = await File(raw.path).readAsBytes();

      final decoded = img_pkg.decodeImage(bytes);
      if (decoded == null) return;

      final processed = FilterProcessor.process(decoded, selectedFilter, 0.0);
      final pngBytes = img_pkg.encodePng(processed);

      final dir = await StorageHelper.getPhotoStudioDir();
      final path =
          '${dir.path}/filter_${DateTime.now().millisecondsSinceEpoch}.png';

      await File(path).writeAsBytes(pngBytes, flush: true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("save to: Pircutres/PhotoStudioPro")),
      );
    } catch (e) {
      debugPrint("Camera save error: $e");
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    if (_permissionDenied) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Camera permission required",
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    if (_cameraService.controller == null ||
        !_cameraService.controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildFullCamera(),

          // SWITCH CAMERA
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(
                Icons.cameraswitch,
                size: 35,
                color: Colors.white,
              ),
              onPressed: () async {
                await _cameraService.switchCamera();
                if (mounted) setState(() {});
              },
            ),
          ),

          // FILTER LIST
          Positioned(
            bottom: 140,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 80,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _filterTile('NONE'),
                  _filterTile('GRAY'),
                  _filterTile('SEPIA'),
                  _filterTile('INVERT'),
                  _filterTile('BRIGHT'),
                  _filterTile('DARK'),
                  _filterTile('SATURATE'),
                ],
              ),
            ),
          ),

          // CAPTURE BUTTON
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _processing ? null : _captureAndSave,
                child: Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 5),
                    color: _processing ? Colors.grey : Colors.white24,
                  ),
                  child: const Icon(
                    Icons.camera,
                    size: 35,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          if (_processing)
            Container(
              color: Colors.black38,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  // ---------------- FILTER TILE ----------------
  Widget _filterTile(String name) {
    final active = selectedFilter == name;

    return GestureDetector(
      onTap: () => setState(() => selectedFilter = name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 90,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: active ? Colors.pinkAccent : Colors.black45,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white30),
        ),
        child: Center(
          child: Text(
            name,
            style: TextStyle(
              color: active ? Colors.white : Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
