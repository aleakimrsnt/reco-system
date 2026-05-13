import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ProjectSpaceNavigation extends StatefulWidget {
  @override
  _ProjectSpaceNavigationWidgetState createState() => _ProjectSpaceNavigationWidgetState();
}

class _ProjectSpaceNavigationWidgetState extends State<ProjectSpaceNavigation> {
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentIndex = 0;

  final List<Map<String, String>> tutorialSteps = [
    {
      'image': 'assets/images/project-space/navi1.gif',
      'description': 'In the Home tab, click “Upcycling Project Space”.',
    },
    {
      'image': 'assets/images/project-space/navi2.gif',
      'description': 'This page displays all upcycling project recommendations.',
    },
    {
      'image': 'assets/images/project-space/navi3.gif',
      'description': 'Projects can be sorted by categories of recyclable materials, such as PET bottles, plastic bags, plastic cutlery, CDs, etc.',
    },
    {
      'image': 'assets/images/project-space/navi4.gif',
      'description': 'Select a category to view specific projects based on the chosen material.',
    },
    {
      'image': 'assets/images/project-space/navi5.gif',
      'description': 'Projects can also be sorted by popularity or alphabetically.',
    },
    {
      'image': 'assets/images/project-space/navi6.gif',
      'description': 'Additionally, they can be filtered by material parts such as bottle cap, bottle neck, cup rim, etc.',
    },
    {
      'image': 'assets/images/project-space/navi7.gif',
      'description': 'When you select a project, a step-by-step tutorial will be available. Click “Start DIY Project” to begin.',
    },
    {
      'image': 'assets/images/project-space/navi8.gif',
      'description': 'Track your progress by clicking the checklist button in the upper right corner.',
    },
    {
      'image': 'assets/images/project-space/navi9.gif',
      'description': 'After completing a step, click “Mark as Done”, then click Next to proceed to the next step.',
    },
    {
      'image': 'assets/images/project-space/navi10.gif',
      'description': 'If you are unable to finish your project, you can save your progress and continue later.',
    },
    {
      'image': 'assets/images/project-space/navi11.gif',
      'description': 'You can view your progress back in Home tab, in the “Continue On-Going Projects” section and cnavilick View more, and now you can see the list of DIY Project Tutorials that you wish to continue doing.',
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
              height: 400,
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
                    SizedBox(height: 20),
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
