import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/product%20listing/add_products.dart';
import 'package:reco_system/screens/profile/edit_profile.dart';
import 'package:reco_system/screens/login_screen.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:reco_system/screens/profile/products_for_sale_tab.dart';
import 'package:reco_system/screens/profile/sold_products_tab.dart';
import 'package:reco_system/screens/profile/summary_report.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';

class GreenRectangleBackground extends StatelessWidget {
  const GreenRectangleBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5DAB6B), Color(0xFF2E7F3C)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      height: 180,
      width: double.infinity,
    );
  }
}

class ProfileImageCircle extends StatelessWidget {
  final String profilePictureUrl;
  final String initial;
  final Color backgroundColor;

  const ProfileImageCircle({
    super.key,
    required this.profilePictureUrl,
    required this.initial,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: CircleAvatar(
          radius: 60,
          backgroundColor:
              profilePictureUrl.isEmpty ? backgroundColor : Colors.transparent,
          backgroundImage: profilePictureUrl.isNotEmpty
              ? NetworkImage(profilePictureUrl)
              : null,
          child: profilePictureUrl.isEmpty && initial.isNotEmpty
              ? Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 50,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedTabIndex = 0;

  // Replaced with more predictable behavior
  Future<bool> _onWillPop() async {
    if (_selectedTabIndex == 0 || _selectedTabIndex == 1) {
      return false; // Prevent pop while on main tabs
    }
    return true;
  }

  Future<Map<String, int>> _getUserProducts() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      QuerySnapshot productsSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: user.uid)
          .get();

      // Initialize counters
      int numSelling = 0;
      int numSold = 0;

      // Count the number of products marked as 'For Sale' and 'Sold'
      for (var doc in productsSnapshot.docs) {
        var product = doc.data() as Map<String, dynamic>;
        String markedAs = product['markedAs'] ?? '';

        if (markedAs == 'For Sale') {
          numSelling++;
        } else if (markedAs == 'Sold') {
          numSold++;
        }
      }

      // Return both counts in a map
      return {
        'numSelling': numSelling,
        'numSold': numSold,
      };
    }
    // Return zeros if user is not logged in or no products are found
    return {
      'numSelling': 0,
      'numSold': 0,
    };
  }

  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
    _audioPlayer.play(AssetSource("sounds/error.mp3"));
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            LocalizationService.translate('logout'),
            style: GoogleFonts.urbanist(
              textStyle: const TextStyle(
                fontSize: 25,
                color: Colors.black,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            textAlign: TextAlign.center,
          ),
          content: Text(
            LocalizationService.translate('are_you_sure_you_want_to_logout'),
            style: GoogleFonts.urbanist(
              textStyle: const TextStyle(fontSize: 16, color: Colors.black),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                LocalizationService.translate('cancel'),
                style: GoogleFonts.urbanist(
                  textStyle: const TextStyle(fontSize: 15, color: Colors.black),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                decoration: BoxDecoration(
                  color: lightColorScheme.primary,
                  borderRadius: BorderRadius.circular(15.0),
                ),
                child: Text(
                  LocalizationService.translate('logout'),
                  style: GoogleFonts.urbanist(
                    textStyle: const TextStyle(
                        fontSize: 15, color: Colors.white, letterSpacing: 1),
                  ),
                ),
              ),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

// PROFILE UI CODE

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('Users Credentials')
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
                child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(Color.fromRGBO(46, 127, 60, 1)),
            ));
          }

          var userData = snapshot.data!.data();
          String name = userData?['name'] ?? 'Full Name';
          String username = userData?['username'] ?? 'username';
          String profilePictureUrl = userData?['profile_picture'] ?? '';
          String bio = userData?['bio'] ?? 'Say something about yourself!';
          String initial = userData?['profile_initial'] ?? '';
          Color profileColor = userData?['profile_color'] != null
              ? Color(userData?['profile_color'])
              : Colors.green;

