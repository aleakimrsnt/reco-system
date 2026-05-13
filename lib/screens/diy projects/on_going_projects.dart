import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'project_steps.dart';

class OnGoingProjects extends StatefulWidget {
  @override
  _OnGoingProjectsState createState() => _OnGoingProjectsState();
}

class _OnGoingProjectsState extends State<OnGoingProjects> {
  String searchText = '';
  List<Map<String, dynamic>> allProjects = [];
  List<Map<String, dynamic>> filteredProjects = [];
  String selectedCategory = '';
  List<String> suggestions = [];
  bool isFilterActive = false;
  bool isProgressSortActive = false;
  bool isPopularitySortActive = false;
  bool isAlphabeticalSortActive = false;
  bool isTimeSortActive = false;
  List<String> selectedProjects = [];
  bool isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _fetchOngoingProjects();
  }

  Future<void> _fetchOngoingProjects() async {
    User? user = FirebaseAuth.instance.currentUser;
    List<Map<String, dynamic>> projects = [];
    if (user != null) {
      try {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('Continue On-Going Projects')
            .where('userId', isEqualTo: user.uid)
            .get();

        for (var doc in querySnapshot.docs) {
          Map<String, dynamic> projectData = doc.data() as Map<String, dynamic>;
          String projectName = projectData['name'];
          String projectImage = projectData['image'];
          int lastViewedStep = projectData['progressStep'] ?? 0;
          String projectSavedAt = '';

          if (projectData['savedAt'] is Timestamp) {
            Timestamp timestamp = projectData['savedAt'];
            projectSavedAt = timestamp
                .toDate()
                .toString(); // Convert to DateTime and then to String
          } else {
            projectSavedAt = projectData['savedAt'] ??
                'Unknown Date'; // Fallback if it's not a Timestamp
          }

          QuerySnapshot projectQuerySnapshot = await FirebaseFirestore.instance
              .collection('DIY Projects')
              .where('name', isEqualTo: projectName)
              .get();

          int projectViews = 0;
          if (projectQuerySnapshot.docs.isNotEmpty) {
            var projectInfo =
                projectQuerySnapshot.docs.first.data() as Map<String, dynamic>;
            var diyProject =
                projectQuerySnapshot.docs.first.data() as Map<String, dynamic>;

            int totalSteps = (projectInfo['steps'] as List).length;
            projectViews = diyProject['views'] ?? 0;
            projects.add({
              'id': projectQuerySnapshot.docs.first.id,
              'name': projectName,
              'image': projectImage,
              'progress': (lastViewedStep + 1) / totalSteps,
              'views': projectViews,
              'savedAt': projectSavedAt, // Use the correctly formatted value
            });
          }
        }
      } catch (e) {
        print('Error fetching ongoing projects: $e');
      }
    }
    setState(() {
      allProjects = projects;
      filteredProjects = projects;
    });
  }

  // Update this function to filter suggestions based on the search text
  void _filterProjects(String searchText) {
    setState(() {
      filteredProjects = allProjects.where((project) {
        return project['name']
            .toString()
            .toLowerCase()
            .contains(searchText.toLowerCase());
      }).toList();

      suggestions = allProjects
          .where((project) => project['name']
              .toString()
              .toLowerCase()
              .contains(searchText.toLowerCase()))
          .map((project) => project['name'].toString())
          .toList();
    });
  }

  // Handle sorting by popularity or alphabetical
  void _sortProjects() {
    setState(() {
      if (isPopularitySortActive) {
        // Sort by 'views' in descending order (most popular first)
        filteredProjects.sort((a, b) {
          int viewsA = a['views'] ?? 0; // Fallback to 0 if 'views' is null
          int viewsB = b['views'] ?? 0; // Fallback to 0 if 'views' is null
          return viewsB.compareTo(viewsA); // Sort descending for popularity
        });
      } else if (isAlphabeticalSortActive) {
        // Sort alphabetically by project name
        filteredProjects.sort((a, b) {
          return a['name'].compareTo(b['name']);
        });
      } else if (isTimeSortActive) {
        // Sort alphabetically by project name
        filteredProjects.sort((a, b) {
          return a['savedAt'].compareTo(b['savedAt']);
        });
      } else if (isProgressSortActive) {
        // Sort alphabetically by project name
        filteredProjects.sort((a, b) {
          return a['progress'].compareTo(b['progress']);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(85.0),
        child: Container(
          decoration: BoxDecoration(
            color: lightColorScheme.primary,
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
                LocalizationService.translate('your_on_going_projects'),
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            centerTitle: true,
            elevation: 0,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 20.0, left: 25.0, right: 25.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 9,
                        child: TextField(
                          onChanged: (value) {
                            setState(() {
                              searchText = value;
                              _filterProjects(value);
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search by project name',
                            hintStyle: GoogleFonts.urbanist(
                              fontStyle: FontStyle.italic,
                              fontSize: 16.0,
                              color: Color.fromARGB(255, 99, 99, 99),
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: lightColorScheme.primary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15.0),
                              borderSide: BorderSide(
                                color: lightColorScheme.primary,
                                width: 3.0,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15.0),
                              borderSide: BorderSide(
                                color: lightColorScheme.primary,
                                width: 3.0,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15.0),
                              borderSide: BorderSide(
                                color: lightColorScheme.primary,
                                width: 2.0,
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: MediaQuery.of(context).size.width * 0.02),
                      IconButton(
                        icon: Icon(
                          Icons.tune,
                          color: lightColorScheme.primary,
                          size: 28.0,
                        ),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) {
                              return Container(
                                height: 300,
                                child: SingleChildScrollView(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          LocalizationService.translate(
                                              'sort_by'),
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.urbanist(
                                            fontSize: 16,
                                          ),
                                        ),
                                        ListTile(
                                          title: Text(
                                            LocalizationService.translate(
                                                'progress'),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          onTap: () {
                                            setState(() {
                                              isProgressSortActive = true;
                                              isTimeSortActive = false;
                                              isPopularitySortActive = false;
                                              isAlphabeticalSortActive = false;
                                            });
                                            _sortProjects();
                                            Navigator.pop(context);
                                          },
                                        ),
                                        ListTile(
                                          title: Text(
                                            LocalizationService.translate(
                                                'date_and_time_completed'),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          onTap: () {
                                            setState(() {
                                              isProgressSortActive = false;
                                              isTimeSortActive = true;
                                              isPopularitySortActive = false;
                                              isAlphabeticalSortActive = false;
                                            });
                                            _sortProjects();
                                            Navigator.pop(context);
                                          },
                                        ),
                                        ListTile(
                                          title: Text(
                                            LocalizationService.translate(
                                                'popularity'),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          onTap: () {
                                            setState(() {
                                              isProgressSortActive = false;
                                              isTimeSortActive = false;
                                              isPopularitySortActive = true;
                                              isAlphabeticalSortActive = false;
                                            });
                                            _sortProjects();
                                            Navigator.pop(context);
                                          },
                                        ),
                                        ListTile(
                                          title: Text(
                                            LocalizationService.translate(
                                                'alphabetical'),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          onTap: () {
                                            setState(() {
                                              isProgressSortActive = false;
                                              isTimeSortActive = false;
                                              isPopularitySortActive = false;
                                              isAlphabeticalSortActive = true;
                                            });
                                            _sortProjects();
                                            Navigator.pop(context);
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
                      ),
                    ],
                  ),
                  if (suggestions.isNotEmpty && searchText.isNotEmpty)
                    Container(
                      color: Colors.white,
                      constraints: BoxConstraints(maxHeight: 200),
                      child: ListView.builder(
                        itemCount: suggestions.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(suggestions[index]),
                            onTap: () {
                              setState(() {
                                searchText = suggestions[index];
                                suggestions.clear();
                              });
                            },
                          );
                        },
                        shrinkWrap: true,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: filteredProjects.isEmpty
                  ? Center(
                      child: Text(
                      LocalizationService.translate('no_completed_projects'),
                    ))
                  : Padding(
                      padding: const EdgeInsets.all(0.0),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // 2 items per row
                          mainAxisSpacing: 8.0,
                          crossAxisSpacing: 8.0,
                          childAspectRatio:
                              0.75, // Adjusted ratio for a better fit
                        ),
                        itemCount: filteredProjects.length,
                        itemBuilder: (context, index) {
                          var project = filteredProjects[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProjectSteps(
                                    projectId: project['id'],
                                    projectName: project['name'],
                                    initialStepIndex:
                                        (project['progress'] * 100).toInt(),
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
                                borderRadius: BorderRadius.circular(14.0),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: lightColorScheme.primary,
                                    width: 2.0,
                                  ),
                                  borderRadius: BorderRadius.circular(14.0),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(15.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        child: Image.network(
                                          project['image'],
                                          height:
                                              80, // Adjusted height for better fit
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Container(
                                              height: 90,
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
                                      Text(
                                        project['name'],
                                        style: GoogleFonts.urbanist(
                                          fontSize: 16.0,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 6),
                                      LinearProgressIndicator(
                                        value: project['progress'],
                                        backgroundColor: Colors.grey[300],
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          lightColorScheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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
  }
}
