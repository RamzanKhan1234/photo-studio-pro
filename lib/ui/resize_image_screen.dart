import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/image_resize_service.dart';
import '../utils/permission_helper.dart';
import '../utils/storage_helper.dart';

const int MAX_WIDTH = 4096;
const int MAX_HEIGHT = 4096;

class ResizeImageScreen extends StatefulWidget {
  const ResizeImageScreen({super.key});

  @override
  State<ResizeImageScreen> createState() => _ResizeImageScreenState();
}

class _ResizeImageScreenState extends State<ResizeImageScreen> {
  final ImagePicker picker = ImagePicker();
  final ImageResizeService resizeService = ImageResizeService();

  File? selectedImage;
  File? resizedImage;

  int width = 0;
  int height = 0;

  bool _processing = false;
  bool _isSaved = false;

  // ---------------- PICK IMAGE (FIXED) ----------------
  Future<void> pickImage() async {
    if (_processing) return;

    _processing = true;

    try {
      final allowed = await PermissionHelper.requestImagePermission();
      if (!allowed) return;

      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);

      if (picked == null) return;

      final file = File(picked.path);
      final size = await _decodeImageSize(file);

      if (!mounted) return;
      setState(() {
        selectedImage = file;
        width = size.width.toInt().clamp(1, MAX_WIDTH);
        height = size.height.toInt().clamp(1, MAX_HEIGHT);
        resizedImage = null;
        _isSaved = false;
      });
    } catch (e) {
      debugPrint("Image picker error: $e");
    } finally {
      _processing = false;
    }
  }

  // ---------------- IMAGE SIZE ----------------
  Future<Size> _decodeImageSize(File file) async {
    final bytes = await file.readAsBytes();
    final codec = await instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return Size(frame.image.width.toDouble(), frame.image.height.toDouble());
  }

  String _fileSizeKB(File file) {
    return "${(file.lengthSync() / 1024).toStringAsFixed(1)} KB";
  }

  // ---------------- RESIZE ----------------
  Future<void> resizeNow() async {
    if (_processing || selectedImage == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _processing = true);

    try {
      final result = await resizeService.resizeImage(
        selectedImage!,
        width,
        height,
      );

      if (!mounted) return;
      setState(() {
        resizedImage = result;
        _isSaved = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Resize failed")));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  // ---------------- SAVE ----------------
  Future<void> saveImage() async {
    if (_processing || resizedImage == null || _isSaved) return;

    _processing = true;

    try {
      final allowed = await PermissionHelper.requestImagePermission();
      if (!allowed) return;

      final dir = await StorageHelper.getPhotoStudioDir();
      final path =
          "${dir.path}/resized_${DateTime.now().millisecondsSinceEpoch}.jpg";

      await resizedImage!.copy(path);

      if (!mounted) return;
      setState(() => _isSaved = true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved to Pictures/PhotoStudioPro")),
      );
    } finally {
      _processing = false;
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f3ff),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text(
          "Resize Image",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          IgnorePointer(
            ignoring: _processing,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _mainButton(
                    title: "Pick Image",
                    icon: Icons.photo_library,
                    gradient: [Colors.blue, Colors.blueAccent],
                    onTap: _processing ? null : pickImage,
                  ),

                  const SizedBox(height: 20),

                  if (selectedImage != null)
                    _imageCard(
                      file: selectedImage!,
                      title: "Original Image",
                      sizeText: _fileSizeKB(selectedImage!),
                    ),

                  const SizedBox(height: 20),

                  if (selectedImage != null) _dimensionCard(),

                  const SizedBox(height: 25),

                  if (selectedImage != null)
                    _mainButton(
                      title: "Resize Image",
                      icon: Icons.transform_rounded,
                      gradient: [Colors.deepPurple, Colors.purpleAccent],
                      onTap: _processing ? null : resizeNow,
                    ),

                  const SizedBox(height: 25),

                  if (resizedImage != null)
                    _imageCard(
                      file: resizedImage!,
                      title: "Resized Image",
                      sizeText: _fileSizeKB(resizedImage!),
                    ),

                  const SizedBox(height: 20),

                  if (resizedImage != null)
                    _mainButton(
                      title: _isSaved ? "Saved" : "Save Image",
                      icon: Icons.download,
                      gradient: _isSaved
                          ? [Colors.grey, Colors.grey]
                          : [Colors.green, Colors.lightGreen],
                      onTap: _isSaved ? null : saveImage,
                    ),
                ],
              ),
            ),
          ),

          if (_processing)
            const ModalBarrier(dismissible: false, color: Colors.black38),
          if (_processing) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }

  // ---------------- WIDGETS ----------------
  Widget _imageCard({
    required File file,
    required String title,
    required String sizeText,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sizeText,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(file, height: 200, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _dimensionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Text(
            "Resize Dimensions",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 12),
          _numberField(
            label: "Width (px)",
            value: width,
            maxValue: MAX_WIDTH,
            onChanged: (v) => width = v,
          ),
          const SizedBox(height: 12),
          _numberField(
            label: "Height (px)",
            value: height,
            maxValue: MAX_HEIGHT,
            onChanged: (v) => height = v,
          ),
        ],
      ),
    );
  }

  Widget _numberField({
    required String label,
    required int value,
    required int maxValue,
    required Function(int) onChanged,
  }) {
    return TextField(
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      controller: TextEditingController(text: value.toString()),
      decoration: InputDecoration(
        labelText: "$label (Max $maxValue)",
        filled: true,
        fillColor: const Color(0xfff7f6ff),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onChanged: (v) {
        if (v.isEmpty) return;
        int parsed = int.parse(v);
        onChanged(parsed.clamp(1, maxValue));
      },
    );
  }

  Widget _mainButton({
    required String title,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
