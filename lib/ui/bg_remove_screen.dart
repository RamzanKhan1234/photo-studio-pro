import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/bg_remove_service.dart';
import '../utils/permission_helper.dart';
import '../utils/storage_helper.dart';
import '../utils/android_touch_blocker.dart';

class BgRemoveScreen extends StatefulWidget {
  const BgRemoveScreen({super.key});

  @override
  State<BgRemoveScreen> createState() => _BgRemoveScreenState();
}

class _BgRemoveScreenState extends State<BgRemoveScreen> {
  final ImagePicker _picker = ImagePicker();
  final BgRemoveService _service = BgRemoveService();

  File? _pickedImage;
  File? _outputImage;

  bool _loading = false; // UI loading
  bool _processing = false; // HARD LOCK (picker + bg remove)
  bool _isSaved = false;

  bool get isImageSelected => _pickedImage != null;
  bool get canSave => _outputImage != null && !_isSaved && !_loading;

  // ---------------- PICK IMAGE ----------------
  Future<void> pickImage() async {
    if (_processing || _loading) return;

    _processing = true;

    try {
      final allowed = await PermissionHelper.requestImagePermission();
      if (!allowed) return;

      final XFile? img = await _picker.pickImage(source: ImageSource.gallery);

      if (img != null && mounted) {
        setState(() {
          _pickedImage = File(img.path);
          _outputImage = null;
          _isSaved = false;
        });
      }
    } catch (e) {
      debugPrint("Image picker error: $e");
    } finally {
      _processing = false;
    }
  }

  // ---------------- REMOVE BACKGROUND ----------------
  Future<void> removeBG() async {
    if (_pickedImage == null || _processing) return;

    _processing = true;
    FocusScope.of(context).unfocus();

    await AndroidTouchBlocker.block();

    setState(() => _loading = true);

    try {
      final result = await _service.removeBackground(_pickedImage!);

      if (!mounted) return;
      setState(() {
        _outputImage = result;
        _isSaved = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Background removal failed")),
        );
      }
    } finally {
      await AndroidTouchBlocker.unblock();

      _processing = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---------------- SAVE IMAGE ----------------
  Future<void> saveImage() async {
    if (!canSave || _processing) return;

    _processing = true;

    try {
      final allowed = await PermissionHelper.requestImagePermission();
      if (!allowed) return;

      final dir = await StorageHelper.getPhotoStudioDir();
      final path =
          '${dir.path}/bg_removed_${DateTime.now().millisecondsSinceEpoch}.png';

      await _outputImage!.copy(path);

      if (!mounted) return;
      setState(() => _isSaved = true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved to Pictures/PhotoStudioPro")),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Save failed")));
      }
    } finally {
      _processing = false;
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !_loading,
      child: Scaffold(
        backgroundColor: const Color(0xfff3f1ff),
        appBar: AppBar(
          automaticallyImplyLeading: !_loading,
          backgroundColor: Colors.deepPurple,
          title: const Text(
            "AI Background Remover",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            IgnorePointer(
              ignoring: _loading,
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.10),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: _outputImage != null
                            ? _imageBox(_outputImage!)
                            : _pickedImage != null
                            ? _imageBox(_pickedImage!)
                            : const Text(
                                "Pick an image to start",
                                style: TextStyle(
                                  fontSize: 17,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _button(
                        "Pick",
                        Icons.photo_library,
                        [Colors.blue, Colors.blueAccent],
                        (_loading || _processing) ? null : pickImage,
                      ),
                      _button(
                        "Remove",
                        Icons.auto_fix_high,
                        isImageSelected
                            ? [Colors.deepPurple, Colors.purpleAccent]
                            : [Colors.grey, Colors.grey],
                        (isImageSelected && !_processing) ? removeBG : null,
                      ),
                      _button(
                        _isSaved ? "Saved" : "Save",
                        Icons.download_rounded,
                        canSave
                            ? [Colors.green, Colors.lightGreen]
                            : [Colors.grey, Colors.grey],
                        canSave ? saveImage : null,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),

            // 🔥 LOADING OVERLAY
            if (_loading) ...[
              const ModalBarrier(dismissible: false, color: Colors.black45),
              const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------- WIDGETS ----------------
  Widget _imageBox(File file) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.file(file, fit: BoxFit.contain),
    );
  }

  Widget _button(
    String text,
    IconData icon,
    List<Color> colors,
    VoidCallback? onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
