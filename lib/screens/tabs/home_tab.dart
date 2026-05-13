import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/diy%20projects/completed_projects.dart';
import 'package:reco_system/screens/diy%20projects/on_going_projects.dart';
import 'package:reco_system/screens/diy%20projects/project_details.dart';
import 'package:reco_system/screens/diy%20projects/project_steps.dart';
import 'package:reco_system/screens/diy%20projects/upcycling_projects_space.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';

class TextImageWithButton extends StatelessWidget {
  final String text;
  final String imagePath;
  final VoidCallback onPressed;

  TextImageWithButton(
    String translate, {
    required this.text,
    required this.imagePath,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: GoogleFonts.urbanist(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16),
              Image.asset(
                imagePath,
                height: 120,
                fit: BoxFit.cover,
              ),
            ],
          ),
          SizedBox(height: 16),
          SizedBox(
            width: 400, // Fixed width for the button
            child: OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: lightColorScheme.primary), // Outline color
                backgroundColor: Colors.white,
              ),
              child: Center(
                // Centering the text horizontally
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Upcycling Project Space',
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: lightColorScheme.primary,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_circle_right_outlined,
                        color: lightColorScheme.primary), // Icon on the right
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  Future<List<Map<String, dynamic>>> _fetchOngoingProjects() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      List<Map<String, dynamic>> projects = [];
      try {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('Continue On-Going Projects')
            .where('userId', isEqualTo: user.uid) // Filter by userId
            .get();

        print(
            'Fetched projects count: ${querySnapshot.docs.length}'); // Debug print

        for (var doc in querySnapshot.docs) {
          Map<String, dynamic> projectData = doc.data() as Map<String, dynamic>;
          String projectName = projectData['name'];
          String projectImage = projectData['image'];
          int lastViewedStep = projectData['progressStep'] ?? 0;

          // Fetch project details
          QuerySnapshot projectQuerySnapshot = await FirebaseFirestore.instance
              .collection('DIY Projects')
              .where('name', isEqualTo: projectName) // Match by project name
              .get();

          if (projectQuerySnapshot.docs.isNotEmpty) {
            var projectInfo =
                projectQuerySnapshot.docs.first.data() as Map<String, dynamic>;
            int totalSteps = (projectInfo['steps'] as List).length;

            projects.add({
              'id': projectQuerySnapshot.docs.first.id,
              'name': projectName,
              'image': projectImage,
              'progress': (lastViewedStep + 1) / totalSteps,
            });
          }
        }
      } catch (e) {
        print('Error fetching ongoing projects: $e'); // Debug print
      }
      return projects;
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> _fetchPastProjects() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      List<Map<String, dynamic>> projects = [];
      try {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('Past Completed Projects')
            .where('userId', isEqualTo: user.uid) // Filter by userId
            .get();

        print(
            'Fetched past projects count: ${querySnapshot.docs.length}'); // Debug print

        for (var doc in querySnapshot.docs) {
          Map<String, dynamic> projectData = doc.data() as Map<String, dynamic>;
          String projectName = projectData['name'];
          String projectImage = projectData['image'];

          // Fetch project details
          QuerySnapshot projectQuerySnapshot = await FirebaseFirestore.instance
              .collection('DIY Projects')
              .where('name', isEqualTo: projectName) // Match by project name
              .get();

          if (projectQuerySnapshot.docs.isNotEmpty) {
            var projectInfo =
                projectQuerySnapshot.docs.first.data() as Map<String, dynamic>;

            projects.add({
              'id': projectQuerySnapshot.docs.first.id, // Correct project ID
              'name': projectName,
              'image': projectImage,
            });
          }
        }
      } catch (e) {
        print('Error fetching ongoing projects: $e'); // Debug print
      }
      return projects;
    }
    return [];
  }

  Future<String> _getUserName() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('Users Credentials')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        if (data.containsKey('name')) {
          return data['name'];
        }
      }
    }
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _getUserName(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(lightColorScheme.primary),
            ),
          );
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        String userName = snapshot.data ?? 'User';
        return Container(
          color: Colors.white, // Set the background color to white
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: RichText(
                    text: TextSpan(
                      text: LocalizationService.translate('hello'),
                      style: GoogleFonts.urbanist(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: ' $userName.',
                          style: TextStyle(color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextImageWithButton(
                    LocalizationService.translate('find_project_today'),
                    text: LocalizationService.translate('find_project_today'),
                    imagePath: 'assets/images/default/home_div.png',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => UpcyclingProjectsSpace()),
                      );
                    },
                  ),
                ),
                SizedBox(height: 10),

                // FutureBuilder for Ongoing Projects
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchOngoingProjects(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              lightColorScheme.primary),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    List<Map<String, dynamic>> projects = snapshot.data ?? [];

                    // Only show this section if there are ongoing projects
                    if (projects.isNotEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                                left: 16.0,
                                top: 8.0), // Padding on the left side
                            child: Text(
                              LocalizationService.translate(
                                  'continue_projects'),
                              textAlign: TextAlign.left,
                              style: GoogleFonts.urbanist(
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.only(left: 14, right: 14),
                            child: Row(
                              children: [
                                ...projects.reversed
                                    .take(3)
                                    .toList()
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  int index = entry.key;
                                  var project = entry.value;

                                  // Limit display to only the two most recent projects
                                  if (index >= 3) {
                                    return SizedBox
                                        .shrink(); // Skip additional records
                                  }

                                  // Regular project cards
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProjectSteps(
                                            projectId: project['id'],
                                            projectName: project['name'],
                                            initialStepIndex:
                                                project['progress'].toInt(),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Card(
                                      color: Colors.white,
                                      margin: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 3.0),
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14.0),
                                      ),
                                      child: Container(
                                        width: 150,
                                        height: 225,
                                        padding: EdgeInsets.all(14.0),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: lightColorScheme.primary,
                                            width: 2.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(14.0),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                              child: Image.network(
                                                project['image'],
                                                height: 130,
                                                width: 130,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Container(
                                                    height: 120,
                                                    color: Colors.grey[200],
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      color: Colors.grey,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment:
                                                    project['name'].length <= 17
                                                        ? MainAxisAlignment
                                                            .center
                                                        : MainAxisAlignment
                                                            .start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    project['name'],
                                                    style: GoogleFonts.urbanist(
                                                        fontSize: 14.0),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  SizedBox(height: 8),
                                                  LinearProgressIndicator(
                                                    value: project['progress'],
                                                    backgroundColor:
                                                        Colors.grey[300],
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                            Color>(
                                                      lightColorScheme.primary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                                // Add "See More" card if there are more than 2 projects
                              ],
                            ),
                          ),
                          if (projects.length > 2)
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OnGoingProjects(),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    top: 7, left: 16.0, right: 16.0),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              OnGoingProjects()),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: lightColorScheme.primary,
                                    side: BorderSide(
                                        color: lightColorScheme.primary,
                                        width: 2.0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18.0),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      LocalizationService.translate('view'),
                                      style: GoogleFonts.urbanist(
                                        textStyle: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }
                    return SizedBox
                        .shrink(); // If no projects, hide the section
                  },
                ),

                SizedBox(height: 13),

                // FutureBuilder for Past Completed Projects
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchPastProjects(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              lightColorScheme.primary),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    List<Map<String, dynamic>> projects = snapshot.data ?? [];

                    // Only show this section if there are completed projects
                    if (projects.isNotEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                                left: 16.0,
                                top: 8.0), // Padding on the left side
                            child: Text(
                              LocalizationService.translate(
                                  'past_completed_projects'),
                              textAlign: TextAlign.left,
                              style: GoogleFonts.urbanist(
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.only(left: 14, right: 14),
                            child: Row(
                              children: [
                                ...projects.reversed.take(3).map((project) {
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProjectDetails(
                                            projectId: project['id'],
                                          ),
                                        ),
                                      );
                                    },
                                    child: Card(
                                      color: Colors.white,
                                      margin: EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 3.0),
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14.0),
                                      ),
                                      child: Container(
                                        width: 150,
                                        height: 220,
                                        padding: EdgeInsets.all(14.0),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: lightColorScheme.primary,
                                            width: 2.0,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(14.0),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                              child: Image.network(
                                                project['image'],
                                                height: 140,
                                                width: 130,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Container(
                                                    height: 120,
                                                    color: Colors.grey[200],
                                                    child: Icon(
                                                      Icons.broken_image,
                                                      color: Colors.grey,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment:
                                                    project['name'].length <= 17
                                                        ? MainAxisAlignment
                                                            .center
                                                        : MainAxisAlignment
                                                            .start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    project['name'],
                                                    style: GoogleFonts.urbanist(
                                                        fontSize: 14.0),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                                // Add "See More" card if there are more than 2 projects
                              ],
                            ),
                          ),
                          if (projects.length > 4)
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CompletedProjects(),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    top: 7, left: 16.0, right: 16.0),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              CompletedProjects()),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: lightColorScheme.primary,
                                    side: BorderSide(
                                        color: lightColorScheme.primary,
                                        width: 2.0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18.0),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      LocalizationService.translate('view'),
                                      style: GoogleFonts.urbanist(
                                        textStyle: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          SizedBox(height: 16),
                        ],
                      );
                    }

                    return SizedBox
                        .shrink(); // If no projects, hide the section
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: Scaffold(
      body: HomeTab(),
    ),
  ));
}
