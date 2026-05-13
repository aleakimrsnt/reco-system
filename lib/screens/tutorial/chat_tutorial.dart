import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ChatTutorial extends StatefulWidget {
  @override
  _ChatTutorialWidgetState createState() => _ChatTutorialWidgetState();
}

class _ChatTutorialWidgetState extends State<ChatTutorial> {
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentIndex = 0;

  final List<Map<String, String>> tutorialSteps = [
    {
      'image': 'assets/images/chat-tutorial/chat1.gif',
      'description': 'In the EcoSpace, click “View More” in the products for sale section.',
    },
    {
      'image': 'assets/images/chat-tutorial/chat2.gif',
      'description': 'While scrolling through the projects for sale, select a project that interests you.',
    },
    {
      'image': 'assets/images/chat-tutorial/chat3.gif',
      'description': 'Click the “Message Seller” button to start a conversation with the seller.',
    },
    {
      'image': 'assets/images/chat-tutorial/chat4.gif',
      'description': 'You can now chat with the seller through a private in-app message.',
    },
    {
      'image': 'assets/images/chat-tutorial/chat5.gif',
      'description': 'The conversation will be available in the in-app inbox that can be accessed in the EcoSpace.',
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
