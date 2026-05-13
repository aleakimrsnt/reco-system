import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/login_screen.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:reco_system/screens/services/auth_services.dart' as AuthHelper;
import 'package:audioplayers/audioplayers.dart';
import 'package:reco_system/screens/services/localization_service.dart'
    as Localization;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formSignupKey = GlobalKey<FormState>();
  final AuthHelper.AuthService _authService = AuthHelper.AuthService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _obscureText = true;
  bool _isPasswordNotEmpty = false;
  TextEditingController nameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  bool hasTwelveChars = false;
  bool containsUppercase = false;
  bool containsLowercase = false;
  bool containsNumberAndSymbol = false;
  bool isUsernameUnique = false;

  String? firstNameError;
  String? lastNameError;
  String? usernameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;

  @override
  void initState() {
    super.initState();
    usernameController.addListener(() {
      setState(() {
        // Clear errors if the field becomes empty
        if (usernameController.text.trim().isEmpty) {
          usernameError = null;
        }
      });
    });

    passwordController.addListener(() {
      setState(() {
        _isPasswordNotEmpty = passwordController.text.isNotEmpty;
        _validatePassword(passwordController.text);
      });
    });

    nameController.addListener(() {
      setState(() {
        firstNameError =
            (nameController.text.length < 1 || nameController.text.length > 50)
                ? LocalizationService.translate('please_input_valid_first_name')
                : !_isValidFormat(nameController.text)
                    ? LocalizationService.translate('first_name_cannot')
                    : null;
      });
    });

    lastNameController.addListener(() {
      setState(() {
        lastNameError = (lastNameController.text.length < 1 ||
                lastNameController.text.length > 50)
            ? LocalizationService.translate('please_input_valid_last_name')
            : !_isValidFormat(lastNameController.text)
                ? LocalizationService.translate('last_name_cannot')
                : null;
      });
    });
  }

  bool _isValidFormat(String name) {
    return name.isEmpty || RegExp(r"^[a-zA-Z]+$").hasMatch(name);
  }

  void _validatePassword(String password) {
    setState(() {
      hasTwelveChars = password.length >= 12;
      containsUppercase = RegExp(r'[A-Z]').hasMatch(password);
      containsLowercase = RegExp(r'[a-z]').hasMatch(password);
      containsNumberAndSymbol =
          RegExp(r'(?=.*[0-9])(?=.*[!@#$%^&*(),.?":{}|<>])').hasMatch(password);
    });
  }

  Future<void> _checkUsernameUniqueness(String username) async {
    if (username.trim().isEmpty) {
      setState(() {
        usernameError = null; // Clear any existing error
      });
      return;
    }

    // Check for uniqueness in Firestore
    final querySnapshot = await FirebaseFirestore.instance
        .collection('Users Credentials')
        .where('username', isEqualTo: username)
        .get();

    setState(() {
      usernameError = querySnapshot.docs.isNotEmpty
          ? LocalizationService.translate('username_is_already_taken')
          : null;
      isUsernameUnique = querySnapshot.docs.isEmpty;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    lastNameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
                color: Colors.white,
                border: const Border(
                  top: BorderSide(
                    color: Colors.white,
                    width: 20.0,
                  ),
                ),
              ),
              child: Column(
                // Use Column to add spacing at the bottom
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/default/icon.png',
                        width: 140,
                        height: 140,
                      ),
                      const SizedBox(width: 5),
                    ],
                  ),
                  // Adjustable spacing at the bottom
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Form(
                key: _formSignupKey,
                child: Column(
                  children: [
                    const SizedBox(height: 1.0),
                    Text(
                      LocalizationService.translate('register'),
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5.0),
                    Row(
                      children: [
                        Expanded(
                          child: buildTextField(
                            labelText:
                                LocalizationService.translate('first_name'),
                            hintText: LocalizationService.translate(
                                'enter_your_first_name'),
                            controller: nameController,
                            customValidator: (value) {
                              setState(() {
                                firstNameError = (value != null &&
                                        (value.length < 1 || value.length > 50))
                                    ? LocalizationService.translate(
                                        'please_input_valid_first_name')
                                    : !_isValidFormat(value ?? '')
                                        ? LocalizationService.translate(
                                            'first_name_cannot')
                                        : null;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10.0),
                        Expanded(
                          child: buildTextField(
                            labelText:
                                LocalizationService.translate('last_name'),
                            hintText: LocalizationService.translate(
                                'enter_your_last_name'),
                            controller: lastNameController,
                            customValidator: (value) {
                              setState(() {
                                lastNameError = (value != null &&
                                        (value.length < 1 || value.length > 50))
                                    ? LocalizationService.translate(
                                        'please_input_valid_last_name')
                                    : !_isValidFormat(value ?? '')
                                        ? LocalizationService.translate(
                                            'last_name_cannot')
                                        : null;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    if (firstNameError != null)
                      _buildValidationItem(firstNameError!, false),
                    if (lastNameError != null)
                      _buildValidationItem(lastNameError!, false),
                    const SizedBox(height: 5.0),
                    buildTextField(
                      labelText: LocalizationService.translate('username'),
                      hintText: LocalizationService.translate('enter_username'),
                      controller: usernameController,
                      customValidator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return LocalizationService.translate(
                              'this_field_cannot_be_empty'); // Inline error for empty fields
                        } else if (value.length < 3 || value.length > 20) {
                          return LocalizationService.translate('username_must');
                        }
                        return usernameError; // Other validation errors (e.g., username already taken)
                      },
                      onChanged: (value) async {
                        if (value.trim().isNotEmpty) {
                          await _checkUsernameUniqueness(
                              value.trim()); // Check for uniqueness
                        } else {
                          setState(() {
                            usernameError =
                                null; // Clear uniqueness error when field is empty
                          });
                        }
                      },
                    ),
                    if (usernameController.text.trim().isNotEmpty &&
                        usernameError != null)
                      _buildValidationItem(usernameError!, false),
                    const SizedBox(height: 5.0),
                    buildTextField(
                      labelText: LocalizationService.translate('email'),
                      hintText:
                          LocalizationService.translate('enter_your_email'),
                      controller: emailController,
                      customValidator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return LocalizationService.translate(
                              'this_field_cannot_be_empty'); // Inline error for empty field
                        }
                        if (emailError != null) {
                          return emailError; // Display email error (e.g., "Email is already in use")
                        }
                        if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
                            .hasMatch(value)) {
                          return LocalizationService.translate(
                              'please_enter_your_valid_email_address'); // Inline error for invalid email format
                        }
                        return null; // No error
                      },
                      onChanged: (value) {
                        setState(() {
                          emailError = null; // Clear the email error on change
                        });
                      },
                    ),
                    if (emailError != null)
                      _buildValidationItem(emailError!, false),
                    const SizedBox(height: 5.0),
                    buildTextField(
                      labelText: LocalizationService.translate('password'),
                      hintText:
                          LocalizationService.translate('enter_your_password'),
                      obscureText: _obscureText,
                      controller: passwordController,
                      customValidator: (value) {
                        setState(() {
                          passwordError = (value == null || value.isEmpty)
                              ? LocalizationService.translate(
                                  'please_enter_a_password')
                              : null;
                        });
                      },
                      suffixIcon: _isPasswordNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(right: 10.0),
                              child: IconButton(
                                icon: Icon(
                                  _obscureText
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: lightColorScheme.primary,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureText = !_obscureText;
                                  });
                                },
                              ),
                            )
                          : null,
                    ),
                    if (_isPasswordNotEmpty &&
                        (!hasTwelveChars ||
                            !containsUppercase ||
                            !containsLowercase ||
                            !containsNumberAndSymbol))
                      Padding(
                        padding: const EdgeInsets.only(top: 7.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPasswordValidationItem(
                              LocalizationService.translate('has_twelve_chars'),
                              hasTwelveChars,
                            ),
                            _buildPasswordValidationItem(
                              LocalizationService.translate(
                                  'contains_uppercase'),
                              containsUppercase,
                            ),
                            _buildPasswordValidationItem(
                              LocalizationService.translate(
                                  'contains_lowercase'),
                              containsLowercase,
                            ),
                            _buildPasswordValidationItem(
                              LocalizationService.translate(
                                  'contains_number_and_symbol'),
                              containsNumberAndSymbol,
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 5.0),
                    buildTextField(
                      labelText:
                          LocalizationService.translate('confirm_password'),
                      hintText: LocalizationService.translate(
                          'reenter_your_password'),
                      obscureText: true,
                      controller: confirmPasswordController,
                      customValidator: (value) {
                        setState(() {
                          confirmPasswordError =
                              (value != passwordController.text &&
                                      value != null)
                                  ? LocalizationService.translate(
                                      'passwords_do_not_match')
                                  : null;
                        });
                      },
                    ),
                    if (confirmPasswordError != null)
                      _buildValidationItem(confirmPasswordError!, false),
                    const SizedBox(height: 12.0),
                    SizedBox(
                      width: double.infinity,
                      height: 35,
                      child: ElevatedButton(
                        onPressed: () async {
                          String username = usernameController.text.trim();
                          String email = emailController.text.trim();

                          // Perform uniqueness check only if the username field is not empty
                          if (username.isEmpty) {
                            setState(() {
                              usernameError = LocalizationService.translate(
                                  'this_field_cannot_be_empty');
                            });
                          } else {
                            await _checkUsernameUniqueness(username);
                          }

                          // Validate form and proceed
                          if ((_formSignupKey.currentState?.validate() ??
                                  false) &&
                              isUsernameUnique) {
                            try {
                              bool signUpSuccess =
                                  await _authService.signUpWithEmailAndPassword(
                                nameController.text.trim(),
                                lastNameController.text.trim(),
                                username,
                                email,
                                passwordController.text.trim(),
                              );

                              if (signUpSuccess) {
                                _audioPlayer.play(AssetSource(
                                    "sounds/success.mp3")); // Play sound immediately
                                // Show success dialog and navigate to Login screen
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15.0),
                                      ),
                                      backgroundColor: Colors.white,
                                      contentPadding:
                                          const EdgeInsets.all(16.0),
                                      title: Column(
                                        children: [
                                          Image.asset(
                                            'assets/images/default/project_completed.png', // Replace with your image asset path
                                            height: 80,
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            LocalizationService.translate(
                                                'email_verification_sent'),
                                            style: GoogleFonts.urbanist(
                                              textStyle: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Color.fromARGB(
                                                    255, 30, 100, 33),
                                              ),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                      content: Text(
                                        LocalizationService.translate(
                                            'check_email'),
                                        style: GoogleFonts.urbanist(
                                          textStyle: const TextStyle(
                                            fontSize: 16,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      actionsAlignment:
                                          MainAxisAlignment.center,
                                      actions: [
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                lightColorScheme.primary,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                          ),
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const LoginScreen(),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            LocalizationService.translate('ok'),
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
                              }
                            } on FirebaseAuthException catch (e) {
                              _audioPlayer.play(AssetSource(
                                  "sounds/error.mp3")); // Play sound immediately
                              // Check for specific Firebase error codes
                              if (e.code == 'email-already-in-use') {
                                setState(() {
                                  emailError = LocalizationService.translate(
                                      'email_already_in_use'); // Set inline error
                                });
                              } else {
                                setState(() {
                                  emailError = e.message ??
                                      LocalizationService.translate(
                                          'e_message');
                                });
                              }
                            } catch (e) {
                              // Handle any other non-Firebase exceptions
                              setState(() {
                                emailError = LocalizationService.translate(
                                    'email_is_already_registered');
                              });
                            }
                          } else {
                            // Handle username uniqueness error
                            setState(() {
                              usernameError = usernameError ??
                                  LocalizationService.translate(
                                      'username_is_already_taken');
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: lightColorScheme.primary,
                          elevation: 6,
                          shadowColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                        ),
                        child: Text(
                          LocalizationService.translate('sign_up'),
                          style: GoogleFonts.urbanist(
                            textStyle: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15.0),
                    Divider(
                      color: Colors.black,
                      thickness: 0.5,
                      height: 25,
                    ),
                    Text(
                      LocalizationService.translate('already_a_member'),
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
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
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0),
                            side: BorderSide(
                              color: lightColorScheme.primary,
                            ),
                          ),
                        ),
                        child: Text(
                          LocalizationService.translate('login'),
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
          ],
        ),
      ),
    );
  }

  Widget _buildValidationItem(String text, bool isValid) {
    return Row(
      children: [
        Icon(
          isValid ? Icons.check : Icons.close,
          color: isValid ? Colors.green : Colors.red,
        ),
        SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.urbanist(
            textStyle: TextStyle(
              color: isValid ? Colors.green : Colors.red,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordValidationItem(String text, bool isValid) {
    return Row(
      children: [
        Icon(
          isValid ? Icons.check : Icons.close,
          color: isValid ? Colors.green : Colors.red,
        ),
        SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.urbanist(
            textStyle: TextStyle(
              color: isValid ? Colors.green : Colors.red,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

Widget buildTextField({
  required String labelText,
  required String hintText,
  bool obscureText = false,
  required TextEditingController controller,
  String? Function(String?)? customValidator,
  Widget? suffixIcon,
  IconData? icon,
  bool skipEmptyCheck = false,
  Function(String)? onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 10.0),
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return LocalizationService.translate('this_field_cannot_be_empty');
          }
          return null;
        },
        onChanged: (value) {
          if (customValidator != null) {
            customValidator(value);
          }
        },
        style: GoogleFonts.urbanist(
          textStyle: TextStyle(
            fontSize: 15,
            color: Colors.black,
          ),
        ),
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          hintStyle: GoogleFonts.urbanist(
            textStyle: TextStyle(
              fontSize: 15,
              color: Colors.grey,
            ),
          ),
          prefixIcon: icon != null
              ? Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Icon(
                    icon,
                    size: 20,
                    color: Colors.grey,
                  ),
                )
              : null,
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15.0, horizontal: 16.0),
          labelStyle: GoogleFonts.urbanist(
            textStyle: TextStyle(
              fontSize: 15,
              color: Colors.black,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: lightColorScheme.primary),
            borderRadius: BorderRadius.circular(12.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12.0),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red),
            borderRadius: BorderRadius.circular(12.0),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red),
            borderRadius: BorderRadius.circular(12.0),
          ),
          errorStyle: GoogleFonts.urbanist(
            textStyle: TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ),
      ),
    ),
  );
}
