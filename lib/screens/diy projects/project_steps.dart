import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/navigation.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'dart:math'; // For generating random numbers
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import 'package:flutter_tts/flutter_tts.dart';

class ProjectSteps extends StatefulWidget {
  final String projectId;
  final String projectName;
  final int initialStepIndex;

  ProjectSteps({
    required this.projectId,
    required this.projectName,
    required this.initialStepIndex,
  });

  @override
  _ProjectStepsState createState() => _ProjectStepsState();
}

enum TtsState { playing, stopped, paused, continued }

class _ProjectStepsState extends State<ProjectSteps> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
      GlobalKey<ScaffoldState>(); // Key for scaffold
  int currentStepIndex = 0;
  List<String> steps = [];
  List<String> stepsTitle = [];
  List<String> demoImages = [];
  String projectName = 'Project Steps';
  String projectImage = 'https://via.placeholder.com/150';
  List<bool> stepsDone = [];
  final AudioPlayer _audioPlayer = AudioPlayer();

  // For text to speech
  late FlutterTts flutterTts;
  String? language;
  String? engine;
  double volume = 0.8; // Fixed volume as requested
  double pitch = 1.0; // Fixed pitch as requested
  double rate = 0.5; // Fixed rate as requested
  bool isCurrentLanguageInstalled = false;

  @override
  void initState() {
    super.initState();
    _loadUserProgress();
    _fetchProjectInfo(); // Fetch project name and image;
    initTts();
    LocalizationService.addLi(() {
      _setLanguageBasedOnLocalization();
    });
  }

  TtsState ttsState = TtsState.stopped;

  bool get isPlaying => ttsState == TtsState.playing;
  bool get isStopped => ttsState == TtsState.stopped;
  bool get isPaused => ttsState == TtsState.paused;
  bool get isContinued => ttsState == TtsState.continued;
  bool get isAndroid => !kIsWeb && Platform.isAndroid;
  bool get isWindows => !kIsWeb && Platform.isWindows;
  bool get isWeb => kIsWeb;

  dynamic initTts() {
    flutterTts = FlutterTts();

    _setAwaitOptions();
    _setLanguageBasedOnLocalization(); // Add this line

    // Add this to get languages immediately
    flutterTts.getLanguages.then((languages) {
      print("Available languages: $languages");
    });

    if (isAndroid) {
      _getDefaultEngine();
      _getDefaultVoice();
      // Set fixed engine value for Android
      flutterTts.setEngine("com.google.android.tts");
      engine = "com.google.android.tts";
    }

    flutterTts.setStartHandler(() {
      setState(() {
        print("Playing");
        ttsState = TtsState.playing;
      });
    });

    flutterTts.setCompletionHandler(() {
      setState(() {
        print("Complete");
        ttsState = TtsState.stopped;
      });
    });

    flutterTts.setCancelHandler(() {
      setState(() {
        print("Cancel");
        ttsState = TtsState.stopped;
      });
    });

    flutterTts.setPauseHandler(() {
      setState(() {
        print("Paused");
        ttsState = TtsState.paused;
      });
    });

    flutterTts.setContinueHandler(() {
      setState(() {
        print("Continued");
        ttsState = TtsState.continued;
      });
    });

    flutterTts.setErrorHandler((msg) {
      setState(() {
        print("error: $msg");
        ttsState = TtsState.stopped;
      });
    });
  }

  void _setLanguageBasedOnLocalization() async {
    // Check current localization
    String currentLang = LocalizationService.getCurrentLanguage();
    print("Current language: $currentLang");

    // Set the language based on localization
    if (currentLang == 'tagalog') {
      try {
        // Get available languages
        var languages = await flutterTts.getLanguages;
        print("Available languages: $languages");

        // Filipino language codes to try
        var filipinoLanguageCodes = ['fil-PH', 'fil', 'tl-PH', 'tl'];
        String? selectedLanguage;

        // Find first available Filipino language
        for (var code in filipinoLanguageCodes) {
          if (languages.contains(code)) {
            selectedLanguage = code;
            print("Found Filipino language code: $code");
            break;
          }
        }

        if (selectedLanguage != null) {
          // Check if language is installed (Android only)
          if (isAndroid) {
            bool isInstalled =
                await flutterTts.isLanguageInstalled(selectedLanguage) ?? false;
            print("Is $selectedLanguage installed: $isInstalled");

            if (isInstalled) {
              language = selectedLanguage;
              await flutterTts.setLanguage(language!);
              print("Successfully set language to $language");
            } else {
              // If not installed, fall back to English
              language = 'en-US';
              await flutterTts.setLanguage(language!);
              print("Filipino language not installed, falling back to English");
            }
          } else {
            // For iOS and other platforms, just try setting it
            language = selectedLanguage;
            await flutterTts.setLanguage(language!);
            print("Set language to $language (non-Android device)");
          }
        } else {
          // No Filipino language found, fall back to English
          language = 'en-US';
          await flutterTts.setLanguage(language!);
          print("No Filipino language variant found, falling back to English");
        }
      } catch (e) {
        print("Error setting language: $e");
        language = 'en-US';
        await flutterTts.setLanguage(language!);
      }
    } else {
      language = 'en-US';
      await flutterTts.setLanguage(language!);
      print("Set language to English (en-US)");
    }
  }

  Future<void> _getDefaultEngine() async {
    var engine = await flutterTts.getDefaultEngine;
    if (engine != null) {
      print(engine);
    }
  }

  Future<void> _getDefaultVoice() async {
    var voice = await flutterTts.getDefaultVoice;
    if (voice != null) {
      print(voice);
    }
  }

  Future<void> _speak() async {
    try {
      print("TTS: Starting speech attempt");
      await flutterTts.setVolume(volume);
      await flutterTts.setSpeechRate(rate);
      await flutterTts.setPitch(pitch);

      if (steps.isNotEmpty) {
        String currentStepText = steps[currentStepIndex];
        print(
            "TTS: Attempting to speak text: ${currentStepText.substring(0, min(50, currentStepText.length))}...");

        var result = await flutterTts.speak(currentStepText);
        print("TTS: Speak result: $result");
      } else {
        print("TTS: Error - steps list is empty");
      }
    } catch (e) {
      print("TTS ERROR: $e");
      setState(() => ttsState = TtsState.stopped);
    }
  }

  Future<void> _setAwaitOptions() async {
    await flutterTts.awaitSpeakCompletion(true);
  }

  Future<void> _stop() async {
    var result = await flutterTts.stop();
    if (result == 1) setState(() => ttsState = TtsState.stopped);
  }

  Future<void> _pause() async {
    var result = await flutterTts.pause();
    if (result == 1) setState(() => ttsState = TtsState.paused);
  }

  @override
  void dispose() {
    super.dispose();
    flutterTts.stop();
  }

  final List<String> messages = [
    "Good job! You're done with Step %d!",
    "Awesome! You completed Step %d! You may proceed to the next step.",
    "Nice work! Step %d is finished!",
    "Well done! You've completed Step %d!",
    "Fantastic! You nailed Step %d!"
  ];

  Future<void> _fetchProjectInfo() async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('DIY Projects')
          .doc(widget.projectId)
          .get();

      if (snapshot.exists) {
        var projectData = snapshot.data() as Map<String, dynamic>;
        setState(() {
          projectName = projectData['name'] ?? 'Project Steps';
          projectImage =
              projectData['image'] ?? 'https://via.placeholder.com/150';
        });
      }
    } catch (e) {
      print('Error fetching project info: $e');
    }
  }

  Future<void> _loadUserProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userId = user.uid;

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('Continue On-Going Projects')
          .where('userId', isEqualTo: userId)
          .where('name', isEqualTo: widget.projectName)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        var savedData = querySnapshot.docs.first.data() as Map<String, dynamic>;
        setState(() {
          currentStepIndex =
              savedData['progressStep'] ?? widget.initialStepIndex;
        });
      } else {
        setState(() {
          currentStepIndex = widget.initialStepIndex;
        });
      }

      _fetchProjectSteps();
    }
  }

  Future<void> _fetchProjectSteps() async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('DIY Projects')
          .doc(widget.projectId)
          .get();

      if (snapshot.exists) {
        var projectData = snapshot.data() as Map<String, dynamic>;

        // Check if the current language is Tagalog
        bool isTagalog = LocalizationService.getCurrentLanguage() == 'tagalog';

        setState(() {
          // Use filSteps and filStepsTitle if language is Tagalog and those fields exist
          steps = List<String>.from(isTagalog && projectData['filSteps'] != null
              ? projectData['filSteps']
              : projectData['steps'] ?? []);

          stepsTitle = List<String>.from(
              isTagalog && projectData['filStepsTitle'] != null
                  ? projectData['filStepsTitle']
                  : projectData['stepsTitle'] ?? []);

          demoImages = List<String>.from(projectData['demo'] ?? []);
          projectName = projectData['name'] ?? 'Project Steps';

          // Initialize the stepsDone list with false for each step
          stepsDone = List<bool>.filled(steps.length, false);
        });

        // Fetch the finished steps for the user
        await _fetchFinishedSteps();
      } else {
        setState(() {
          steps = ['Project steps not found.'];
          demoImages = ['https://via.placeholder.com/150'];
        });
      }
    } catch (e) {
      setState(() {
        steps = ['Error fetching project steps.'];
        demoImages = ['https://via.placeholder.com/150'];
      });
    }
  }

  List<int> finishedSteps = [];

  Future<void> _fetchFinishedSteps() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userId = user.uid;

      try {
        // Fetch user's project data from 'Continue On-Going Projects'
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('Continue On-Going Projects')
            .where('userId', isEqualTo: userId)
            .where('name', isEqualTo: projectName)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          var savedData =
              querySnapshot.docs.first.data() as Map<String, dynamic>;
          setState(() {
            // Convert finishedSteps to a list of integers
            finishedSteps = List<int>.from(savedData['finishedSteps']
                    ?.map((step) => int.tryParse(step.toString()) ?? 0) ??
                []);
          });
        }
      } catch (e) {
        print('Error fetching finished steps: $e');
      }
    }
  }

  Future<void> _showSaveProgressDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible:
          false, // Prevent dismissing the dialog by tapping outside
      builder: (BuildContext context) {
        _audioPlayer.play(AssetSource("sounds/error.mp3"));
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          elevation: 10,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Save icon
              Image.asset(
                'assets/images/default/save.png',
                height: 100.0,
                width: 100.0,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20.0),
              // Title text
              Text(
                LocalizationService.translate('save_progress'),
                textAlign: TextAlign.center,
                style: GoogleFonts.urbanist(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 22.0,
                ),
              ),
            ],
          ),
          content: Text(
            LocalizationService.translate('do_you_want_to_save'),
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              color: Colors.grey[800],
              fontSize: 16.0,
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: <Widget>[
            // Cancel button
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.redAccent, width: 2.0),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 10.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Text(
                LocalizationService.translate('cancel'),
                style: GoogleFonts.urbanist(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w500,
                  fontSize: 16.0,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
            // Save button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 10.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Text(
                LocalizationService.translate('save'),
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                ),
              ),
              onPressed: () async {
                await _saveProgress();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Navigation(),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userId = user.uid;
      final projectName = await _getProjectName(widget.projectId);
      final projectImage = await _getProjectImage(widget.projectId);

      if (projectName != null) {
        // Check if the project exists in 'Past Completed Projects' and delete it if it does
        QuerySnapshot pastCompletedProjectsSnapshot = await FirebaseFirestore
            .instance
            .collection('Past Completed Projects')
            .where('userId', isEqualTo: userId)
            .where('name', isEqualTo: projectName)
            .get();

        if (pastCompletedProjectsSnapshot.docs.isNotEmpty) {
          // If the project exists in 'Past Completed Projects', delete it
          await FirebaseFirestore.instance
              .collection('Past Completed Projects')
              .doc(pastCompletedProjectsSnapshot.docs.first.id)
              .delete();
        }

        // Check if the project already exists in 'Continue On-Going Projects'
        QuerySnapshot continueOngoingProjectsSnapshot = await FirebaseFirestore
            .instance
            .collection('Continue On-Going Projects')
            .where('userId', isEqualTo: userId)
            .where('name', isEqualTo: projectName)
            .get();

        if (continueOngoingProjectsSnapshot.docs.isNotEmpty) {
          // Update the existing progress and add timestamp
          await FirebaseFirestore.instance
              .collection('Continue On-Going Projects')
              .doc(continueOngoingProjectsSnapshot.docs.first.id)
              .update({
            'progressStep': currentStepIndex,
            'image': projectImage,
            'savedAt': FieldValue.serverTimestamp(), // Add saved timestamp
          });
        } else {
          // Create a new record in 'Continue On-Going Projects' with timestamp
          await FirebaseFirestore.instance
              .collection('Continue On-Going Projects')
              .doc('${userId}_${widget.projectId}')
              .set({
            'userId': userId,
            'name': projectName,
            'progressStep': currentStepIndex,
            'image': projectImage,
            'savedAt': FieldValue.serverTimestamp(), // Add saved timestamp
          });
        }
      }
    }
  }

  Future<String?> _getProjectName(String projectId) async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('DIY Projects')
          .doc(projectId)
          .get();

      if (snapshot.exists) {
        var projectData = snapshot.data() as Map<String, dynamic>;
        return projectData['name'] as String?;
      }
    } catch (e) {
      print('Error fetching project name: $e');
    }
    return null;
  }

  Future<String?> _getProjectImage(String projectId) async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('DIY Projects')
          .doc(projectId)
          .get();

      if (snapshot.exists) {
        var projectData = snapshot.data() as Map<String, dynamic>;
        return projectData['image'] as String?;
      }
    } catch (e) {
      print('Error fetching project image: $e');
    }
    return null;
  }

  void _nextStep() async {
    if (currentStepIndex < steps.length - 1) {
      setState(() {
        currentStepIndex++;
      });
    } else {
      await _markAsCompleted();
    }
  }

  void _previousStep() {
    if (currentStepIndex > 0) {
      setState(() {
        currentStepIndex--;
      });
    }
  }

  Future<void> _markAsCompleted() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userId = user.uid;
      final projectName = await _getProjectName(widget.projectId);
      final projectImage = await _getProjectImage(widget.projectId);

      if (projectName != null && projectImage != null) {
        // Save project completion in 'Past Completed Projects' with completion timestamp
        await FirebaseFirestore.instance
            .collection('Past Completed Projects')
            .doc('${userId}_${widget.projectId}')
            .set({
          'userId': userId,
          'name': projectName,
          'image': projectImage,
          'completedAt':
              FieldValue.serverTimestamp(), // Add completed timestamp
        });

        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('Continue On-Going Projects')
            .where('userId', isEqualTo: userId)
            .where('name', isEqualTo: projectName)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          await FirebaseFirestore.instance
              .collection('Continue On-Going Projects')
              .doc(querySnapshot.docs.first.id)
              .delete();
        }

        showDialog(
          context: context,
          barrierDismissible:
              false, // Prevent dismissing the dialog by tapping outside
          builder: (context) {
            _audioPlayer.play(AssetSource("sounds/success.mp3"));
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              elevation: 10,
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Project completed image
                  Image.asset(
                    'assets/images/default/project_completed.png',
                    height: 100.0,
                    width: 100.0,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 15.0),
                  // Title text
                  Text(
                    LocalizationService.translate('project_completed'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.urbanist(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 22.0,
                    ),
                  ),
                ],
              ),
              content: Text(
                LocalizationService.translate('you_have_completed_the_project'),
                textAlign: TextAlign.center,
                style: GoogleFonts.urbanist(
                  color: Colors.grey[800],
                  fontSize: 16.0,
                ),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: lightColorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30.0, vertical: 10.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Navigation(),
                      ),
                    );
                  },
                  child: Text(
                    LocalizationService.translate('ok'),
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
    }
  }

  void _showRandomCompliment(int stepIndex) {
    // Generate a random index to pick a compliment
    Random random = Random();
    int messagesIndex = random.nextInt(messages.length);
    String message = messages[messagesIndex];

    // Show the compliment
    String messageText = message.replaceFirst("%d", (stepIndex + 1).toString());
    showDialog<void>(
      context: context,
      barrierDismissible:
          false, // Prevent dismissing the dialog by tapping outside
      builder: (BuildContext context) {
        // Path to the completed project image

        _audioPlayer.play(AssetSource("sounds/success.mp3"));
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          elevation: 10,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image for the completed step
              Image.asset(
                'assets/images/default/project_completed.png',
                height: 120.0,
                width: 120.0,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20.0),
              Text(
                LocalizationService.translate('step_completed'),
                textAlign: TextAlign.center,
                style: GoogleFonts.urbanist(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20.0,
                ),
              ),
            ],
          ),
          content: Text(
            messageText,
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              color: Colors.grey[800],
              fontSize: 16.0,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 10.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Text(
                LocalizationService.translate('ok'),
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _markStepAsDone(int stepIndex) async {
    setState(() {
      stepsDone[stepIndex] = true; // Mark the current step as done
      finishedSteps.add(stepIndex); // Add the step index to finishedSteps list
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userId = user.uid;

      try {
        // Fetch the document in 'Continue On-Going Projects'
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('Continue On-Going Projects')
            .where('userId', isEqualTo: userId)
            .where('name', isEqualTo: projectName)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          DocumentReference projectDoc = querySnapshot.docs.first.reference;

          // Update the finishedSteps array with the new stepIndex if it’s not already included
          await projectDoc.update({
            'finishedSteps': FieldValue.arrayUnion([stepIndex]),
          });
        } else {
          // No record found, save progress first
          await _saveProgress();
        }
      } catch (e) {
        print('Error updating finished steps: $e');
      }
    }

    // Show a random compliment when the step is done
    _showRandomCompliment(stepIndex);

    // Check if it's the last step
    if (stepIndex == steps.length - 1) {
      // Perform completion action
      await _markAsCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(85.0),
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 25.0),
              child: Text(
                projectName,
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    color: const Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: Icon(Icons.arrow_back,
                  color: const Color.fromARGB(255, 0, 0, 0)),
              onPressed: () {
                // Check if any step has been marked as done
                if (stepsDone.contains(true)) {
                  _showSaveProgressDialog(); // Show the save progress dialog if any step is done
                } else {
                  Navigator.of(context)
                      .pop(); // Just navigate back if no steps are done
                }
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(top: 25.0, right: 8.0),
                child: IconButton(
                  icon: Icon(Icons.checklist,
                      color: const Color.fromARGB(255, 0, 0, 0)),
                  onPressed: () {
                    _scaffoldKey.currentState
                        ?.openEndDrawer(); // Open end drawer
                  },
                ),
              ),
            ],
            centerTitle: true,
            elevation: 0,
          )),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header with full-width image
            Stack(
              children: [
                Container(
                  height:
                      200, // Increased height for a better header appearance
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(projectImage),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.6),
                        Colors.transparent
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  padding: EdgeInsets.all(16),
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    projectName,
                    style: GoogleFonts.urbanist(
                      textStyle: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    softWrap: true, // Allows the text to wrap
                  ),
                ),
              ],
            ),
            // List of steps
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 0.0),
              child: Column(
                children: steps.asMap().entries.map((entry) {
                  int index = entry.key;
                  int num = index + 1;
                  bool isStepDone = finishedSteps
                      .contains(index); // Check if the step is done
                  return ListTile(
                    tileColor: index == currentStepIndex
                        ? lightColorScheme.primary
                            .withOpacity(0.2) // Highlight current step
                        : null, // Default color for other steps
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Step ${num}: ${stepsTitle[index]}',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: index == currentStepIndex
                                  ? FontWeight.bold
                                  : null,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.visible,
                            softWrap: true,
                          ),
                        ),
                        if (isStepDone)
                          Icon(
                            Icons.check_circle,
                            color: lightColorScheme.primary,
                          ),
                      ],
                    ),

                    onTap: () {
                      Navigator.of(context).pop();
                      setState(() {
                        currentStepIndex = index;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
      body: steps.isEmpty
          ? Center(
              child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(lightColorScheme.primary),
            ))
          : Column(
              children: [
                SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    height: 12.0,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.0),
                      child: LinearProgressIndicator(
                        value: (currentStepIndex + 1) / steps.length,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          lightColorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Step ',
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: '${currentStepIndex + 1}',
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: ' of ${steps.length}',
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            stepsTitle[currentStepIndex],
                            style: GoogleFonts.urbanist(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16.0),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20.0),
                            child: Image.network(
                              demoImages[currentStepIndex],
                              fit: BoxFit.fill,
                              height: 200,
                              width: MediaQuery.of(context).size.width * 0.85,
                            ),
                          ),
                          SizedBox(height: 16.0),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 18.0),
                            child: Align(
                              alignment: Alignment.center,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.85,
                                ),
                                child: Text(
                                  steps[currentStepIndex],
                                  style: GoogleFonts.urbanist(
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Buttons aligned vertically at the bottom
                _btnSection(),
                SizedBox(height: 16.0),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Previous button as a clickable icon
                      IconButton(
                        icon: Icon(
                          Icons.arrow_circle_left_outlined,
                          color: currentStepIndex == 0
                              ? Colors.grey
                              : lightColorScheme.primary, // Toggle icon color
                        ),
                        iconSize: 36.0, // Size of the icon
                        onPressed: currentStepIndex == 0
                            ? null
                            : _previousStep, // Disable on the first step
                      ),

                      // 'Mark as Done' button with fixed width and icon
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          fixedSize: Size(250, 50), // Fixed width and height
                          side: BorderSide(
                            color: finishedSteps.contains(currentStepIndex)
                                ? lightColorScheme.primary
                                : lightColorScheme
                                    .primary, // Keep the same color in both states
                            width: 2.0,
                          ),
                          backgroundColor: finishedSteps
                                  .contains(currentStepIndex)
                              ? lightColorScheme.primary
                              : Colors
                                  .white, // Background color changes if step is done
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          shadowColor: Colors.grey.withOpacity(0.5),
                          elevation: 2,
                        ),
                        icon: Icon(
                          finishedSteps.contains(currentStepIndex)
                              ? Icons
                                  .check_circle // Icon changes to check_circle when done
                              : Icons.check, // Default check icon
                          color: finishedSteps.contains(currentStepIndex)
                              ? Colors.white // White when done
                              : lightColorScheme.primary, // Color when not done
                        ),
                        label: Text(
                          finishedSteps.contains(currentStepIndex)
                              ? LocalizationService.translate(
                                  'done') // Text when the step is marked as done
                              : LocalizationService.translate(
                                  'mark_as_done'), // Text when the step is not done
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: finishedSteps.contains(currentStepIndex)
                                ? Colors.white
                                : lightColorScheme
                                    .primary, // Toggle text color based on state
                          ),
                        ),
                        onPressed: () {
                          // If the step is not done, mark it as done
                          if (!finishedSteps.contains(currentStepIndex)) {
                            _markStepAsDone(currentStepIndex);
                          }
                        },
                      ),

                      // Next button as a clickable icon
                      IconButton(
                        icon: Icon(
                          Icons.arrow_circle_right_outlined,
                          color: (currentStepIndex < steps.length - 1 &&
                                  finishedSteps.contains(currentStepIndex))
                              ? lightColorScheme.primary
                              : Colors
                                  .grey, // Disable color if the step is not marked as done
                        ),
                        iconSize: 36.0, // Size of the icon
                        onPressed: (currentStepIndex < steps.length - 1 &&
                                finishedSteps.contains(currentStepIndex))
                            ? _nextStep
                            : null, // Disable the button if the step is not done
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20), // Add spacing at the bottom
              ],
            ),
    );
  }

  Widget _btnSection() {
    return Container(
      padding: EdgeInsets.only(top: 50.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildCircleButton(
              lightColorScheme.primary, Icons.play_arrow, _speak),
          _buildCircleButton(lightColorScheme.primary, Icons.stop, _stop),
          _buildCircleButton(lightColorScheme.primary, Icons.pause, _pause),
        ],
      ),
    );
  }

  Widget _buildCircleButton(Color color, IconData icon, Function func) {
    return ElevatedButton(
      onPressed: () => func(),
      style: ElevatedButton.styleFrom(
        shape: CircleBorder(),
        padding: EdgeInsets.all(8),
        backgroundColor: color,
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: 18,
      ),
    );
  }
}
