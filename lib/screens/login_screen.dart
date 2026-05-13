import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:reco_system/screens/forget_passsword.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/screens/signup_screen.dart';
import 'package:reco_system/screens/navigation.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:reco_system/screens/services/auth_services.dart' as AuthHelper;
import 'package:audioplayers/audioplayers.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print("Login Successful: ${userCredential.user?.uid}");
    } catch (e) {
      print("Login Failed: $e");
      throw Exception("Login failed: $e");
    }
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final _formSignInKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool _obscurePassword = true; // Track password visibility
  final FocusNode _passwordFocusNode = FocusNode();

  String? emailError;
  String? passwordError;
  final GoogleSignIn googleSignIn = GoogleSignIn();
  final _authService = AuthHelper.AuthService();

  void _clearErrorMessages() {
    setState(() {
      emailError = null;
      passwordError = null;
    });
  }

  Future<void> _updateFcmToken() async {
    try {
      // Get the currently signed-in user
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Get the latest FCM token
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null) return;

      // Update Firestore document where document ID matches the user's UID
      await FirebaseFirestore.instance
          .collection('Users Credentials')
          .doc(user.uid)
          .set(
        {'fcmToken': fcmToken},
        SetOptions(merge: true), // Ensures only the `fcmToken` field is updated
      );

      print('FCM Token updated successfully.');
    } catch (e) {
      print('Error updating FCM Token: $e');
    }
  }

  void _handleLogin() async {
    setState(() {
      emailError = emailController.text.isEmpty
          ? LocalizationService.translate('please_enter_your_email')
          : null;
      passwordError = passwordController.text.isEmpty
          ? LocalizationService.translate('please_enter_your_password')
          : null;
    });

    if (emailError == null && passwordError == null) {
      try {
        await _authService.signInWithEmailAndPassword(
          emailController.text,
          passwordController.text,
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => Navigation()),
          (Route<dynamic> route) => false, // Corrected predicate function
        );

        await _updateFcmToken(); // Call _updateFcmToken separately if needed
      } catch (e) {
        // Check if the error is "unverified_email"
        String errorMessage = e.toString();
        if (errorMessage.contains('unverified_email')) {
          errorMessage = LocalizationService.translate('unverified_email');
        } else if (errorMessage.contains('invalid-credential')) {
          errorMessage = LocalizationService.translate('invalid_credential');
        } else if (errorMessage.contains('invalid-email')) {
          errorMessage = LocalizationService.translate('invalid_email');
        }
        _showLoginErrorDialog(
            errorMessage); // Pass the customized error message here
      }
    }
  }

  @override
  void dispose() {
    _passwordFocusNode.dispose(); // Dispose the focus node
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return true;
      },
      child: Scaffold(
        body: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.5,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/default/loginBg.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Column(
              children: [
                const Expanded(
                  flex: 2,
                  child: SizedBox(height: 5),
                ),
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(25.0, 50.0, 25.0, 20.0),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(60.0),
                        topRight: Radius.circular(60.0),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey,
                          offset: Offset(0, 5),
                          blurRadius: 6.0,
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formSignInKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              LocalizationService.translate('login'),
                              style: GoogleFonts.urbanist(
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Color.fromARGB(255, 7, 3, 3),
                                ),
                              ),
                            ),
                            const SizedBox(height: 5.0),
                            buildTextField(
                              labelText: 'Email',
                              hintText:
                                  LocalizationService.translate('enter_email'),
                              icon: Icons.email,
                              controller: emailController,
                              onChanged: (_) => _clearErrorMessages(),
                            ),
                            if (emailError != null)
                              _buildValidationItem(emailError!),
                            const SizedBox(height: 5.0),
                            buildTextField(
                              labelText: 'Password',
                              hintText: LocalizationService.translate(
                                  'enter_password'),
                              icon: Icons.key_rounded,
                              obscureText: true,
                              focusNode: _passwordFocusNode,
                              controller: passwordController,
                              onChanged: (_) => _clearErrorMessages(),
                            ),
                            if (passwordError != null)
                              _buildValidationItem(passwordError!),
                            const SizedBox(height: 8.0),
                            SizedBox(
                              width: double.infinity,
                              height: 35,
                              child: ElevatedButton(
                                onPressed: _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: lightColorScheme.primary,
                                  elevation: 6,
                                  shadowColor: Colors.grey,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                  ),
                                ),
                                child: Text(
                                  LocalizationService.translate('login'),
                                  style: GoogleFonts.urbanist(
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15.0),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => ForgotPassword()),
                                );
                              },
                              child: Text(
                                LocalizationService.translate(
                                    'forgot_password'),
                                style: GoogleFonts.urbanist(
                                  textStyle: TextStyle(
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: lightColorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 11.0),
                            Divider(
                                color: Colors.black,
                                thickness: 0.5,
                                height: 14),
                            Text(
                              LocalizationService.translate(
                                  'havent_registered_yet'),
                              style: GoogleFonts.urbanist(
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color.fromARGB(255, 0, 0, 0),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 35,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            const SignUpScreen()),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                    side: BorderSide(
                                        color: lightColorScheme.primary),
                                  ),
                                ),
                                child: Text(
                                  LocalizationService.translate('sign_up'),
                                  style: GoogleFonts.urbanist(
                                    textStyle: TextStyle(
                                      fontSize: 15,
                                      color: lightColorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLoginErrorDialog(String errorMessage) {
    _audioPlayer.play(AssetSource("sounds/error.mp3"));
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          contentPadding: const EdgeInsets.all(30.0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/default/loginError.png',
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 15),
              Text(
                LocalizationService.translate('login_failed'),
                style: GoogleFonts.urbanist(
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                errorMessage, // Show the dynamic error message here
                style: GoogleFonts.urbanist(
                  textStyle: const TextStyle(fontSize: 16, color: Colors.black),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
              ),
              child: Text(
                LocalizationService.translate('try_again'),
                style: GoogleFonts.urbanist(
                  textStyle: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildValidationItem(String text) {
    return Row(
      children: [
        Icon(Icons.error, color: Colors.red),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.urbanist(
            textStyle: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildTextField({
    required String labelText,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    required TextEditingController controller,
    FocusNode? focusNode,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.6),
              offset: Offset(0, 2),
              blurRadius: 3.0,
            ),
          ],
        ),
        child: TextFormField(
          controller: controller,
          obscureText: obscureText ? _obscurePassword : false,
          focusNode: focusNode, // Attach the focus node
          onChanged: (value) {
            if (onChanged != null) {
              onChanged(value);
            }
          },
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
            prefixIcon: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Icon(icon, size: 14, color: lightColorScheme.primary),
            ),
            suffixIcon: obscureText && (focusNode?.hasFocus ?? false)
                ? IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: lightColorScheme.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.white, width: 1.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.white, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide:
                  BorderSide(color: lightColorScheme.primary, width: 1.0),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(16.0),
            labelStyle: GoogleFonts.urbanist(
              textStyle: const TextStyle(
                  fontSize: 15, color: Color.fromARGB(255, 0, 0, 0)),
            ),
          ),
        ),
      ),
    );
  }
}
