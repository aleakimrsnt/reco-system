import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/tutorial/tutorial.dart'; // Import TutorialScreen
import 'package:reco_system/screens/tutorial/faqs.dart'; // Import FAQs Screen

class HelpScreen extends StatelessWidget {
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
                "RECO-ssist",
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
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tutorial Section
            GestureDetector(
              onTap: () {
                // Navigate to TutorialScreen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TutorialScreen(),
                  ),
                );
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.school, size: 30, color: Colors.green),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "RECO-System Tutorial",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),

            // FAQs Section
            GestureDetector(
              onTap: () {
                // Navigate to FAQ Screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FAQsScreen(),
                  ),
                );
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.question_answer, size: 30, color: Colors.green),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "FAQs",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
