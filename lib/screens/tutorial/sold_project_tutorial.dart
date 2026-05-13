import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

class MarkAsSoldTutorial extends StatefulWidget {
  @override
  _MarkAsSoldTutorialWidgetState createState() => _MarkAsSoldTutorialWidgetState();
}

class _MarkAsSoldTutorialWidgetState extends State<MarkAsSoldTutorial> {
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentIndex = 0;

  final List<Map<String, String>> tutorialSteps = [
    {
      'image': 'assets/images/sold-project-tutorial/1.gif',
      'description': 'Open your project listing.',
    },
    {
      'image': 'assets/images/sold-project-tutorial/2.gif',
      'description': 'Click the options menu (three dots) in the upper right corner.',
    },
    {
      'image': 'assets/images/sold-project-tutorial/3.gif',
      'description': 'Select “Update Post”.',
    },
    {
      'image': 'assets/images/sold-project-tutorial/4.gif',
      'description': 'In the “Mark As” section, choose “Sold”.',
    },
    {
      'image': 'assets/images/sold-project-tutorial/5.gif',
      'description': 'Enter the buyer’s name (optional).',
    },
    {
      'image': 'assets/images/sold-project-tutorial/6.gif',
      'description': 'Add the purchase date.',
    },
    {
      'image': 'assets/images/sold-project-tutorial/7.gif',
      'description': 'Click “Update” to save the changes.',
    },
    {
      'image': 'assets/images/sold-project-tutorial/8.gif',
      'description': 'The project is now labeled under “Sold” in the project listings and “Sold Projects” tab in your profile.',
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
              height: 380,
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
                      height: 300,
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
