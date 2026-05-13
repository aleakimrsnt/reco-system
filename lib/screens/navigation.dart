import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/profile/profile_screen.dart';
import 'package:reco_system/screens/scanner/scanner.dart';
import 'package:reco_system/screens/tabs/ecospace_tab.dart';
import 'package:reco_system/screens/tabs/home_tab.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:reco_system/screens/tutorial/help.dart';
import 'package:flutter/services.dart';
import 'package:reco_system/screens/services/localization_service.dart'
    as Localization; // Update path if needed

class Navigation extends StatefulWidget {
  const Navigation({super.key});

  @override
  _NavigationState createState() => _NavigationState();
}

class _NavigationState extends State<Navigation> {
  int _selectedTabIndex = 0;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> _onWillPop() async {
    if (_selectedTabIndex == 0 || _selectedTabIndex == 1) {
      SystemNavigator.pop();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 145.0,
              backgroundColor: Colors.white,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Column(
                  children: [
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18.0, vertical: 10.0),
                      child: Padding(
                        padding: const EdgeInsets.only(
                            top: 40.0), // Adjust for status bar
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/default/icon.png',
                                  width: 40,
                                  height: 40,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'RECO-SYSTEM',
                                  style: GoogleFonts.urbanist(
                                    textStyle: TextStyle(
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold,
                                      color: lightColorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            StreamBuilder<
                                DocumentSnapshot<Map<String, dynamic>>>(
                              stream: _firestore
                                  .collection('Users Credentials')
                                  .doc(_auth.currentUser!.uid)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData ||
                                    !snapshot.data!.exists) {
                                  return const CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color.fromRGBO(46, 127, 60, 1),
                                    ),
                                  );
                                }

                                var userData = snapshot.data!.data();
                                String profilePicUrl =
                                    userData?['profile_picture'] ?? '';
                                String initial =
                                    userData?['profile_initial'] ?? '';
                                Color profileColor =
                                    userData?['profile_color'] != null
                                        ? Color(userData?['profile_color'])
                                        : Colors.green;

                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.translate,
                                          size: 20,
                                          color: lightColorScheme.primary),
                                      onPressed: _showLanguageSelectionDialog,
                                    ),
                                    const SizedBox(width: 1),
                                    IconButton(
                                      icon: Icon(
                                        Icons.help_outline,
                                        size: 25,
                                        color: lightColorScheme.primary,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                HelpScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 1),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const ProfileScreen()),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2.0),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: lightColorScheme.primary,
                                            width: 2.0,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: CircleAvatar(
                                          radius: 16.0,
                                          backgroundColor: profilePicUrl.isEmpty
                                              ? profileColor
                                              : Colors.transparent,
                                          backgroundImage:
                                              profilePicUrl.isNotEmpty
                                                  ? NetworkImage(profilePicUrl)
                                                  : null,
                                          child: profilePicUrl.isEmpty
                                              ? Text(
                                                  initial,
                                                  style: const TextStyle(
                                                    fontSize: 16.0,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black,
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      color: Colors.white,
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
                                  'HOME',
                                  style: TextStyle(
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
                                  'ECOSPACE',
                                  style: TextStyle(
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
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              child: _selectedTabIndex == 0 ? HomeTab() : EcospaceTab(),
            ),
          ],
        ),
        floatingActionButton: SizedBox(
          width: 80.0,
          height: 80.0,
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 50, 138, 64),
                  Color.fromARGB(255, 77, 162, 91)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Scanner()),
                );
              },
              elevation: 0.0,
              backgroundColor: Colors.transparent,
              shape: const CircleBorder(),
              child: Image.asset(
                'assets/images/default/scan_btn.png',
                width: 50.0,
                height: 50.0,
              ),
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
  }

  void _showLanguageSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Choose Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.language, color: lightColorScheme.primary),
                title: const Text('English'),
                onTap: () {
                  _changeLanguage('english');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.language, color: lightColorScheme.primary),
                title: const Text('Tagalog'),
                onTap: () {
                  _changeLanguage('tagalog');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _changeLanguage(String languageCode) async {
    await Localization.LocalizationService.loadLanguage(languageCode);
    setState(() {}); // Refresh UI with new translations
  }
}
