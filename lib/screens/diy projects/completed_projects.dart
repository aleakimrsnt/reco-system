import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'project_details.dart';

class CompletedProjects extends StatefulWidget {
  @override
  _CompletedProjectsState createState() => _CompletedProjectsState();
}

class _CompletedProjectsState extends State<CompletedProjects> {
  String searchText = '';
  List<Map<String, dynamic>> allProjects = [];
  List<Map<String, dynamic>> filteredProjects = [];
  String selectedCategory = '';
  List<String> suggestions = [];
  bool isFilterActive = false;
  bool isPopularitySortActive = false;
  bool isAlphabeticalSortActive = false;
  bool isTimeSortActive = false;

  @override
  void initState() {
    super.initState();
    _fetchCompletedProjects();
  }

  Future<void> _fetchCompletedProjects() async {
    User? user = FirebaseAuth.instance.currentUser;
    List<Map<String, dynamic>> projects = [];
    if (user != null) {
      try {
        // Fetch completed projects from the Past Completed Projects collection
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('Past Completed Projects')
            .where('userId', isEqualTo: user.uid)
            .get();

        for (var doc in querySnapshot.docs) {
          Map<String, dynamic> projectData = doc.data() as Map<String, dynamic>;
          String projectName = projectData['name'] ??
              'Unnamed Project'; // Fallback if name is null
          String projectImage = projectData['image'] ??
              'https://via.placeholder.com/150'; // Fallback if image is null
          String projectCompletedAt = '';

          // Convert Timestamp to String if necessary
          if (projectData['completedAt'] is Timestamp) {
            Timestamp timestamp = projectData['completedAt'];
            projectCompletedAt = timestamp
                .toDate()
                .toString(); // Convert to DateTime and then to String
          } else {
            projectCompletedAt = projectData['completedAt'] ??
                'Unknown Date'; // Fallback if it's not a Timestamp
          }

          // Fetch the full project data from the DIY Projects collection to get the views
          QuerySnapshot projectQuerySnapshot = await FirebaseFirestore.instance
              .collection('DIY Projects')
              .where('name', isEqualTo: projectName)
              .get();

          int projectViews = 0;
          if (projectQuerySnapshot.docs.isNotEmpty) {
            var diyProject =
                projectQuerySnapshot.docs.first.data() as Map<String, dynamic>;
            projectViews =
                diyProject['views'] ?? 0; // Fallback to 0 if views is null
          }

          // Add project data to the list
          projects.add({
            'id': projectQuerySnapshot.docs.isNotEmpty
                ? projectQuerySnapshot.docs.first.id
                : '',
            'name': projectName,
            'image': projectImage,
            'views': projectViews,
            'completedAt':
                projectCompletedAt, // Use the correctly formatted value
          });
        }
      } catch (e) {
        print('Error fetching completed projects: $e');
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
          return a['completedAt'].compareTo(b['completedAt']);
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
                LocalizationService.translate('your_completed_projects'),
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
                                height: 250,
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
                                                'date_and_time_completed'),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.urbanist(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          onTap: () {
                                            setState(() {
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
                          crossAxisCount: 2,
                          mainAxisSpacing: 8.0,
                          crossAxisSpacing: 8.0,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: filteredProjects.length,
                        itemBuilder: (context, index) {
                          var project = filteredProjects[index];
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
                                          height: 95,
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
                                          fontSize: 15.0,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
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
