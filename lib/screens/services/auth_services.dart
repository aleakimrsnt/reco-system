import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Function to generate a random color
  Color _getRandomColor() {
    Random random = Random();
    return Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
  }

  Future<bool> signUpWithEmailAndPassword(String firstName, String lastName,
      String username, String email, String password) async {
    try {
      // Create user with email and password
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Send email verification
      await userCredential.user?.sendEmailVerification();

      // Get the user ID from the created user
      String userId = userCredential.user?.uid ?? '';

      // Combine first name and last name
      String fullName = '$firstName $lastName';

      // Generate initial (first letter of first name)
      String initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'A';

      // Generate random background color
      Color backgroundColor = _getRandomColor();

      // Add user details to Firestore using the user ID as the document ID
      await _firestore.collection('Users Credentials').doc(userId).set({
        'name': fullName, // Save full name as a single string
        'username': username,
        'profile_picture': '', // Initially empty, can be updated later
        'profile_initial': initial, // Save the initial
        'profile_color': backgroundColor.value, // Save the color as an int
        'status': 'online',
        'isVerified': false, // Add verification status
      });

      print("Signup successful! Verification email sent.");
      return true; // Return true indicating successful signup
    } catch (e) {
      print("Registration Failed: $e");
      if (e is FirebaseAuthException && e.code == 'email-already-in-use') {
        throw 'The email address is already in use.';
      }
      return false; // Return false indicating failed signup
    }
  }

  // Function to sign in user, checking for email verification status
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if email is verified
      if (!userCredential.user!.emailVerified) {
        await userCredential.user!
            .sendEmailVerification(); // Optionally resend verification email
        throw Exception("unverified_email");
      }

      print("Login Successful: ${userCredential.user?.uid}");
    } catch (e) {
      print("Login Failed: $e");
      throw Exception("Login failed: $e");
    }
  }

  User? getCurrentUser() {
    return _auth.currentUser;
  }
}
