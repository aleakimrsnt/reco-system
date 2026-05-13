import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/scanner/instance_segmentation.dart';
import 'package:reco_system/screens/scanner/scanner.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:reco_system/widgets/floating_navbar.dart';
import 'package:audioplayers/audioplayers.dart';

import 'material_detected.dart'; // Import the new file

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reco_system/screens/services/localization_service.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:reco_system/screens/tutorial/scanning_tutorial.dart'; // or wherever your ScanningTutorial.dart is

class YoloImageV8 extends StatefulWidget {
  final FlutterVision vision;
  const YoloImageV8({Key? key, required this.vision}) : super(key: key);

  @override
  State<YoloImageV8> createState() => _YoloImageV8State();
}

class _YoloImageV8State extends State<YoloImageV8> {
  late CameraController _cameraController;
  bool _isCameraInitialized = false;

  List<Map<String, dynamic>> yoloResults = [];
  File? imageFile;
  int imageHeight = 1;
  int imageWidth = 1;
  bool isLoaded = false;
  Uint8List? croppedImageBytes;
  bool showInitialUI =
      true; // Controls visibility of the initial image and buttons
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    isPrimaryModelUsed = false; // Optional: depends on your fallback logic
    isLoaded = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowTutorial(); // ✅ Move here so context is available
    });
    // ✅ Only initialize camera
    _initializeCamera();
  }

  Future<void> _checkAndShowTutorial() async {
    final prefs = await SharedPreferences.getInstance();

    // Force tutorial for testing (clear the skip flag)

    final skipTutorial = prefs.getBool('scanner_skip_tutorial') ?? false;
    print("📣 skipTutorial flag is: $skipTutorial");

    if (!skipTutorial) {
      print("📣 Actually opening tutorial dialog");
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => TutorialWithCheckboxDialog(),
      );
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final firstCamera = cameras.first;

    _cameraController = CameraController(
      firstCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _cameraController.initialize();
    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
        isLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    if (!isLoaded) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/default/loading.gif',
                width: 150,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: (imageFile != null || croppedImageBytes != null)
          ? AppBar(
              backgroundColor: lightColorScheme.primary,
              automaticallyImplyLeading: false,
              title: Text(
                LocalizationService.translate('material_finder'),
                style: GoogleFonts.urbanist(
                  textStyle: const TextStyle(
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),
              ),
              centerTitle: true,
              elevation: 0,
              toolbarHeight: 85.0,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(33),
                  bottomRight: Radius.circular(33),
                ),
              ),
            )
          : null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Display the selected or captured image

          croppedImageBytes != null
              ? Image.memory(croppedImageBytes!)
              : imageFile != null
                  ? Image.file(imageFile!)
                  : _isCameraInitialized
                      ? FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: _cameraController.value.previewSize!.height,
                            height: _cameraController.value.previewSize!.width,
                            child: CameraPreview(_cameraController),
                          ),
                        )
                      : const SizedBox(),

          if (croppedImageBytes == null && imageFile != null)
            ...objectDetectionBoundingBoxes(size),

          if (imageFile == null &&
              croppedImageBytes == null &&
              _isCameraInitialized)
            Positioned(
              bottom: 60.0,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Center Capture Button
                    GestureDetector(
                      onTap: captureFromPreview,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child: Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.black,
                                width: 1.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Right Upload Button
                    Positioned(
                      right: 60,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        child: IconButton(
                          icon: const Icon(Icons.image,
                              size: 40, color: Colors.white),
                          onPressed: pickImage,
                          iconSize: 20,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (imageFile == null && croppedImageBytes == null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              right: 25,
              child: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: EdgeInsets.all(12),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 16),
                        child: SingleChildScrollView(
                          child: ScanningTutorial(),
                        ),
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.help_outline,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),

          // Floating container at the bottom
          if (imageFile != null || croppedImageBytes != null)
            Positioned(
              bottom: 85.0, // Positioned slightly below the AppBar
              left: 30.0,
              right: 30.0,
              child: Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.white, // Set background color to white
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3), // Shadow color
                      offset: const Offset(0, 4), // Shadow offset
                      blurRadius: 6, // Shadow blur radius
                    ),
                  ],
                ),
                child: Text(
                  LocalizationService.translate('tap_your_recyclable_material'),
                  style: GoogleFonts.urbanist(
                    textStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.0,
                      color: lightColorScheme
                          .primary, // Text color is primary color from lightColorScheme
                    ),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Show FloatingContainer only when conditions are met
          if (imageFile != null || croppedImageBytes != null)
            FloatingContainer(),

          // ✅ Navigate to home tab when back button is clicked
          if (imageFile == null && croppedImageBytes == null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              left: 25,
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/navigation',
                    (route) => false,
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.all(12), // 🔼 increased from 8 to 12
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 28, // 🔼 increased icon size
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Flag to track the model state
  bool isPrimaryModelUsed = true;

  Future<Uint8List> fixImageOrientation(Uint8List imageBytes) async {
    final originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) return imageBytes;

    // Check orientation (e.g., Samsung may store it as "rotated")
    final fixedImage = img.bakeOrientation(originalImage);

    return Uint8List.fromList(img.encodeJpg(fixedImage));
  }

  Future<void> captureFromPreview() async {
    if (!_cameraController.value.isInitialized) return;

    try {
      final XFile photo = await _cameraController.takePicture();
      Uint8List originalBytes = await File(photo.path).readAsBytes();

      // Fix orientation
      Uint8List fixedBytes = await fixImageOrientation(originalBytes);

      // Save fixed image to temp file
      final tempDir = await getTemporaryDirectory();
      final fixedImageFile = await File(
              '${tempDir.path}/fixed_${DateTime.now().millisecondsSinceEpoch}.jpg')
          .writeAsBytes(fixedBytes);

      setState(() {
        imageFile = fixedImageFile;
        croppedImageBytes = null;
        showInitialUI = false;
      });

      await yoloObjDetOnImage();
    } catch (e) {
      print("Log Notes: Error capturing from preview: $e");
    }
  }

// Helper function to attempt loading fallback models
  Future<void> tryFallbackModels(List<String> fallbackModels) async {
    bool loaded = false;

    for (int i = 0; i < fallbackModels.length; i++) {
      try {
        print(
            "Log Notes: Attempting to load fallback model ${i + 1}: ${fallbackModels[i]}");
        await widget.vision.loadYoloModel(
          labels: 'assets/models/null-label.txt',
          modelPath: fallbackModels[i],
          modelVersion: "yolov8",
          quantization: false,
          numThreads: 2,
          useGpu: true,
        );
        print("Log Notes: Fallback model ${i + 1} loaded successfully.");
        loaded = true;
        setState(() {
          isLoaded = true;
          isPrimaryModelUsed =
              false; // Set flag to indicate fallback model is in use
        });
        break; // Exit loop once a model is successfully loaded
      } catch (e) {
        print("Log Notes: Failed to load fallback model ${i + 1}: $e");
      }
    }

    // If all fallback models fail, print message
    if (!loaded) {
      print(
          "Log Notes: All models failed to load. No model is currently active.");
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.gallery);

    if (photo != null) {
      // Read and fix the orientation of the picked image
      Uint8List originalBytes = await File(photo.path).readAsBytes();
      Uint8List fixedBytes = await fixImageOrientation(originalBytes);

      // Save the fixed image to a temporary file
      final tempDir = await getTemporaryDirectory();
      final fixedImageFile = await File(
              '${tempDir.path}/fixed_gallery_${DateTime.now().millisecondsSinceEpoch}.jpg')
          .writeAsBytes(fixedBytes);

      setState(() {
        imageFile = fixedImageFile;
        croppedImageBytes = null; // Reset the cropped image
        showInitialUI = false; // Hide initial UI
      });

      await yoloObjDetOnImage();
    }
  }

  Future<void> captureImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      setState(() {
        imageFile = File(photo.path);
        croppedImageBytes =
            null; // Reset the cropped image when a new image is captured
        showInitialUI = false; // Hide the initial UI
      });

      // Run object detection immediately after capturing an image
      await yoloObjDetOnImage();
    }
  }

  Future<void> yoloObjDetOnImage() async {
    if (imageFile == null) return;

    setState(() {
      yoloResults.clear();
      isLoaded = true;
    });

    Uint8List byte = await imageFile!.readAsBytes();
    final image = await decodeImageFromList(byte);
    imageHeight = image.height;
    imageWidth = image.width;

    /// 🚫 Load and run the NULL model first
    print("⛔ Loading null model...");

    await widget.vision.loadYoloModel(
      labels: 'assets/models/null-label.txt',
      modelPath: 'assets/models/nullModel.tflite',
      modelVersion: "yolov8",
      quantization: false,
      numThreads: 2,
      useGpu: true,
    );

    var nullResults = await widget.vision.yoloOnImage(
      bytesList: byte,
      imageHeight: image.height,
      imageWidth: image.width,
      iouThreshold: 0.5,
      confThreshold: 0.4,
      classThreshold: 0.5,
    );

    print("⛔ Null model detected: ${nullResults.length} items");

    /// ✅ Run primary model (preview) even if null model finds something
    var tempPrimaryResults = await widget.vision.yoloOnImage(
      bytesList: byte,
      imageHeight: image.height,
      imageWidth: image.width,
      iouThreshold: 0.5,
      confThreshold: 0.4,
      classThreshold: 0.5,
    );

    bool hasValidDetection = tempPrimaryResults.isNotEmpty;

    if (nullResults.isNotEmpty && !hasValidDetection) {
      print("🚫 Invalid material detected — skipping real detection.");
      showInvalidDetectionDialog();
      return;
    }

    /// ✅ Load and run the PRIMARY model officially
    print("✅ Loading primary detection model...");
    await widget.vision.loadYoloModel(
      labels: 'assets/models/odApril3.txt',
      modelPath: 'assets/models/odApril3.tflite',
      modelVersion: "yolov8",
      quantization: false,
      numThreads: 2,
      useGpu: true,
    );

    var results = await widget.vision.yoloOnImage(
      bytesList: byte,
      imageHeight: image.height,
      imageWidth: image.width,
      iouThreshold: 0.5,
      confThreshold: 0.4,
      classThreshold: 0.5,
    );

    print("📦 Real model detections: ${results.length}");

    setState(() {
      yoloResults = results;
    });

    if (yoloResults.isEmpty) {
      showInvalidDetectionDialog();
    }
  }

  void showInvalidDetectionDialog() {
    Future.delayed(Duration.zero, () {
      _audioPlayer.play(AssetSource("sounds/error.mp3"));
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Center(
            child: Text(
              LocalizationService.translate('No Recyclable Found'),
              style: GoogleFonts.urbanist(
                textStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20.0,
                  color: Colors.red,
                ),
              ),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/default/loginError.png', width: 70),
              const SizedBox(height: 20),
              Text(
                LocalizationService.translate('no_recyclable_material'),
                style: GoogleFonts.urbanist(fontSize: 16.0),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                widget.vision.closeYoloModel().then((_) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const Scanner()),
                  );
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                LocalizationService.translate('try_again'),
                style: GoogleFonts.urbanist(
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  List<Widget> objectDetectionBoundingBoxes(Size screen) {
    if (yoloResults.isEmpty) return [];

    double factorX = screen.width / imageWidth;
    double imgRatio = imageWidth / imageHeight;
    double newWidth = imageWidth * factorX;
    double newHeight = newWidth / imgRatio;
    double factorY = newHeight / imageHeight;
    double pady = (screen.height - newHeight) / 2;

    List<Color> colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.cyan,
      Colors.yellow,
    ];

    Map<String, Color> classColors = {};
    int colorIndex = 0;
    List<Widget> boundingBoxes = [];
    List<Widget> labels = [];

    Map<String, List<Map<String, dynamic>>> classMap = {};

    // Group detected objects by class
    for (var result in yoloResults) {
      String tag = result['tag'];
      if (!classMap.containsKey(tag)) {
        classMap[tag] = [];
      }
      classMap[tag]!.add(result);
    }

    classMap.forEach((tag, instances) {
      // Assign a color to each class if not already assigned
      if (!classColors.containsKey(tag)) {
        classColors[tag] = colors[colorIndex % colors.length];
        colorIndex++;
      }
      Color boxColor = classColors[tag]!;

      for (int i = 0; i < instances.length; i++) {
        Map<String, dynamic> result = instances[i];

        // Adjust box dimensions and positions according to the scaled image
        double left = result["box"][0] * factorX;
        double top = result["box"][1] * factorY + pady - 60;
        double width = (result["box"][2] - result["box"][0]) * factorX;
        double height = (result["box"][3] - result["box"][1]) * factorY;

        // Add bounding box widget wrapped in a GestureDetector
        boundingBoxes.add(Positioned(
          left: left,
          top: top,
          width: width,
          height: height,
          child: GestureDetector(
            onTap: () => cropImage(
                result["box"], result["tag"], result), // Pass result here
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: boxColor, width: 2.0),
                boxShadow: [
                  BoxShadow(
                    color: boxColor.withOpacity(0.5),
                    blurRadius: 4.0,
                    offset: Offset(2.0, 2.0),
                  ),
                ],
              ),
            ),
          ),
        ));

        // Add label as a separate Positioned widget to ensure it's always in front
        double fontSize = (width * 0.08).clamp(10.0, 18.0);
        labels.add(Positioned(
          left: left,
          top: top -
              20, // Position the label above the bounding box if space allows
          child: GestureDetector(
            onTap: () => cropImage(
                result["box"], result["tag"], result), // Pass result here
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6.0,
                vertical: 4.0,
              ),
              decoration: BoxDecoration(
                color: boxColor.withOpacity(0.8),
                borderRadius: BorderRadius.circular(8.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 3.0,
                    offset: Offset(2.0, 2.0),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${_getNameFromTag(tag)}",
                    // "${_getNameFromTag(tag)} ${(result['box'][4] * 100).toStringAsFixed(0)}%",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.0,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.visible,
                  ),
                  const SizedBox(width: 4.0),
                  Icon(
                    Icons.arrow_circle_right_outlined,
                    color: Colors.white,
                    size: fontSize,
                  ),
                ],
              ),
            ),
          ),
        ));
      }
    });

    // Combine bounding boxes and labels, ensuring labels are on top
    return [...boundingBoxes, ...labels];
  }

  Future<void> cropImage(
      List<dynamic> box, String tag, Map<String, dynamic> result) async {
    if (imageFile == null) return;

    // Check if the tag is one that should go directly to MaterialDetected
    if (tag.toLowerCase() == 'cds' ||
        tag.toLowerCase() == 'plastic-bags' ||
        tag.toLowerCase() == 'used-boxes' ||
        tag.toLowerCase() == 'egg-tray' ||
        tag.toLowerCase() == 'tissue-core' ||
        tag.toLowerCase() == 'paper-plates' ||
        tag.toLowerCase() == 'plastic-straws' ||
        tag.toLowerCase() == 'torn-papers' ||
        tag.toLowerCase() == 'whole-papers') {
      // Redirect to MaterialDetected screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MaterialDetected(
            tag: result['tag'],
            confidence: result['box'][4],
            // Pass other parameters as needed
          ),
        ),
      );
    } else {
      // For other tags, create a black and white version of the image
      // with the selected box area in color
      final bytes = await imageFile!.readAsBytes();

      // Create a processed image with the highlighted box
      final Uint8List processedImage =
          await _createHighlightedImage(bytes, box);

      // Navigate to instance segmentation with both images
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => YoloImageV8Seg(
            vision: widget.vision,
            originalImageBytes: bytes, // Original full color image
            croppedImageBytes:
                processedImage, // B&W image with highlighted area
            selectedLabel: tag, // Pass the tag
            boxCoordinates: box, // Pass box coordinates
          ),
        ),
      );
    }
  }

  Future<Uint8List> _createHighlightedImage(
      Uint8List imageBytes, List<dynamic> box) async {
    // Decode the original image
    final ui.Image originalImage = await decodeImageFromList(imageBytes);

    // Create a new picture recorder
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final Size size =
        Size(originalImage.width.toDouble(), originalImage.height.toDouble());

    // Draw the original image
    final Paint paint = Paint();
    canvas.drawImage(originalImage, Offset.zero, paint);

    // Extract box coordinates
    final double left = box[0];
    final double top = box[1];
    final double right = box[2];
    final double bottom = box[3];

    // Fill the entire area with #fef7ff
    final Paint fillPaint = Paint()..color = const Color(0xFFFef7ff);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), fillPaint);

    // Draw the original image again over the fill
    canvas.drawImage(originalImage, Offset.zero, paint);

    // Cut out the bounding box area
    final Path outsidePath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRect(Rect.fromLTRB(left, top, right, bottom))
      ..fillType = PathFillType.evenOdd;

    // Erase the area inside the box to reveal the original image
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
    canvas.drawPath(outsidePath, fillPaint);
    canvas.restore();

    // Finish the picture
    final ui.Picture picture = recorder.endRecording();
    final ui.Image processedImage =
        await picture.toImage(originalImage.width, originalImage.height);

    // Convert to bytes
    final ByteData? byteData =
        await processedImage.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      return imageBytes;
    }

    return Uint8List.view(byteData.buffer);
  }

  String _getNameFromTag(String tag) {
    switch (tag.toLowerCase()) {
      case 'cds':
        return 'CDs';
      case 'egg-tray':
        return 'Egg Tray';
      case 'glass-bottles':
        return 'Glass Bottles';
      case 'metal-cans':
        return 'Metal Cans';
      case 'paper-plates':
        return 'Paper Plates';
      case 'pet-bottles':
        return 'Pet Bottles';
      case 'plastic-and-paper-cups':
        return 'Cups';
      case 'plastic-bags':
        return 'Plastic Bags';
      case 'plastic-fork':
        return 'Plastic Fork';
      case 'plastic-jar':
        return 'Plastic Jar';
      case 'plastic-spoon':
        return 'Plastic Spoon';
      case 'plastic-straws':
        return 'Plastic Straws';
      case 'tissue-core':
        return 'Tissue Core';
      case 'used-boxes':
        return 'Used Boxes';
      case 'whole-papers':
        return 'Whole Papers';
      case 'torn-papers':
        return 'Torn Papers';
      default:
        return 'Detected Part';
    }
  }
}

class TutorialWithCheckboxDialog extends StatefulWidget {
  @override
  _TutorialWithCheckboxDialogState createState() =>
      _TutorialWithCheckboxDialogState();
}

class _TutorialWithCheckboxDialogState
    extends State<TutorialWithCheckboxDialog> {
  bool _dontShowAgain = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: ScanningTutorial(),
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  value: _dontShowAgain,
                  onChanged: (value) {
                    setState(() {
                      _dontShowAgain = value ?? false;
                    });
                  },
                  title: const Text(
                    "Don't show this tutorial again",
                    style: TextStyle(fontSize: 14),
                  ),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_dontShowAgain) {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('scanner_skip_tutorial', true);
                      }
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      "Got it!",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold, // optional
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
