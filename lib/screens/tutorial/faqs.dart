import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FAQsScreen extends StatefulWidget {
  @override
  _FAQsScreenState createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  int? _expandedFAQIndex; // Track which FAQ is currently expanded

  final List<Map<String, String>> faqs = [
    {
      'question': 'What does the scanning feature do?',
      'answer':
          'The scanning feature of the application identifies recyclable materials, including plastic bottles, plastic bags, plastic utensils, cardboard, paper, CDs, plastic straws, plastic and paper cups, paper plates, plastic and glass jars, and metal cans. It works by using your device’s camera or allowing you to upload images.'
    },
    {
      'question': 'Does the application support either delivery or payment methods?',
      'answer':
          'As of now, the application does not have a built-in option for delivery or payment. If you buy something, you will need to discuss payment and delivery directly with the seller.'
    },
    {
      'question': 'After uploading an image, what happens next?',
      'answer':
          'The application will analyze the image. If it detects a recyclable material, it will label it right away. If the material has different parts, they will also be identified and separated so you can choose from them. Then, the app will suggest DIY project recommendations for each part.'
    },
  ];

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
                "FAQs",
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
              ...faqs.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, String> faq = entry.value;
                return _buildFAQCard(index, faq['question']!, faq['answer']!);
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  /// Expandable FAQ card widget
  Widget _buildFAQCard(int index, String question, String answer) {
    bool isExpanded = _expandedFAQIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _expandedFAQIndex = isExpanded ? null : index;
        });
      },
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.green),
        ),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.green),
                ],
              ),
              if (isExpanded)
                Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Text(
                    answer,
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
