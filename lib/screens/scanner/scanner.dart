import 'package:reco_system/screens/scanner/object_detection.dart';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vision/flutter_vision.dart';

late List<CameraDescription> cameras;

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  runApp(
    const MaterialApp(
      home: Scanner(),
    ),
  );
}

class Scanner extends StatefulWidget {
  const Scanner({Key? key}) : super(key: key);

  @override
  State<Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> {
  late FlutterVision vision;

  @override
  void initState() {
    super.initState();
    vision = FlutterVision();

    // Create a new vision instance every time the Scanner is initialized
    loadVisionModel();
  }

  Future<void> loadVisionModel() async {
    // First close any existing model
    try {
      print("Log Notes: Attempting to close existing vision model");
      await vision.closeYoloModel();
      print("Log Notes: Existing vision model closed successfully");
    } catch (e) {
      print("Log Notes: No model to close or error closing: $e");
    }

    // Then create a new vision instance
    vision = FlutterVision();
    print("Log Notes: Created new FlutterVision instance");
  }

  @override
  void dispose() async {
    super.dispose();
    await vision.closeYoloModel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: YoloImageV8(vision: vision), // Open YoloImageV8Seg directly
    );
  }
}
