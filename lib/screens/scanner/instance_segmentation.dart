import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/scanner/scanner.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:reco_system/widgets/floating_navbar.dart';
import 'material_detected.dart'; // Import the new file
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:audioplayers/audioplayers.dart';

class YoloImageV8Seg extends StatefulWidget {
  final FlutterVision vision;
  final Uint8List croppedImageBytes; // This will be the B&W with highlight
  final Uint8List originalImageBytes; // This will be the full color image
  final String selectedLabel;
  final List<dynamic> boxCoordinates; // Add box coordinates

  const YoloImageV8Seg({
    Key? key,
    required this.vision,
    required this.croppedImageBytes,
    required this.originalImageBytes,
    required this.selectedLabel,
    required this.boxCoordinates,
  }) : super(key: key);

  @override
  State<YoloImageV8Seg> createState() => _YoloImageV8SegState();
}

class _YoloImageV8SegState extends State<YoloImageV8Seg> {
  late List<Map<String, dynamic>> yoloResults;
  int imageHeight = 1;
  int imageWidth = 1;
  bool isLoaded = false;
  bool isProcessing = false; // Ensure this is handled correctly
  String detectedLabel = "Instance Segmentation"; // Default AppBar title
  final AudioPlayer _audioPlayer = AudioPlayer();

  String _getNameFromTag(String tag) {
    switch (tag.toLowerCase()) {
      case 'cup-body':
        return 'Cup Body';
      case 'cup-rim':
        return 'Cup Rim';
      case 'glass-bottle-lid':
        return 'Glass Bottle Lid';
      case 'glass-bottle-body':
        return 'Glass Bottle Body';
      case 'jar-body':
        return 'Jar Body';
      case 'jar-lid':
        return 'Jar Lid';
      case 'metal-can-base':
        return 'Metal Can Base';
      case 'metal-can-lid':
        return 'Metal Can Lid';
      case 'pet-bottle-base':
        return 'Pet Bottle Base';
      case 'pet-bottle-cap':
        return 'Pet Bottle Cap';
      case 'pet-bottle-neck':
        return 'Pet Bottle Neck';
      case 'plastic-cutlery-handle':
        return 'Plastic Cutlery Handle';
      case 'plastic-fork-tines':
        return 'Plastic Fork Tines';
      case 'plastic-spoon-bowl':
        return 'Plastic Spoon Bowl';
      default:
        return 'Segmented Part';
    }
  }

  @override
  void initState() {
    super.initState();
    loadYoloInsSegModel().then((value) {
      setState(() {
        isLoaded = true;
        yoloResults = [];
        isProcessing = true; // Mark as processing while segmentation happens
      });
      yoloInsSegOnImage(); // Automatically run instance segmentation on the image
    });
  }

  @override
  void dispose() async {
    super.dispose();
    await widget.vision.closeYoloModel();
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

    String _getNameFromSelectedLabel(String tag) {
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

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: lightColorScheme.primary,
        title: Text(
          _getNameFromSelectedLabel(
              widget.selectedLabel), // Display the selected label here
          style: GoogleFonts.urbanist(
            textStyle: const TextStyle(
              fontSize: 22,
              color: Colors.white,
            ),
          ),
        ),
        leading: SizedBox(),
        centerTitle: true,
        elevation: 0,
        toolbarHeight: 85.0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(33),
            bottomRight: Radius.circular(33),
          ),
        ),
      ),
      body: Center(
        child: Stack(
          fit: StackFit.expand,
          children: [
            buildImage(
                size), // This will now use the processed B&W image with highlighted area
            if (isProcessing)
              const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                      Color.fromRGBO(46, 127, 60, 1)),
                ),
              ) // Show progress while processing
            else
              ...instanceSegmentationBoundingBoxes(
                  size), // Show bounding boxes after processing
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
                  LocalizationService.translate('tap_a_part_to_upcycle'),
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

            FloatingContainer(),
          ],
        ),
      ),
    );
  }

