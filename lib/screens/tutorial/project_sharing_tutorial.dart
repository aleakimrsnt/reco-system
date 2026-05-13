import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ProjectSharingTutorial extends StatefulWidget {
  @override
  _ProjectSharingTutorialWidgetState createState() => _ProjectSharingTutorialWidgetState();
}

class _ProjectSharingTutorialWidgetState extends State<ProjectSharingTutorial> {
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentIndex = 0;

  final List<Map<String, String>> tutorialSteps = [
    {
      'image': 'assets/images/sharing-tutorial/share1.gif',
      'description': 'After posting your project in the RECO-System App, you can share it on social media platforms such as Facebook and Messenger.',
    },
    {
      'image': 'assets/images/sharing-tutorial/share2.gif',
      'description': 'Click the “Share Your Project” button.',
    },
    {
      'image': 'assets/images/sharing-tutorial/share3.gif',
      'description': 'Select Facebook or Messenger.',
    },
    {
      'image': 'assets/images/sharing-tutorial/share4.gif',
      'description': 'On Facebook, copy the provided caption before posting.',
    },
    {
      'image': 'assets/images/sharing-tutorial/share5.gif',
      'description': 'On Messenger, choose a user to send the project details to.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onHorizontalDragUpdate: (details) {
            if (_currentIndex == 0 && details.primaryDelta! > 0) {
              return;
            }
          },
          child: CarouselSlider(
            carouselController: _carouselController,
            options: CarouselOptions(
              height: 390,
              autoPlay: false,
              enlargeCenterPage: true,
              viewportFraction: 0.9,
              enableInfiniteScroll: false,
              onPageChanged: (index, reason) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
            items: tutorialSteps.map((step) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 290,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          step['image']!,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    SizedBox(height: 5),
                    Flexible(
                      child: Text(
                        step['description']!,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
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
                _carouselController.jumpToPage(entry.key);
              },
              child: Container(
                width: 10,
                height: 10,
                margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentIndex == entry.key ? Colors.green : Colors.grey,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
