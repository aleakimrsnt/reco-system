import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // For Firestore
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/diy%20projects/project_details.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:reco_system/widgets/floating_navbar.dart';

class MaterialDetected extends StatelessWidget {
  final String tag;
  final double confidence;

  const MaterialDetected({
    Key? key,
    required this.tag,
    required this.confidence,
  }) : super(key: key);

  // Placeholder function to return a different image based on the tag
  String _getImageFromTag(String tag) {
    switch (tag.toLowerCase()) {
      // Detected
      case 'cds':
        return 'assets/images/material-detected/CDs.png';
      case 'plastic-bags':
        return 'assets/images/material-detected/plastic-bags.png';
      case 'used-boxes':
        return 'assets/images/material-detected/used-boxes.png';
      case 'egg-tray':
        return 'assets/images/material-detected/egg-tray.png';
      case 'tissue-core':
        return 'assets/images/material-detected/tissue-core.png';
      case 'paper-plates':
        return 'assets/images/material-detected/paper-plates.png';
      case 'plastic-straws':
        return 'assets/images/material-detected/plastic-straws.png';
      case 'torn-papers':
        return 'assets/images/material-detected/torn-papers.png';
      case 'whole-papers':
        return 'assets/images/material-detected/whole-papers.png';
      case 'magazines':
        return 'assets/images/material-detected/magazines.png';

      // Segmented
      case 'cup-body':
        return 'assets/images/material-detected/cup-body.png';
      case 'cup-rim':
        return 'assets/images/material-detected/cup-rim.png';
      case 'glass-bottle-body':
        return 'assets/images/material-detected/glass-bottle-base.png';
      case 'glass-bottle-lid':
        return 'assets/images/material-detected/glass-bottle-lid.png';
      case 'jar-body':
        return 'assets/images/material-detected/plastic-jar-body.png';
      case 'jar-lid':
        return 'assets/images/material-detected/plastic-jar-lid.png';
      case 'metal-can-base':
        return 'assets/images/material-detected/metal-can-base.png';
      case 'metal-can-lid':
        return 'assets/images/material-detected/metal-can-lid.png';
      case 'pet-bottle-base':
        return 'assets/images/material-detected/pet-bottle-base.png';
      case 'pet-bottle-cap':
        return 'assets/images/material-detected/pet-bottle-cap.png';
      case 'pet-bottle-neck':
        return 'assets/images/material-detected/pet-bottle-neck.png';
      case 'plastic-cutlery-handle':
        return 'assets/images/material-detected/plastic-cutlery-handle.png';
      case 'plastic-fork-tines':
        return 'assets/images/material-detected/plastic-fork-tines.png';
      case 'plastic-spoon-bowl':
        return 'assets/images/material-detected/plastic-spoon-bowl.png';
      default:
        return 'assets/images/scanner_pic.png';
    }
  }

  String _getNameFromTag(String tag) {
    switch (tag.toLowerCase()) {
      // Detected
      case 'cds':
        return 'CDs';
      case 'plastic-bags':
        return 'Plastic Bags';
      case 'used-boxes':
        return 'Used Boxes';
      case 'egg-tray':
        return 'Egg Tray';
      case 'tissue-core':
        return 'Tissue Core';
      case 'paper-plates':
        return 'Paper Plates';
      case 'plastic-straws':
        return 'Plastic Straws';
      case 'torn-papers':
        return 'Torn Papers';
      case 'whole-papers':
        return 'Whole Papers';
      case 'magazines':
        return 'Magazines';

      // Segmented
      case 'cup-body':
        return 'Cup Body';
      case 'cup-rim':
        return 'Cup Rim';
      case 'glass-bottle-body':
        return 'Glass Bottle Body';
      case 'glass-bottle-lid':
        return 'Glass Bottle Lid';
      case 'jar-body':
        return 'Plastic Jar Body';
      case 'jar-lid':
        return 'Plastic Jar Lid';
      case 'metal-can-base':
        return 'Metal Can Base';
      case 'metal-can-lid':
        return 'Metal Can Lid';
      case 'pet-bottle-base':
        return 'Pet Bottle Base';
      case 'pet-bottle-cap':
        return 'Pet Bottle Cap';
      case 'pet-bottle-neck':
        return 'Pet Bottle Neck';
      case 'plastic-cutlery-handle':
        return 'Plastic Cutlery Handle';
      case 'plastic-fork-tines':
        return 'Plastic Fork Tines';
      case 'plastic-spoon-bowl':
        return 'Plastic Spoon Bowl';
      case 'glass-bottles':
        return 'Glass Bottles';
      case 'plastic-jar':
        return 'Plastic Jar';
      default:
        return 'Segmented Part';
    }
  }

