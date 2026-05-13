import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:reco_system/screens/scanner/scanner.dart';

class ScanningTutorial extends StatefulWidget {
  @override
  _ScanningTutorialWidgetState createState() => _ScanningTutorialWidgetState();
}

class _ScanningTutorialWidgetState extends State<ScanningTutorial> {
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  int _currentIndex = 0;

  final List<Map<String, String>> tutorialSteps = [
    {
      'image': 'assets/images/scanning-tutorial/scan 1.gif',
      'description': 'Tap the Scanning button on the home page.',
    },
    {
      'image': 'assets/images/scanning-tutorial/scan 2.gif',
      'description':
          'Capture a photo or upload an image of your recyclable material.',
    },
    {
      'image': 'assets/images/scanning-tutorial/scan 3.gif',
      'description': 'Tap the label that identifies the recyclable material.',
    },
    {
      'image': 'assets/images/scanning-tutorial/scan 4.gif',
      'description':
          'If the material has multiple parts (e.g., bottle cap, jar lid, plastic fork handle), they will be identified separately.',
    },
    {
      'image': 'assets/images/scanning-tutorial/scan 5.gif',
      'description': 'Tap the label of a specific part to explore its details.',
    },
    {
      'image': 'assets/images/scanning-tutorial/scan 6.gif',
      'description':
          'DIY project recommendations will be displayed based on the material type.',
    },
    {
      'image': 'assets/images/scanning-tutorial/scan 7.gif',
      'description':
          'Each part of the material may have different DIY project suggestions.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 20),
        GestureDetector(
          onHorizontalDragUpdate: (details) {
            // Prevents swiping left when at the first index
            if (_currentIndex == 0 && details.primaryDelta! > 0) {
              return;
            }
          },
          child: CarouselSlider(
            carouselController: _carouselController,
            options: CarouselOptions(
              height: 350,
              autoPlay: false,
              enlargeCenterPage: true,
              viewportFraction: 0.9,
              enableInfiniteScroll: false, // Prevents looping
              onPageChanged: (index, reason) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
            items: tutorialSteps.map((step) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          step['image']!,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Flexible(
                      child: Text(
                        step['description']!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: tutorialSteps.asMap().entries.map((entry) {
            return GestureDetector(
              onTap: () {
                _carouselController
                    .jumpToPage(entry.key); // Uses jumpToPage correctly
              },
              child: Container(
                width: 10,
                height: 10,
                margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      _currentIndex == entry.key ? Colors.green : Colors.grey,
                ),
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 20),
        if (_currentIndex == tutorialSteps.length - 1)
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Scanner()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              "Now you can try scanning your recyclable material!",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ),
      ],
    );
  }
}
