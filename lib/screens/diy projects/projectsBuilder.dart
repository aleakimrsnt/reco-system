import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/theme/theme.dart';
import 'project_details.dart';
import 'searchFilters.dart'; // Import your SearchFilters if it's used here

class ProjectsBuilder extends StatelessWidget {
  final String searchQuery;
  final String selectedFilter;
  final String filter;

  // Add a parameter to limit the number of items for popular and all projects
  final int limit;

  ProjectsBuilder(
      {required this.searchQuery,
      required this.selectedFilter,
      required this.limit,
      required this.filter});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('DIY Projects').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
            valueColor:
                AlwaysStoppedAnimation<Color>(Color.fromRGBO(46, 127, 60, 1)),
          ));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No projects available.'));
        }

        // Get the list of projects
        List<DocumentSnapshot<Object?>> projects = snapshot.data!.docs;

        // Apply search filter
        projects = SearchFilters.filterBySearchQuery(projects, searchQuery);

        // Apply sorting based on selected filter
        if (selectedFilter == 'Alphabetical' || selectedFilter == 'all') {
          projects = SearchFilters.sortAlphabetically(projects);
        } else if (selectedFilter == 'Popularity') {
          projects = SearchFilters.sortByPopularity(projects);
        } else {
          // First check if it's a category filter
          if (selectedFilter == 'pet-bottles' ||
              selectedFilter == 'plastic-cutlery' ||
              selectedFilter == 'plastic-bags' ||
              selectedFilter == 'cds' ||
              selectedFilter == 'cups' ||
              selectedFilter == 'cardboard' ||
              selectedFilter == 'jars' ||
              selectedFilter == 'metal-cans' ||
              selectedFilter == 'plastic-straws' ||
              selectedFilter == 'papers' ||
              selectedFilter == 'paper-plates' ||
              selectedFilter == 'glass-bottles') {
            projects = SearchFilters.filterByCategory(projects, selectedFilter);
          } else {
            // If not a tag, treat it as a category
            projects = SearchFilters.filterByTags(projects, selectedFilter);
          }
        }

        // Limit the number of projects based on the provided limit
        projects =
            projects.take(limit).toList(); // Limit to the number of projects

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.8,
          ),
          itemCount: projects.length,
          shrinkWrap: true, // Makes the GridView take only the required space
          physics:
              NeverScrollableScrollPhysics(), // Disables the scrolling of GridView
          itemBuilder: (context, index) {
            var projectData = projects[index].data() as Map<String, dynamic>;
            var projectId = projects[index].id;
            var projectName = projectData['name'] ?? 'Unnamed Project';
            var projectImage =
                projectData['image'] ?? 'https://via.placeholder.com/150';
            var projectCategory = projectData['category'] ?? 'Uncategorized';

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProjectDetails(projectId: projectId),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(15)),
                        child: Image.network(
                          projectImage,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            projectName,
                            style: GoogleFonts.urbanist(
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: lightColorScheme
                                  .primary, // Adjust to the theme color
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              projectCategory.toUpperCase(),
                              style: GoogleFonts.urbanist(
                                textStyle: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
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
            );
          },
        );
      },
    );
  }
}
