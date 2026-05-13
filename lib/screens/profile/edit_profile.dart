import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:reco_system/screens/services/localization_service.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  File? _imageFile;
  final picker = ImagePicker();
  String _profilePicUrl = ''; // Store the current profile picture URL
  String _profileInitial = ''; // Store the profile initial
  int _profileColor = 0xFF000000; // Default color if none provided
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Fetch user details from Firebase Firestore
  Future<void> _getUserDetails() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('Users Credentials')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          Map<String, dynamic> userData =
              userDoc.data() as Map<String, dynamic>;

          setState(() {
            // Split full name into first and last names
            String fullName = userData['name'] ?? '';
            List<String> nameParts = fullName.split(' ');
            _firstNameController.text =
                nameParts.isNotEmpty ? nameParts[0] : '';
            _lastNameController.text =
                nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

            // Set other user details
            _usernameController.text = userData['username'] ?? '';
            _bioController.text = userData['bio'] ?? '';
            _profilePicUrl =
                userData['profile_picture'] ?? ''; // Fetch profile picture
            _profileInitial =
                userData['profile_initial'] ?? 'A'; // Fetch initial
            _profileColor =
                userData['profile_color'] ?? 0xFF000000; // Fetch color
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User document does not exist')),
          );
        }
      } catch (e) {
        print('Error fetching user details: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load user data')),
        );
      }
    }
  }

  // Update the user's profile
  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String? profilePictureUrl = _profilePicUrl;

        // If the user has picked an image, upload it
        if (_imageFile != null) {
          try {
            String fileName = '${user.uid}.jpg';
            Reference storageReference = FirebaseStorage.instance
                .ref()
                .child('profile_pictures/$fileName');
            UploadTask uploadTask = storageReference.putFile(_imageFile!);
            TaskSnapshot taskSnapshot = await uploadTask;
            profilePictureUrl = await taskSnapshot.ref.getDownloadURL();
          } catch (e) {
            print('Error uploading profile picture: $e');
          }
        }

        // Combine first and last names into a single name field
        String fullName =
            '${_firstNameController.text} ${_lastNameController.text}';

        // Update user details in Firestore
        try {
          await FirebaseFirestore.instance
              .collection('Users Credentials')
              .doc(user.uid)
              .update({
            'name': fullName,
            'username': _usernameController.text,
            'bio': _bioController.text,
            'profile_picture': profilePictureUrl ?? '',
            'profile_initial': _firstNameController.text.isNotEmpty
                ? _firstNameController.text[0].toUpperCase()
                : '',
            'profile_color': _profileColor,
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );

          Navigator.of(context).pop(); // Return to profile screen
        } catch (e) {
          print('Error updating profile: $e');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error updating profile')),
          );
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _getUserDetails(); // Fetch user details on initialization
  }

  @override
  void dispose() {
    // Dispose controllers when done
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(85.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white, // Set to your preferred color
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(33),
              bottomRight: Radius.circular(33),
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 25.0),
              child: Text(
                LocalizationService.translate('edit_profile'),
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.of(context).pop(),
            ),
            centerTitle: true,
            elevation: 0,
            actions: [
              Padding(
                padding: const EdgeInsets.only(top: 25.0, right: 8.0),
                child: IconButton(
                  icon: const Icon(Icons.check, color: Colors.black),
                  onPressed: _updateProfile, // Trigger the profile update
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Profile Picture Section
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: _profilePicUrl.isEmpty
                            ? Color(_profileColor)
                            : Colors
                                .transparent, // Use background color if no profile picture
                        backgroundImage: _imageFile != null
                            ? FileImage(_imageFile!)
                            : (_profilePicUrl.isNotEmpty
                                ? NetworkImage(_profilePicUrl)
                                : null),
                        child: _profilePicUrl.isEmpty && _imageFile == null
                            ? Text(
                                _profileInitial, // Display initial if no profile picture
                                style: const TextStyle(
                                  fontSize: 40.0,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null, // Display initial only if there's no picture
                      ),
                      Positioned(
                        bottom: -5,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Color.fromARGB(255, 48, 114, 64),
                            size: 30.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Profile Details Section
              Text(
                LocalizationService.translate('profile_details'),
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _firstNameController,
                decoration: InputDecoration(
                  labelText: LocalizationService.translate('first_name'),
                  prefixIcon:
                      Icon(Icons.person_outline), // Icon before the text field
                  labelStyle: TextStyle(
                      color: const Color.fromARGB(
                          255, 86, 150, 96)), // Label text style
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: Color.fromARGB(
                          255, 86, 150, 96), // Custom border color
                      width: 1.0, // Border width
                    ),
                  ),

                  filled: true,
                  fillColor: Colors.grey[200], // Light background color
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return LocalizationService.translate(
                        'please_enter_your_first_name');
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),

              // Last Name Field
              TextFormField(
                controller: _lastNameController,
                decoration: InputDecoration(
                  labelText: LocalizationService.translate('last_name'),
                  prefixIcon:
                      Icon(Icons.person_outline), // Reuse icon for simplicity
                  labelStyle:
                      TextStyle(color: const Color.fromARGB(255, 86, 150, 96)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: Color.fromARGB(
                          255, 86, 150, 96), // Custom border color
                      width: 1.0, // Border width
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return LocalizationService.translate(
                        'please_enter_your_last_name');
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),

              // Username Field
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: LocalizationService.translate('username'),
                  prefixIcon: Icon(
                      Icons.alternate_email), // Email-like icon for username
                  labelStyle:
                      TextStyle(color: const Color.fromARGB(255, 86, 150, 96)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: Color.fromARGB(
                          255, 86, 150, 96), // Custom border color
                      width: 1.0, // Border width
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return LocalizationService.translate(
                        'please_enter_your_username');
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),

              // Bio Field
              TextFormField(
                controller: _bioController,
                maxLength: 30,
                decoration: InputDecoration(
                  labelText: LocalizationService.translate('bio'),
                  hintText: LocalizationService.translate(
                      'say_something_about_yourself'),
                  prefixIcon: Icon(Icons.info_outline), // Info icon for bio
                  labelStyle:
                      TextStyle(color: const Color.fromARGB(255, 86, 150, 96)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(
                      color: Color.fromARGB(
                          255, 86, 150, 96), // Custom border color
                      width: 1.0, // Border width
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
                ),
                validator: (value) {
                  return null; // Bio can be left empty
                },
              ),

              const SizedBox(height: 30),

              // Account Details Section
              Text(
                LocalizationService.translate('account_details'),
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: Color.fromARGB(255, 104, 185, 119),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        LocalizationService.translate('change_password'),
                        style: GoogleFonts.urbanist(),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: _showChangePasswordDialog,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Pick an image from the gallery
  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      if (pickedFile != null) {
        _imageFile = File(pickedFile.path);
      }
    });
  }

  Future<void> _showChangePasswordDialog() async {
    TextEditingController _passwordController = TextEditingController();
    TextEditingController _confirmPasswordController = TextEditingController();
    FocusNode _passwordFocusNode = FocusNode(); // Detect focus

    bool _obscurePassword = true; // Toggle password visibility
    bool hasTwelveChars = false;
    bool containsUppercase = false;
    bool containsLowercase = false;
    bool containsNumberAndSymbol = false;
    bool isTyping = false; // Display checklist only if typing or focused

    // Validate password criteria and refresh checklist
    void _validatePassword(
        String password, void Function(void Function()) setState) {
      setState(() {
        isTyping =
            true; // Show checklist as soon as user interacts with the field
        hasTwelveChars = password.length >= 12;
        containsUppercase = RegExp(r'[A-Z]').hasMatch(password);
        containsLowercase = RegExp(r'[a-z]').hasMatch(password);
        containsNumberAndSymbol =
            RegExp(r'(?=.*[0-9])(?=.*[!@#$%^&*(),.?":{}|<>])')
                .hasMatch(password);
      });
    }

    _audioPlayer
        .play(AssetSource("sounds/success.mp3")); // Play sound immediately
    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            _passwordFocusNode.addListener(() {
              if (_passwordFocusNode.hasFocus) {
                setState(() {
                  isTyping = true;
                });
              }
            });

            _audioPlayer.play(
                AssetSource("sounds/success.mp3")); // Play sound immediately
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: SingleChildScrollView(
                  child: AlertDialog(
                    backgroundColor: Colors.white,
                    title: const Text("Change Password"),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          LocalizationService.translate(
                              'please_enter_your_new_password'),
                          style: GoogleFonts.urbanist(
                            textStyle:
                                TextStyle(fontSize: 16, color: Colors.black),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // Password Field
                        TextField(
                          controller: _passwordController,
                          focusNode: _passwordFocusNode, // Attach focus node
                          onChanged: (password) {
                            _validatePassword(
                                password, setState); // Validate on input change
                          },
                          decoration: InputDecoration(
                            hintText:
                                LocalizationService.translate('new_password'),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                          ),
                          obscureText: _obscurePassword,
                        ),
                        const SizedBox(height: 10),

                        // Password Validation Criteria Checklist
                        if (isTyping)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildPasswordValidationItem(
                                  LocalizationService.translate(
                                      'at_least_12_characters'),
                                  hasTwelveChars),
                              _buildPasswordValidationItem(
                                  LocalizationService.translate(
                                      'at_least_one_uppercase_letter'),
                                  containsUppercase),
                              _buildPasswordValidationItem(
                                  LocalizationService.translate(
                                      'at_least_one_lowercase_letter'),
                                  containsLowercase),
                              _buildPasswordValidationItem(
                                  LocalizationService.translate(
                                      'contain_number_and_symbol'),
                                  containsNumberAndSymbol),
                            ],
                          ),

                        const SizedBox(height: 10),

                        // Confirm Password Field
                        TextField(
                          controller: _confirmPasswordController,
                          decoration: InputDecoration(
                            hintText: LocalizationService.translate(
                                'confirm_new_password'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          obscureText: true,
                        ),
                      ],
                    ),
                    actions: <Widget>[
                      TextButton(
                        child: const Text("Cancel"),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      TextButton(
                        child: const Text("Save"),
                        onPressed: () async {
                          if (_passwordController.text !=
                              _confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Passwords do not match')),
                            );
                          } else if (!hasTwelveChars ||
                              !containsUppercase ||
                              !containsLowercase ||
                              !containsNumberAndSymbol) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Password does not meet the criteria')),
                            );
                          } else {
                            User? user = FirebaseAuth.instance.currentUser;
                            try {
                              await user
                                  ?.updatePassword(_passwordController.text);
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Password updated successfully')),
                              );
                            } catch (e) {
                              print(e);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Error updating password')),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

// Helper function for displaying each validation item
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
          style: TextStyle(
            color: isValid ? Colors.green : Colors.red,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
