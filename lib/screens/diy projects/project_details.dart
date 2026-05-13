import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'project_steps.dart';

class ProjectDetails extends StatefulWidget {
  final String projectId;

  ProjectDetails({required this.projectId});

  @override
  _ProjectDetailsState createState() => _ProjectDetailsState();
}

class _ProjectDetailsState extends State<ProjectDetails> {
  bool hasExistingProgress = false;
  bool hasCompletedProject = false;
  int savedProgressStep = 0;
  String projectName = '';

  @override
  void initState() {
    super.initState();
    _checkExistingProgress();
    _incrementViews();
  }

  Future<void> _incrementViews() async {
    try {
      await FirebaseFirestore.instance
          .collection('DIY Projects')
          .doc(widget.projectId)
          .update({
        'views': FieldValue.increment(1),
      });
      print('Views incremented for project: ${widget.projectId}');
    } catch (e) {
      print('Error incrementing views: $e');
    }
  }

  Future<void> _checkExistingProgress() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final userId = user.uid;

      // Fetch the project name to match properly in Firestore query
      DocumentSnapshot projectSnapshot = await FirebaseFirestore.instance
          .collection('DIY Projects')
          .doc(widget.projectId)
          .get();

      if (projectSnapshot.exists) {
        setState(() {
          projectName = projectSnapshot['name'] ?? '';
        });
      }

      // Query the 'Continue On-Going Projects' collection to check progress
      QuerySnapshot ongoingProjectsSnapshot = await FirebaseFirestore.instance
          .collection('Continue On-Going Projects')
          .where('userId', isEqualTo: userId)
          .where('name', isEqualTo: projectName) // Matching based on name
          .get();

      if (ongoingProjectsSnapshot.docs.isNotEmpty) {
        var savedData =
            ongoingProjectsSnapshot.docs.first.data() as Map<String, dynamic>;
        print('User progress found: ${savedData['progressStep']}');

        if (mounted) {
          setState(() {
            hasExistingProgress = true;
            savedProgressStep =
                savedData['progressStep'] ?? 0; // Saved progress step
          });
        }
      } else {
        print('No ongoing progress found for the project');
      }

      // Query the 'Past Completed Projects' collection to check if the project was completed
      QuerySnapshot completedProjectsSnapshot = await FirebaseFirestore.instance
          .collection('Past Completed Projects')
          .where('userId', isEqualTo: userId)
          .where('name', isEqualTo: projectName) // Matching based on name
          .get();

      if (completedProjectsSnapshot.docs.isNotEmpty) {
        if (mounted) {
          setState(() {
            hasCompletedProject = true;
          });
        }
        print('User has completed the project before.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(85.0), // Set the custom height
        child: Container(
          decoration: BoxDecoration(
            color: lightColorScheme.primary, // AppBar background color
            borderRadius: BorderRadius.only(
              bottomLeft:
                  Radius.circular(33), // Adjust for bottom left corner radius
              bottomRight:
                  Radius.circular(33), // Adjust for bottom right corner radius
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 25.0), // Adjust this padding
              child: Text(
                LocalizationService.translate('project_details'),
                style: GoogleFonts.urbanist(
                    textStyle: TextStyle(
                  color: Colors.white,
                )),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            centerTitle: true,
            elevation: 0, // Remove shadow for a flat look
          ),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('DIY Projects')
            .doc(widget.projectId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(lightColorScheme.primary),
            ));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
                child: Text(
              LocalizationService.translate('project_not_found'),
            ));
          }

          var projectData = snapshot.data!.data() as Map<String, dynamic>;
          var projectImage =
              projectData['image'] ?? 'https://via.placeholder.com/150';
          var projectTags = projectData['tags'] ?? 'Uncategorized';
          var projectDescription = projectData['desc'] ?? '';
          var projectMaterials =
              List<String>.from(projectData['materials'] ?? []);
          var projectTips = projectData['tips'] ?? '';

          return SingleChildScrollView(
            child: Padding(
              padding:
                  const EdgeInsets.all(16.0), // Global padding for all content
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Entire product card including image, name, price, and seller info
                  Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Container(
                      width: MediaQuery.of(context).size.width *
                          0.85, // Adjust the width to 85% of the screen
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product image
                          ClipRRect(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(12.0),
                            ),
                            child: Image.network(
                              projectImage,
                              width: double.infinity,
                              height: 220,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 220,
                                  color: Colors.grey[200],
                                  child: Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  LocalizationService.translate(
                                      'project_recommendation_for'),
                                  style: GoogleFonts.urbanist(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  projectTags.toUpperCase(),
                                  style: GoogleFonts.urbanist(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  projectName,
                                  style: GoogleFonts.urbanist(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12.0),

                  // Description section
                  Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Container(
                      width: MediaQuery.of(context).size.width *
                          0.85, // Adjust the width to 85% of the screen
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocalizationService.translate('description'),
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Text(
                            projectDescription,
                            style: GoogleFonts.urbanist(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12.0),

                  Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Container(
                      width: MediaQuery.of(context).size.width *
                          0.85, // Adjust the width to 85% of the screen
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocalizationService.translate('materials'),
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          ...projectMaterials.map<Widget>((material) {
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 2.0),
                              child: Text(
                                '• $material',
                                style: GoogleFonts.urbanist(
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 12.0),

                  Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Container(
                      width: MediaQuery.of(context).size.width *
                          0.85, // Adjust the width to 85% of the screen
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocalizationService.translate('tips'),
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Text(
                            projectTips,
                            style: GoogleFonts.urbanist(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 12.0),

                  Center(
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width *
                          0.85, // Adjust the width to 85% of the screen
                      height: 50.0,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: lightColorScheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        icon: Icon(Icons.play_arrow, color: Colors.white),
                        label: Text(
                          hasCompletedProject
                              ? LocalizationService.translate(
                                  'make_this_project_again')
                              : hasExistingProgress
                                  ? LocalizationService.translate(
                                      'continue_diy_project')
                                  : LocalizationService.translate(
                                      'start_diy_project'),
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProjectSteps(
                                projectId: widget.projectId,
                                projectName: projectName,
                                initialStepIndex:
                                    hasExistingProgress ? savedProgressStep : 0,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