          return RefreshIndicator(
            onRefresh: () async {
              // Optional: handle refresh logic
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: [
                      const GreenRectangleBackground(),
                      const SizedBox(height: 100),
                      Text(
                        name,
                        style: GoogleFonts.urbanist(
                          color: lightColorScheme.primary,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '@$username',
                        style: GoogleFonts.urbanist(
                          color: Colors.grey,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Text(
                          bio,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.urbanist(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FutureBuilder<Map<String, int>>(
                        future: _getUserProducts(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Color.fromARGB(255, 46, 127, 60)),
                            ));
                          }

                          if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          }

                          // Retrieve the counts from the snapshot data
                          var data = snapshot.data ?? {};
                          int numSelling = data['numSelling'] ?? 0;
                          int numSold = data['numSold'] ?? 0;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Row displaying the number of selling and sold products
                                Table(
                                  columnWidths: const {
                                    0: const FixedColumnWidth(
                                        80), // Set a fixed width for the first column
                                    1: const FixedColumnWidth(
                                        80), // Set a fixed width for the second column
                                  },
                                  children: [
                                    TableRow(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 0.0),
                                          child: Text(
                                            '$numSelling',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              color: Colors.black,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 0.0),
                                          child: Text(
                                            '$numSold',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              color: Colors.black,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    TableRow(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 0.0),
                                          child: Text(
                                            LocalizationService.translate(
                                                'selling'),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 0.0),
                                          child: Text(
                                            LocalizationService.translate(
                                                'sold'),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12.0, horizontal: 25.0),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditProfileScreen(),
                                ),
                              );
                            },
                            child: Text(
                              LocalizationService.translate('edit_profile'),
                              style: GoogleFonts.urbanist(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12.0, horizontal: 25.0),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddProductScreen(),
                                ),
                              );
                            },
                            child: Text(
                              LocalizationService.translate('add_product'),
                              style: GoogleFonts.urbanist(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Container(
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  _onTabSelected(0);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: _selectedTabIndex == 0
                                            ? lightColorScheme.primary
                                            : Colors.transparent,
                                        width: 3.0,
                                      ),
                                    ),
                                  ),
                                  height: 50.0,
                                  alignment: Alignment.center,
                                  child: Text(
                                    LocalizationService.translate(
                                        'products_for_sale'),
                                    style: GoogleFonts.urbanist(
                                      fontWeight: _selectedTabIndex == 0
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: _selectedTabIndex == 0
                                          ? lightColorScheme.primary
                                          : Colors.black87,
                                      fontSize: 15.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  _onTabSelected(1);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: _selectedTabIndex == 1
                                            ? lightColorScheme.primary
                                            : Colors.transparent,
                                        width: 3.0,
                                      ),
                                    ),
                                  ),
                                  height: 50.0,
                                  alignment: Alignment.center,
                                  child: Text(
                                    LocalizationService.translate(
                                        'sold_products'),
                                    style: GoogleFonts.urbanist(
                                      fontWeight: _selectedTabIndex == 1
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: _selectedTabIndex == 1
                                          ? lightColorScheme.primary
                                          : Colors.black87,
                                      fontSize: 15.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _selectedTabIndex == 0
                          ? ProductsForSale()
                          : SoldProducts(),
                      const SizedBox(height: 3),
                    ],
                  ),
                  Positioned(
                    top: 120,
                    left: MediaQuery.of(context).size.width / 2 - 75,
                    child: ProfileImageCircle(
                      profilePictureUrl: profilePictureUrl,
                      initial: initial,
                      backgroundColor: profileColor,
                    ),
                  ),

                  // Positioned(
                  //   top: 40,
                  //   right: 60,
                  //   child: GestureDetector(
                  //     onTap: () {
                  //       Navigator.push(
                  //         context,
                  //         MaterialPageRoute(
                  //             builder: (context) => const SummaryReport()),
                  //       );
                  //     },
                  //     child: Container(
                  //       padding: const EdgeInsets.all(5),
                  //       child: const Icon(
                  //         Icons.attach_money_sharp,
                  //         color: Colors.white,
                  //         size: 24,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: GestureDetector(
                      onTap: () {
                        _showLogoutConfirmationDialog(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        child: const Icon(
                          Icons.logout,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        height: 80,
        child: Stack(
          children: [
            Positioned(
              bottom: 16.0,
              left: MediaQuery.of(context).size.width * 0.1,
              right: MediaQuery.of(context).size.width * 0.1,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                decoration: BoxDecoration(
                  color: lightColorScheme.primary,
                  borderRadius: BorderRadius.circular(30.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5.0,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: Icon(Icons.home_rounded, color: Colors.white),
                      onPressed: () {
                        Navigator.pushNamed(context, '/navigation');
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle_outline, color: Colors.white),
                      onPressed: () {
                        Navigator.pushNamed(context, '/add_product');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
  }
}
