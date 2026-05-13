// searchFilters.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchFilters {
  // Function to handle search filtering based on the search query.

  static Future<List<DocumentSnapshot>> getSearchSuggestions(
    String searchQuery,
  ) async {
    if (searchQuery.isEmpty) return [];

    // Convert the search query to lowercase for case-insensitive search
    String lowercaseQuery = searchQuery.toLowerCase();

    // Query Firestore collection for matching project names (case-insensitive)
    final querySnapshot =
        await FirebaseFirestore.instance.collection('DIY Projects').get();

    // Filter results based on the lowercase version of the search query
    List<DocumentSnapshot> matchingProjects = querySnapshot.docs.where((doc) {
      var projectData = doc.data() as Map<String, dynamic>;
      var projectName = projectData['name']?.toLowerCase() ?? '';

      return projectName.contains(lowercaseQuery);
    }).toList();

    return matchingProjects;
  }

  // Function to filter projects by search query (matching name, tags, or category).
  static List<DocumentSnapshot> filterBySearchQuery(
    List<DocumentSnapshot> projects,
    String searchQuery,
  ) {
    return projects.where((doc) {
      var projectData = doc.data() as Map<String, dynamic>;

      // Get the name, tags, and category as strings (lowercased for case-insensitive comparison)
      var name = projectData['name']?.toString().toLowerCase() ?? "";
      var tags = projectData['tags']?.toString().toLowerCase() ?? "";
      var category = projectData['category']?.toString().toLowerCase() ?? "";

      // Convert the search query to lowercase for case-insensitive matching
      var searchLower = searchQuery.toLowerCase();

      // Check if the search query matches any part of name, tags, or category
      bool matchesName = name.contains(searchLower);
      bool matchesTags = tags.contains(searchLower);
      bool matchesCategory = category.contains(searchLower);

      return matchesName || matchesTags || matchesCategory;
    }).toList();
  }

  // Function to sort projects alphabetically
  static List<DocumentSnapshot> sortAlphabetically(
      List<DocumentSnapshot> projects) {
    projects.sort((a, b) {
      var nameA = (a.data() as Map<String, dynamic>)['name'] ?? '';
      var nameB = (b.data() as Map<String, dynamic>)['name'] ?? '';
      return nameA.compareTo(nameB);
    });
    return projects;
  }

  // Function to sort projects by popularity (assuming there's a 'popularity' field in your Firestore data)
  static List<DocumentSnapshot> sortByPopularity(
      List<DocumentSnapshot> projects) {
    projects.sort((a, b) {
      var popularityA = (a.data() as Map<String, dynamic>)['views'] ?? 0;
      var popularityB = (b.data() as Map<String, dynamic>)['views'] ?? 0;
      return popularityB.compareTo(popularityA); // Sort in descending order
    });
    return projects;
  }

  static List<DocumentSnapshot> filterByTags(
    List<DocumentSnapshot> projects,
    String selectedFilter,
  ) {
    return projects.where((doc) {
      var projectData = doc.data() as Map<String, dynamic>;

      // Get the tags as a string (lowercased for case-insensitive comparison)
      var tags = projectData['tags']?.toString().toLowerCase() ?? "";

      // Check if the tags exactly match the selected filter
      return tags ==
          selectedFilter.toLowerCase(); // Exact match (case-insensitive)
    }).toList();
  }

  static List<DocumentSnapshot> filterByCategory(
    List<DocumentSnapshot> projects,
    String selectedFilter,
  ) {
    return projects.where((doc) {
      var projectData = doc.data() as Map<String, dynamic>;

      // Get the tags as a string (lowercased for case-insensitive comparison)
      var category = projectData['category']?.toString().toLowerCase() ?? "";

      // Check if the tags exactly match the selected filter
      return category ==
          selectedFilter.toLowerCase(); // Exact match (case-insensitive)
    }).toList();
  }
}

class Division extends StatelessWidget {
  final String text;
  final String imagePath;
  final VoidCallback onPressed;

  Division({
    required this.text,
    required this.imagePath,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
              'assets/images/default/diy_div.jpg'), // Set the image for the background
          fit: BoxFit
              .cover, // This controls how the image fits within the container
        ),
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
        ],
      ),
    );
  }
}
