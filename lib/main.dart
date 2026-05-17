import 'package:flutter/material.dart';
import 'package:image_background_remover/image_background_remover.dart';
import 'package:photo_studio_pro/ui/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Correct initialization for ONNX version
  await BackgroundRemover.instance.initializeOrt();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Photo Studio Pro – AI Editor",
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
