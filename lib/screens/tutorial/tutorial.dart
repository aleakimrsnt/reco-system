import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/tutorial/chat_tutorial.dart';
import 'package:reco_system/screens/tutorial/project_posting_tutorial.dart';
import 'package:reco_system/screens/tutorial/project_sharing_tutorial.dart';
import 'package:reco_system/screens/tutorial/project_space_navi.dart';
import 'package:reco_system/screens/tutorial/sold_project_tutorial.dart';
import 'scanning_tutorial.dart';

class TutorialScreen extends StatefulWidget {
  @override
  _TutorialScreenState createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int? _expandedIndex; // Track which card is currently expanded

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(64), // Increased height for padding
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(16)), // Rounded bottom corners
          child: AppBar(
            backgroundColor: Colors.green[700],
            elevation: 4,
            centerTitle: true,
            title: Padding(
              padding: EdgeInsets.only(top: 10), // Padding above title
              child: Text(
                "RECO-System Tutorial",
                style: GoogleFonts.urbanist(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
            leading: Padding(
              padding: EdgeInsets.only(top: 10), // Padding above back button
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              _buildExpandableCard(
                index: 0,
                title: "Scanning Recyclable Material",
                iconPath: "assets/images/default/icon.png",
                expandedContent: ScanningTutorial(),
              ),
              SizedBox(height: 10),
              _buildExpandableCard(
                index: 1,
                title: "Buyer-Seller Chat",
                iconPath: "assets/images/default/icon.png",
                expandedContent:
                    ChatTutorial(), // Replace with ChatTutorial() when available
              ),
              SizedBox(height: 10),
              _buildExpandableCard(
                index: 2,
                title: "Posting your Project",
                iconPath: "assets/images/default/icon.png",
                expandedContent:
                    ProjectPostingTutorial(), // Replace with ProjectPostingTutorial() when available
              ),
              SizedBox(height: 10),
              _buildExpandableCard(
                index: 3,
                title: "Sharing Your Project",
                iconPath: "assets/images/default/icon.png",
                expandedContent:
                    ProjectSharingTutorial(), // Replace with ProjectSharingTutorial() when available
              ),
              SizedBox(height: 10),
              _buildExpandableCard(
                index: 4,
                title: "Marking Project as Sold",
                iconPath: "assets/images/default/icon.png",
                expandedContent:
                    MarkAsSoldTutorial(), // Replace with ProjectSharingTutorial() when available
              ),
              SizedBox(height: 10),
              _buildExpandableCard(
                index: 5,
                title: "Upcycling Project Space Navigation",
                iconPath: "assets/images/default/icon.png",
                expandedContent:
                    ProjectSpaceNavigation(), // Replace with ProjectSharingTutorial() when available
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Expandable card widget for tutorials
  Widget _buildExpandableCard({
    required int index,
    required String title,
    required String iconPath,
    required Widget expandedContent,
  }) {
    bool isExpanded = _expandedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _expandedIndex = isExpanded ? null : index;
        });
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset(iconPath, width: 30, height: 30),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(title,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
              if (isExpanded)
                Padding(
                    padding: EdgeInsets.only(top: 10), child: expandedContent),
            ],
          ),
        ),
      ),
    );
  }
}
