import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ProjectPostingTutorial extends StatefulWidget {
  @override
  _ProjectPostingTutorialWidgetState createState() => _ProjectPostingTutorialWidgetState();
}

class _ProjectPostingTutorialWidgetState extends State<ProjectPostingTutorial> {
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentIndex = 0;

  final List<Map<String, String>> tutorialSteps = [
    {
      'image': 'assets/images/posting-tutorial/post1.gif',
      'description': 'To share your project with other RECO-users, go to the EcoSpace tab or your profile page.',
    },
    {
      'image': 'assets/images/posting-tutorial/post2.gif',
      'description': 'Click the “Add Project” button.',
    },
    {
      'image': 'assets/images/posting-tutorial/post3.gif',
      'description': 'Upload an image of your project and provide a title, description, and price.',
    },
    {
      'image': 'assets/images/posting-tutorial/post4.gif',
      'description': 'Click the “Sell” button.',
    },
    {
      'image': 'assets/images/posting-tutorial/post5.gif',
      'description': 'Once posted, your project details will be visible to other users.',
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
