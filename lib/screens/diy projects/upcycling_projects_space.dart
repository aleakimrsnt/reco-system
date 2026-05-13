import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/diy%20projects/project_details.dart';
import 'package:reco_system/screens/diy%20projects/projectsBuilder.dart';
import 'package:reco_system/screens/profile/profile_screen.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'searchFilters.dart'; // Import the searchFilters.dart file

class UpcyclingProjectsSpace extends StatefulWidget {
  @override
  _UpcyclingProjectsSpaceState createState() => _UpcyclingProjectsSpaceState();
}

class _UpcyclingProjectsSpaceState extends State<UpcyclingProjectsSpace> {
  String searchQuery = ''; // Search query state
  String selectedFilter = ''; // Default filter option
  String tagsFilter = '';
  String categoryFilter = '';
  bool showFilteredProjects =
      true; // Control visibility for different project sections
  bool filterApplied = false; // Track if a filter is applied
  List<DocumentSnapshot> searchResults = []; // Store search results
  bool isSearching = false; // Track if search is in progress
  List<DocumentSnapshot> filteredProjects = []; // To store filtered projects
  List<String> suggestions = [];
  List<DocumentSnapshot> allProjects = []; // To store all fetched projects

  // Function to fetch all projects (or fetch from Firestore)
  Future<void> fetchProjects() async {
    // For now, assume you have a collection of projects in Firestore
    QuerySnapshot querySnapshot =
        await FirebaseFirestore.instance.collection('DIY Projects').get();
    allProjects = querySnapshot.docs;
    setState(() {
      filteredProjects = allProjects;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchProjects(); // Fetch projects when the widget initializes
  }

  // Function to filter projects by search query (wildcard)
  void filterProjects(String query) {
    setState(() {
      searchQuery = query;
      filteredProjects = SearchFilters.filterBySearchQuery(allProjects, query);
    });
  }

  final Map<String, String> tagOptions = {
    // Detected
    'CDs': 'cds',
    'Plastic Bags': 'plastic-bags',
    'Used Boxes': 'used-boxes',
    'Egg Tray': 'egg-tray',
    'Tissue Core': 'tissue-core',
    'Paper Plates': 'paper-plates',
    'Plastic Straws': 'plastic-straws',
    'Torn Papers': 'torn-papers',
    'Whole Papers': 'whole-papers',
    // Segmented
    'Cup Rim': 'cup-rim',
    'Cup Body': 'cup-body',
    'Glass Bottle Body': 'glass-bottle-body',
    'Glass Bottle Lid': 'glass-bottle-lid',
    'Jar Body': 'jar-body',
    'Jar Lid': 'jar-lid',
    'Metal Can Lid': 'metal-can-lid',
    'Metal Can Base': 'metal-can-base',
    'Pet Bottle Base': 'pet-bottle-base',
    'Pet Bottle Cap': 'pet-bottle-cap',
    'Pet Bottle Neck': 'pet-bottle-neck',
    'Plastic Cutlery Handle': 'plastic-cutlery-handle',
    'Plastic Fork Tines': 'plastic-fork-tines',
    'Plastic Spoon Bowl': 'plastic-spoon-bowl',
  };

  // Function to open the bottom sheet for filters
  void _openFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 500, // Set a fixed height for the bottom sheet
          child: SingleChildScrollView(
            // Makes the content scrollable
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    LocalizationService.translate('sort_by'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.urbanist(
                      fontSize: 16,
                    ),
                  ),
                  ListTile(
                    title: Text(
                      LocalizationService.translate('popularity'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        selectedFilter = 'Popularity';
                        showFilteredProjects = true; // Show popular projects
                        filterApplied = true; // Mark filter as applied
                      });
                      Navigator.pop(context); // Close the bottom sheet
                    },
                  ),
                  ListTile(
                    title: Text(
                      LocalizationService.translate('alphabetical'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        selectedFilter = 'Alphabetical';
                        showFilteredProjects = true; // Show popular projects
                        filterApplied = true; // Mark filter as applied
                      });
                      Navigator.pop(context); // Close the bottom sheet
                    },
                  ),
                  SizedBox(height: 20),
                  Text(
                    LocalizationService.translate('sort_by_tags'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.urbanist(
                      fontSize: 16,
                    ),
                  ),
                  ...tagOptions.entries.map((entry) => ListTile(
                        title: Text(
                          entry.key,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.urbanist(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            selectedFilter = entry.value;
                            categoryFilter = '';
                            showFilteredProjects =
                                true; // Show popular projects
                            filterApplied = true; // Mark filter as applied
                          });
                          Navigator.pop(context); // Close the bottom sheet
                        },
                      )),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Function to handle text input and update search results
  void _onSearchChanged(String value) async {
    setState(() {
      searchQuery = value;
      isSearching = true;
    });

    if (searchQuery.isNotEmpty) {
      // Fetch search suggestions from Firestore
      var suggestions = await SearchFilters.getSearchSuggestions(searchQuery);
      setState(() {
        searchResults = suggestions;
      });
    } else {
      setState(() {
        searchResults = [];
        isSearching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80.0), // Set the custom height
        child: Container(
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 25.0), // Adjust this padding
              child: Text(
                LocalizationService.translate('upcycling_project_space'),
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    color: lightColorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: Icon(Icons.arrow_back, color: lightColorScheme.primary),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(top: 25.0, right: 8.0),
                child: StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('Users Credentials')
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    // Check if the snapshot data exists and is valid
                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      return const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Color.fromRGBO(46, 127, 60, 1)),
                      );
                    }

                    var userData =
                        snapshot.data!.data() as Map<String, dynamic>;

                    // Set default values in case the profile data is missing or null
                    String profilePicUrl = userData['profile_picture'] ?? '';
                    String initial = userData['profile_initial'] ?? '';
                    Color profileColor = userData['profile_color'] != null
                        ? Color(userData['profile_color'])
                        : lightColorScheme.primary;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ProfileScreen()),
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
                          backgroundImage: profilePicUrl.isNotEmpty
                              ? NetworkImage(profilePicUrl)
                              : null,
                          child: profilePicUrl.isEmpty
                              ? Text(
                                  initial,
                                  style: const TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            centerTitle: true,
            elevation: 0, // Remove shadow for a flat look
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search and Filter Row
              Row(
                children: [
                  // Search Bar
                  Expanded(
                    flex: 9, // This gives it 80% of the available space
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        onChanged: _onSearchChanged, // Update search query
                        decoration: InputDecoration(
                          hintText: 'Search by project name or category',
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
                              color: lightColorScheme
                                  .primary, // Set the outline border color to green
                              width: 3.0,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15.0),
                            borderSide: BorderSide(
                              color: lightColorScheme
                                  .primary, // Ensure the focused border color is also green
                              width: 3.0,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15.0),
                            borderSide: BorderSide(
                              color: lightColorScheme
                                  .primary, // Ensure the enabled border color is green
                              width: 2.0,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                      width: 8), // Space between search bar and filter icon
                  // Filter Icon
                  IconButton(
                    icon: Icon(Icons.tune, color: lightColorScheme.primary),
                    onPressed: _openFilterBottomSheet,
                  ),
                ],
              ),

              if (searchQuery.isNotEmpty && searchResults.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: searchResults.length,
                  itemBuilder: (context, index) {
                    var projectData =
                        searchResults[index].data() as Map<String, dynamic>;
                    return ListTile(
                      title: Text(projectData['name'] ?? 'No name'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProjectDetails(
                                projectId: searchResults[index].id),
                          ),
                        );
                      },
                    );
                  },
                ),

              if (!filterApplied) const SizedBox(height: 16),
              if (!filterApplied)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: Division(
                    text: LocalizationService.translate('be_creative_today'),
                    imagePath: 'assets/images/default/onboarding2.png',
                    onPressed: () {},
                  ),
                ),

              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 0.0, vertical: 14.0),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: lightColorScheme.primary,
                    borderRadius: BorderRadius.circular(30.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 3,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(4.0),
                  child: Padding(
                    padding: EdgeInsets.only(left: 12.0),
                    child: Text(
                      LocalizationService.translate('categories'),
                      textAlign: TextAlign.left,
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Color.fromARGB(255, 255, 255, 255),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Shrink categories when a filter is applied

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      categoryButton(
                          'assets/images/categories/0 all.png', 'All', 'all'),
                      categoryButton(
                          'assets/images/categories/1 pet-bottle.png',
                          'PET Bottles',
                          'pet-bottles'),
                      categoryButton(
                          'assets/images/categories/2 plastic-cutlery.png',
                          'Plastic Cutlery',
                          'plastic-cutlery'),
                      categoryButton('assets/images/categories/3 bags.png',
                          'Plastic Bags', 'plastic-bags'),
                      categoryButton(
                          'assets/images/categories/5 cd.png', 'CDs', 'cds'),
                      categoryButton('assets/images/categories/7 cups.png',
                          'Cups', 'cups'),
                      categoryButton('assets/images/categories/9 cardboard.png',
                          'Cardboard', 'cardboard'),
                      categoryButton('assets/images/categories/11 jars.png',
                          'Jars', 'jars'),
                      categoryButton(
                          'assets/images/categories/12 metal-can.png',
                          'Metal Cans',
                          'metal-cans'),
                      categoryButton('assets/images/categories/4 straws.png',
                          'Plastic Straws', 'plastic-straws'),
                      categoryButton('assets/images/categories/6 papers.png',
                          'Papers', 'papers'),
                      categoryButton('assets/images/categories/8 plate.png',
                          'Paper Plates', 'paper-plates'),
                      categoryButton(
                          'assets/images/categories/10 glass-bottle.png',
                          'Glass Bottles',
                          'glass-bottles'),
                    ],
                  ),
                ),
              ),
              // Projects Grid
              if (!filterApplied) SizedBox(height: 2),
              if (!filterApplied)
                Padding(
                  padding: EdgeInsets.only(top: 10.0, bottom: 3),
                  child: Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      LocalizationService.translate('popular_projects'),
                      textAlign: TextAlign.left,
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!filterApplied)
                ProjectsBuilder(
                  searchQuery: searchQuery,
                  selectedFilter: 'Popularity',
                  limit: 4, // No limit for selected filter
                  filter: '',
                )
              else
                Container(), // Hide popular projects if filter is active

              // All Projects Section
              if (!filterApplied)
                Padding(
                  padding: EdgeInsets.only(top: 10.0, bottom: 3),
                  child: Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      LocalizationService.translate('all_projects'),
                      textAlign: TextAlign.left,
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!filterApplied)
                ProjectsBuilder(
                  searchQuery: searchQuery,
                  selectedFilter: 'Alphabetical',
                  limit: 6, // No limit for selected filter
                  filter: '',
                )
              else
                Container(), // Hide all projects if filter is active

              if (!filterApplied)
                Container()
              else
                Padding(
                  padding: EdgeInsets.only(top: 10.0, bottom: 10),
                  child: Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      LocalizationService.translate('search_results'),
                      textAlign: TextAlign.left,
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),

              if (!filterApplied)
                Container()
              else
                ProjectsBuilder(
                  searchQuery: searchQuery,
                  selectedFilter: selectedFilter,
                  filter: '',
                  limit: 100, // No limit for selected filter
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget categoryButton(String iconPath, String title, String category) {
    return GestureDetector(
      onTap: () {
        setState(() {
          categoryFilter = category; // Set the category filter
          selectedFilter = category; // Update selected filter
          showFilteredProjects = true;
          filterApplied = true;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: lightColorScheme.primary,
                  width: 2.0,
                ),
              ),
              padding: EdgeInsets.all(4.0),
              child: CircleAvatar(
                radius: 25.0,
                backgroundImage: AssetImage(iconPath),
              ),
            ),
            SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.urbanist(
                textStyle: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: lightColorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