// Modify the buildImage method to use the processed image with light background
  Widget buildImage(Size size) {
    double imgRatio = imageWidth / imageHeight;

    // Use the full screen width and calculate height proportionally
    double scaledWidth = size.width;
    double scaledHeight = scaledWidth / imgRatio;

    return Container(
      color: const Color(0xFFFEF7FF), // Set the background color to #fef7ff
      child: Center(
        child: Container(
          width: scaledWidth,
          height: scaledHeight,
          child: Image.memory(
            widget.croppedImageBytes,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  Future<void> loadYoloInsSegModel() async {
    print(
        "Log Notes: Attempting to load instance segmentation model: assets/models/isApril4.tflite");
    try {
      await widget.vision.loadYoloModel(
        labels: 'assets/models/isApril4.txt',
        modelPath: 'assets/models/isApril4.tflite',
        modelVersion: "yolov8seg",
        quantization: false,
        numThreads: 2,
        useGpu: true,
      );
      print("Log Notes: Instance segmentation model loaded successfully");
      setState(() {
        isLoaded = true;
      });
    } catch (e) {
      print("Log Notes: Failed to load instance segmentation model: $e");
      // You might want to add fallback handling here as well
      setState(() {
        isLoaded = true; // Still set to true to avoid infinite loading state
      });
    }
  }

// Modify the yoloInsSegOnImage method to use the original (color) image for processing
  Future<void> yoloInsSegOnImage() async {
    setState(() {
      isProcessing = true;
    });

    yoloResults.clear();
    final byte =
        widget.originalImageBytes; // Use original image for segmentation

    // Resize the image to match the model input
    final image = await decodeImageFromList(byte);
    imageHeight = image.height;
    imageWidth = image.width;

    // Run YOLOv8 on the original image
    final result = await widget.vision.yoloOnImage(
      bytesList: byte,
      imageHeight: imageHeight,
      imageWidth: imageWidth,
      iouThreshold: 0.5,
      confThreshold: 0.4,
      classThreshold: 0.5,
    );

    setState(() {
      isProcessing = false; // Mark processing as finished
      yoloResults = result;

      // Add logging for recognized classes
      if (yoloResults.isNotEmpty) {
        // Create a set to store unique class names
        Set<String> recognizedClasses = {};

        // Collect all unique class names
        for (var detection in yoloResults) {
          recognizedClasses.add(detection['tag']);
        }

        // Log the recognized classes
        print(
            "Log Notes: Classes recognized by the model: ${recognizedClasses.toList()}");

        // Optional: Log with confidence scores
        print("Log Notes: Classes with confidence scores:");
        for (var detection in yoloResults) {
          print(
              "  - ${detection['tag']}: ${(detection['box'][4] * 100).toStringAsFixed(1)}%");
        }
      } else {
        print("Log Notes: No classes recognized by the model");
      }

      if (yoloResults.isEmpty) {
        // Delay the alert to ensure the UI updates first
        Future.delayed(Duration.zero, () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              _audioPlayer.play(AssetSource("sounds/error.mp3"));
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                title: Center(
                  child: Text(
                    LocalizationService.translate('No Recyclable Part '),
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
                    // Add your image here
                    Image.asset(
                      'assets/images/default/loginError.png',
                      width: 70,
                      height: 70,
                    ),
                    const SizedBox(
                        height: 16), // Add spacing between image and text
                    Text(
                      LocalizationService.translate('no_recyclable_segment'),
                      style: GoogleFonts.urbanist(
                        textStyle: const TextStyle(fontSize: 16.0),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Scanner(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lightColorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 20),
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
              );
            },
          );
        });
      }

      // Update the AppBar title with the most confident detected material
      if (yoloResults.isNotEmpty) {
        // Sort by confidence and take the most confident result
        yoloResults.sort((a, b) => b['box'][4].compareTo(a['box'][4]));
        detectedLabel = yoloResults.first['tag'] + " Detected";
      } else {
        detectedLabel = "No Material Detected";
      }
    });
  }

  List<Widget> instanceSegmentationBoundingBoxes(Size screen) {
    if (yoloResults.isEmpty) return [];

    double factorX = screen.width / imageWidth;
    double imgRatio = imageWidth / imageHeight;
    double newWidth = imageWidth * factorX;
    double newHeight = newWidth / imgRatio;
    double factorY = newHeight / imageHeight;
    double pady = (screen.height - newHeight) / 2;

    // Log scaling factors for debugging
    print(
        "Log Notes: Screen scaling - factorX: $factorX, factorY: $factorY, pady: $pady");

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

    // Get the highlighted box coordinates
    double highlightLeft = widget.boxCoordinates[0] * factorX;
    double highlightTop = widget.boxCoordinates[1] * factorY + pady - 60;
    double highlightRight = widget.boxCoordinates[2] * factorX;
    double highlightBottom = widget.boxCoordinates[3] * factorY + pady - 60;

    // Log highlight area for debugging
    print(
        "Log Notes: Highlight area - Left: $highlightLeft, Top: $highlightTop, Right: $highlightRight, Bottom: $highlightBottom");

    Map<String, List<Map<String, dynamic>>> classMap = {};

    // Group detected objects by class
    for (var result in yoloResults) {
      String tag = result['tag'];
      if (!classMap.containsKey(tag)) {
        classMap[tag] = [];
      }
      classMap[tag]!.add(result);
    }

    // Log how many instances of each class we found
    classMap.forEach((tag, instances) {
      print("Log Notes: Found ${instances.length} instances of $tag");
    });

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

        // Log each bounding box position
        print(
            "Log Notes: $tag box $i - Left: $left, Top: $top, Width: $width, Height: $height");

        // Check if the label overlaps with the highlighted area (less strict than containment)
        bool overlapsHighlight = !(left > highlightRight ||
            left + width < highlightLeft ||
            top > highlightBottom ||
            top + height < highlightTop);

        print(
            "Log Notes: $tag box $i overlaps highlight area: $overlapsHighlight");

        // Skip if doesn't overlap with highlighted area
        if (!overlapsHighlight) {
          print(
              "Log Notes: Skipping $tag box $i as it doesn't overlap with highlight area");
          continue;
        }

        // Add bounding box widget
        boundingBoxes.add(Positioned(
          left: left,
          top: top,
          width: width,
          height: height,
          child: GestureDetector(
            onTap: () {
              // Navigate to MaterialDetected when a bounding box is tapped
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MaterialDetected(
                    tag: result['tag'],
                    confidence: result['box'][4],
                  ),
                ),
              );
            },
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

        // Add label with confidence score
        double fontSize = (width * 0.08).clamp(10.0, 18.0);
        labels.add(Positioned(
          left: left,
          top: top - 20, // Position the label above the bounding box
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MaterialDetected(
                    tag: result['tag'],
                    confidence: result['box'][4],
                  ),
                ),
              );
            },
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
                    // "${_getNameFromTag(tag)} ${(result['box'][4] * 100).toStringAsFixed(0)}%",
                    "${_getNameFromTag(tag)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.0,
                      fontWeight: FontWeight.bold,
                    ),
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

    // Log how many elements we're adding to UI
    print(
        "Log Notes: Adding ${boundingBoxes.length} boxes and ${labels.length} labels to UI");

    // Combine bounding boxes and labels
    return [...boundingBoxes, ...labels];
  }
}
