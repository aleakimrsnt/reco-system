import 'package:flutter/material.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/screens/login_screen.dart';
import 'package:reco_system/screens/services/localization_service.dart'
    as Localization;
import 'package:reco_system/theme/theme.dart'; // Update path if needed

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  _OnboardingPageState createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late PageController _pageController;
  int _currentPage = 0;
  late Future<void> _languageLoadFuture;

  // Declare onboardingItems inside the future that loads the language.
  late List<OnboardingItem> onboardingItems;

  void _showLanguageSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Choose Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.language, color: lightColorScheme.primary),
                title: Text('English'),
                onTap: () {
                  _changeLanguage('english');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.language, color: lightColorScheme.primary),
                title: Text('Tagalog'),
                onTap: () {
                  _changeLanguage('tagalog');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _languageLoadFuture = _loadLanguage(); // Load the initial language
  }

  Future<void> _loadLanguage() async {
    await Localization.LocalizationService.loadLanguage('english');
    setState(() {
      onboardingItems = [
        OnboardingItem(
          image: 'assets/images/default/onboarding1.png',
          phrase: LocalizationService.translate('first_onboarding'),
          index: 0,
        ),
        OnboardingItem(
          image: 'assets/images/default/onboarding2.png',
          phrase: LocalizationService.translate('second_onboarding'),
          index: 1,
        ),
        OnboardingItem(
          image: 'assets/images/default/onboarding3.png',
          phrase: LocalizationService.translate('third_onboarding'),
          index: 2,
        ),
      ];
    });
  }

  void _changeLanguage(String languageCode) async {
    await Localization.LocalizationService.loadLanguage(languageCode);
    setState(() {
      onboardingItems = [
        OnboardingItem(
          image: 'assets/images/default/onboarding1.png',
          phrase: LocalizationService.translate('first_onboarding'),
          index: 0,
        ),
        OnboardingItem(
          image: 'assets/images/default/onboarding2.png',
          phrase: LocalizationService.translate('second_onboarding'),
          index: 1,
        ),
        OnboardingItem(
          image: 'assets/images/default/onboarding3.png',
          phrase: LocalizationService.translate('third_onboarding'),
          index: 2,
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            Color.fromARGB(255, 234, 236, 234), // Set the background color
        elevation: 0, // Remove the shadow
        actions: [
          IconButton(
            icon: Icon(Icons.translate,
                size: 20,
                color: Colors.black), // Adjust the icon color and size
            onPressed:
                _showLanguageSelectionDialog, // Method to handle language selection
          ),
        ],
      ),

      backgroundColor:
          const Color.fromARGB(255, 234, 236, 234), // Set the background color
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: onboardingItems.length,
              onPageChanged: (int index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return OnboardingItemWidget(
                  item: onboardingItems[index],
                  currentPage: _currentPage,
                  pageController: _pageController,
                );
              },
            ),
          ),
          SizedBox(
            height: 50, // Adjust the height to fit the dot indicator properly
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                onboardingItems.length,
                (index) => GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentPage = index;
                    });
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    width: _currentPage == index ? 15.0 : 11.0,
                    height: _currentPage == index ? 15.0 : 11.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == index
                          ? const Color.fromARGB(255, 41, 75, 54)
                          : Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (_currentPage == OnboardingItem.lastItemIndex()) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.ease,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  const Color.fromARGB(255, 50, 85, 62), // Set the button color
              minimumSize:
                  const Size(250, 60), // Adjust the button width and height
            ),
            child: Text(
              _currentPage == OnboardingItem.lastItemIndex()
                  ? LocalizationService.translate('get_started')
                  : LocalizationService.translate('next'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold, // Set the text color
                letterSpacing: 2.0, // Adjust the letter spacing
              ),
            ),
          ),
          const SizedBox(height: 30), // Add space before the button
        ],
      ),
    );
  }
}

class OnboardingItemWidget extends StatelessWidget {
  final OnboardingItem item;
  final int currentPage;
  final PageController pageController;

  const OnboardingItemWidget({
    super.key,
    required this.item,
    required this.currentPage,
    required this.pageController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          item.image,
          width: 400, // Adjust the width as needed
          height: 400, // Adjust the height as needed (reduced space)
        ),
        const SizedBox(
            height: 10), // Adjust the space between the image and the phrase
        Container(
          margin: const EdgeInsets.symmetric(
              horizontal: 20.0), // Adjust left and right margins
          child: Text(
            item.phrase,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF12372A),
              letterSpacing: 2.0,
            ),
          ),
        ),
      ],
    );
  }
}

class OnboardingItem {
  final String image;
  final String phrase;
  final int index;

  OnboardingItem({
    required this.image,
    required this.phrase,
    required this.index,
  });

  bool get isLast => index == OnboardingItem.lastItemIndex();

  static int lastItemIndex() => 2;
}