  String _getDescriptionFromTag(String tag) {
    switch (tag.toLowerCase()) {
      // Detected
      case 'cds':
        return 'Compact discs, used for storing data or music.';
      case 'plastic-bags':
        return 'Flexible bags made of plastic, often used for carrying items.';
      case 'used-boxes':
        return 'Recyclable material made from thick paper, often used for packaging.';
      case 'egg-tray':
        return 'A tray designed to hold eggs, often made from molded paper pulp.';
      case 'tissue-core':
        return 'The cardboard tube in the center of a tissue roll.';
      case 'paper-plates':
        return 'Flat, disposable plates made from paper material.';
      case 'plastic-straws':
        return 'Thin tubes made of plastic used for drinking.';
      case 'torn-papers':
        return 'Scattered fragments of ripped paper.';
      case 'whole-papers':
        return 'Intact and unblemished sheets.';
      // Segmented
      case 'cup-rim':
        return 'The top edge of the cup, often where the mouth touches.';
      case 'cup-body':
        return 'The main cylindrical portion of the cup, holding the contents.';
      case 'glass-bottle-body':
        return 'The bottom portion of a glass bottle, typically flat.';
      case 'glass-bottle-lid':
        return 'The top portion of a glass bottle, usually sealed with a cap.';
      case 'jar-body':
        return 'The main part of the plastic jar, which holds the contents.';
      case 'jar-lid':
        return 'The top portion of the plastic jar, typically screw-on or snap-on.';
      case 'metal-can-lid':
        return 'The top part of the metal can, often sealed tightly.';
      case 'metal-can-base':
        return 'The bottom part of the metal can, usually flat or slightly curved.';
      case 'pet-bottle-base':
        return 'Bottom part of the pet bottle.';
      case 'pet-bottle-cap':
        return 'Top part of the pet bottle.';
      case 'pet-bottle-neck':
        return 'Middle part of the pet bottle leading to the cap.';
      case 'plastic-cutlery-handle':
        return 'The handle portion of the plastic cutlery.';
      case 'plastic-fork-tines':
        return 'The prongs of the plastic fork.';
      case 'plastic-spoon-bowl':
        return 'The rounded bowl portion of the plastic spoon.';
      default:
        return 'Segmented Part';
    }
  }

  // Function to fetch the DIY projects from Firestore where 'tags' matches the provided tag
  Stream<QuerySnapshot> _getDIYProjects() {
    return FirebaseFirestore.instance
        .collection('DIY Projects')
        .where('tags', isEqualTo: tag)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              // 🔒 Fixed Material Detected Section
              Container(
                height: 400, // or try 420 if needed for more breathing room
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 242, 248, 243),
                      Color.fromARGB(255, 233, 255, 237),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.30, 1.0],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      offset: Offset(0, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.of(context).pop(),
                          color: const Color.fromRGBO(46, 127, 60, 1),
                          iconSize: 28,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Center(
                            child: Text(
                              LocalizationService.translate(
                                  'material_detected'),
                              style: GoogleFonts.urbanist(
                                textStyle: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: lightColorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // balance right side of row
                      ],
                    ),
                    const SizedBox(height: 16),
                    Image.asset(
                      _getImageFromTag(tag),
                      width: 150,
                      height: 150,
                    ),
                    Text(
                      LocalizationService.translate('you_have'),
                      style: GoogleFonts.urbanist(
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 54, 54, 54),
                        ),
                      ),
                    ),
                    Text(
                      _getNameFromTag(tag).toUpperCase(),
                      style: GoogleFonts.urbanist(
                        textStyle: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: lightColorScheme.primary,
                        ),
                      ),
                    ),
                    Text(
                      _getDescriptionFromTag(tag),
                      style: GoogleFonts.urbanist(
                        textStyle: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 15,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 🔃 Scrollable Project Section (takes remaining space)
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _getDIYProjects(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(LocalizationService.translate(
                            'error_loading_data')),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              lightColorScheme.primary),
                        ),
                      );
                    }

                    final data = snapshot.data?.docs;

                    if (data == null || data.isEmpty) {
                      return Center(
                        child: Text(LocalizationService.translate(
                            'no_projects_available')),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final project = data[index];
                        final projectName = project['name'] ?? 'Unnamed';
                        final projectImage = project['image'] ?? '';

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 16.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ProjectDetails(projectId: project.id),
                                ),
                              );
                            },
                            child: Container(
                              height: 150,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: projectImage.isNotEmpty
                                    ? DecorationImage(
                                        image: NetworkImage(projectImage),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                                color: Colors.grey[300],
                              ),
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 10,
                                    left: 10,
                                    child: Text(
                                      projectName,
                                      style: GoogleFonts.urbanist(
                                        textStyle: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          shadows: [
                                            Shadow(
                                              offset: Offset(1, 1),
                                              blurRadius: 4.0,
                                              color: Colors.black45,
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 18,
                                    top: 0,
                                    bottom: 0,
                                    child: Center(
                                      child: Icon(
                                        Icons.arrow_forward_ios,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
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
              ),
            ],
          ),

          // 🟢 Floating Bottom Widget
          FloatingContainer(),
        ],
      ),
    );
  }
}
