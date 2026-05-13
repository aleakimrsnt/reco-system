import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ForgotPassword(),
    );
  }
}

class ForgotPassword extends StatefulWidget {
  @override
  _ForgotPasswordState createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController _emailController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AudioPlayer _audioPlayer = AudioPlayer();

  void _sendResetLink() async {
    String email = _emailController.text.trim();

    if (email.isEmpty) {
      _audioPlayer
          .play(AssetSource("sounds/error.mp3")); // Play sound immediately
      _showAlertDialog(
        title: LocalizationService.translate('error'),
        content: LocalizationService.translate('please_enter_your_email'),
      );
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _audioPlayer
          .play(AssetSource("sounds/success.mp3")); // Play sound immediately
      _showAlertDialog(
        title: LocalizationService.translate('success'),
        content: LocalizationService.translate('email_sent'),
      );
    } catch (e) {
      String errorMessage = '';

      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'invalid-email':
            errorMessage = LocalizationService.translate('invalid_email');
            break;
          case 'user-not-found':
            errorMessage = LocalizationService.translate('user_not_found');
            break;
          default:
            errorMessage = LocalizationService.translate('error_message');
        }
      } else {
        errorMessage = LocalizationService.translate('error_message');
      }

      _audioPlayer
          .play(AssetSource("sounds/error.mp3")); // Play sound immediately
      _showAlertDialog(
        title: LocalizationService.translate('error'),
        content: errorMessage,
      );
    }
  }

  void _showAlertDialog({
    required String title,
    required String content,
    String? sound,
  }) async {
    // Play the sound asynchronously before showing the dialog
    if (sound != null) {
      try {
        await _audioPlayer.play(AssetSource(sound));
      } catch (e) {
        print('Error playing sound: $e');
      }
    }

    // Show the alert dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style:
                GoogleFonts.urbanist(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          content: Text(
            content,
            style: GoogleFonts.urbanist(fontSize: 16),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                LocalizationService.translate('ok'),
                style: GoogleFonts.urbanist(color: lightColorScheme.primary),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocalizationService.translate('forgot_password'),
          style: GoogleFonts.urbanist(
            textStyle: TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ),
        backgroundColor: lightColorScheme.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              LocalizationService.translate('enter_email_to_reset'),
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: LocalizationService.translate('email'),
                hintText: LocalizationService.translate('enter_your_email'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _sendResetLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                LocalizationService.translate('send_reset_link'),
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
