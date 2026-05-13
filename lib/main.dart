import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:reco_system/firebase_options.dart';
import 'package:reco_system/screens/navigation.dart';
import 'package:reco_system/screens/product%20listing/add_products.dart';
import 'package:reco_system/screens/product%20listing/product_details.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:reco_system/screens/scanner/scanner.dart';
import 'package:reco_system/screens/services/notification_services.dart';
import 'package:reco_system/screens/splash_screen.dart';
import 'package:reco_system/screens/services/localization_service.dart'
    as Localization;
import 'package:uni_links/uni_links.dart';
import 'dart:async';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class DeepLinkHandler {
  static final DeepLinkHandler _instance = DeepLinkHandler._internal();
  factory DeepLinkHandler() => _instance;
  DeepLinkHandler._internal();

  // Use the global navigator key to navigate from anywhere
  void initDynamicLinks() async {
    // Handle links when app is already running
    FirebaseDynamicLinks.instance.onLink.listen((dynamicLinkData) {
      _handleDeepLink(dynamicLinkData.link);
    }).onError((error) {
      print('Deep link error: $error');
    });

    // Handle links when app is started by clicking on a link
    final PendingDynamicLinkData? data =
        await FirebaseDynamicLinks.instance.getInitialLink();
    if (data != null) {
      _handleDeepLink(data.link);
    }
  }

  void _handleDeepLink(Uri? uri) {
    if (uri == null) return;

    print('Handling dynamic link: $uri');

    // Handle product links
    if (uri.path.contains('product-') || uri.path.contains('product/')) {
      // Extract product ID
      String? productId;

      // Try to get from query parameters first
      if (uri.queryParameters.containsKey('id')) {
        productId = uri.queryParameters['id'];
      }
      // Otherwise extract from path
      else {
        final pathSegments = uri.pathSegments;
        for (final segment in pathSegments) {
          if (segment.startsWith('product-')) {
            productId = segment.substring('product-'.length);
            break;
          } else if (segment == 'product' &&
              pathSegments.indexOf(segment) < pathSegments.length - 1) {
            productId = pathSegments[pathSegments.indexOf(segment) + 1];
            break;
          }
        }
      }

      if (productId != null) {
        _navigateToProductDetails(productId);
      }
    }
  }

  void _navigateToProductDetails(String productId, {String? username}) async {
    // Fetch product data from Firestore
    try {
      DocumentSnapshot productSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .doc(productId)
          .get();

      if (productSnapshot.exists) {
        final data = productSnapshot.data() as Map<String, dynamic>;

        // Use the username from the deep link if available, otherwise use the one from Firestore
        final displayUsername = username ?? data['username'] ?? '';

        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(
              productId: productId,
              name: data['name'] ?? '',
              description: data['description'] ?? '',
              markedAs: data['markedAs'] ?? 'For Sale',
              classTags: data['classTags'] ?? '',
              price: data['price'] ?? 0.0,
              imageUrl: data['image'] ?? '',
              sellerUsername: displayUsername, // Use our determined username
              sellerId: data['sellerId'] ?? '',
              createdAt: data['createdAt'] != null
                  ? (data['createdAt'] as Timestamp).toDate()
                  : DateTime.now(),
            ),
          ),
        );
      } else {
        print("Product with ID $productId not found");
      }
    } catch (e) {
      print("Error fetching product data: $e");
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Localization.LocalizationService.loadLanguage('english');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.instance.initialize();
  FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  await analytics.logAppOpen();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  User? user = FirebaseAuth.instance.currentUser;
  Widget initialScreen = user != null ? Navigation() : SplashScreen();
  final fcmToken = await FirebaseMessaging.instance.getToken();
  print('FCM Token: $fcmToken');

  // Initialize deep link handler
  final deepLinkHandler = DeepLinkHandler();

  // Run the app
  runApp(MyApp(
    initialScreen: initialScreen,
    deepLinkHandler: deepLinkHandler,
  ));

  // Initialize deep linking after app is running
  deepLinkHandler.initDynamicLinks();
}

class MyApp extends StatefulWidget {
  final Widget initialScreen;
  final DeepLinkHandler deepLinkHandler;

  const MyApp({
    Key? key,
    required this.initialScreen,
    required this.deepLinkHandler,
  }) : super(key: key);

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription? _linkSubscription;

  @override
  void initState() {
    super.initState();
    initUniLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  // Handle incoming links
  Future<void> initUniLinks() async {
    // Handle app start from link
    try {
      final initialLink = await getInitialLink();
      if (initialLink != null) {
        _handleLink(initialLink);
      }
    } catch (e) {
      print('Error getting initial link: $e');
    }

    // Handle links when app is already running
    _linkSubscription = linkStream.listen((String? link) {
      if (link != null) {
        _handleLink(link);
      }
    }, onError: (err) {
      print('Error in link stream: $err');
    });
  }

  void _handleLink(String link) {
    print('Received uni_links link: $link');

    try {
      final uri = Uri.parse(link);

      // Debug info
      print('URI scheme: ${uri.scheme}');
      print('URI path: ${uri.path}');
      print('URI path segments: ${uri.pathSegments}');
      print('URI query parameters: ${uri.queryParameters}');

      // Handle recosystem://product/{productId} format
      if (uri.scheme == 'recosystem') {
        String? productId;
        String? username = uri.queryParameters['user'];

        if (uri.pathSegments.isNotEmpty) {
          // This handles the case when the URL is recosystem://product/jtP2uOaFKMl5C8iG1aTh
          productId = uri.pathSegments[0];
          print('Found productId from first path segment: $productId');
        }
        // First check if the URI contains just the product ID directly
        if (uri.pathSegments.isNotEmpty) {
          // This handles the case when the URL is recosystem://product/jtP2uOaFKMl5C8iG1aTh
          productId = uri.pathSegments[0];
          print('Found productId from first path segment: $productId');
        }

        // If not found, check if path is in format /product/{productId}
        if ((productId == null || productId.isEmpty) &&
            uri.pathSegments.length >= 2 &&
            uri.pathSegments[0] == 'product') {
          productId = uri.pathSegments[1];
          print('Found productId from product path: $productId');
        }

        // If still not found, check query parameters
        if (productId == null || productId.isEmpty) {
          if (uri.queryParameters.containsKey('id')) {
            productId = uri.queryParameters['id'];
            print('Found productId from id parameter: $productId');
          } else if (uri.queryParameters.containsKey('product')) {
            productId = uri.queryParameters['product'];
            print('Found productId from product parameter: $productId');
          }
        }

        if (productId != null && productId.isNotEmpty) {
          // Navigate to product details
          print('Navigating to product with ID: $productId');
          widget.deepLinkHandler._navigateToProductDetails(productId);
        } else {
          print('Product ID not found in the link: $link');
        }

        if (productId != null && productId.isNotEmpty) {
          // Navigate to product details
          print('Navigating to product with ID: $productId');
          widget.deepLinkHandler
              ._navigateToProductDetails(productId, username: username);
        } else {
          print('Product ID not found in the link: $link');
        }
      } else if (uri.host == 'reco-system.github.io') {
        String? productId;
        String? username = uri.queryParameters['user'];

        // Check query parameters
        if (uri.queryParameters.containsKey('id')) {
          productId = uri.queryParameters['id'];
        } else if (uri.queryParameters.containsKey('product')) {
          productId = uri.queryParameters['product'];
        }

        // Rest of the existing code...

        if (productId != null && productId.isNotEmpty) {
          widget.deepLinkHandler
              ._navigateToProductDetails(productId, username: username);
        } else {
          print('Product ID not found in web link: $link');
        }
      }
      // Rest of the method for handling web links...
    } catch (e) {
      print('Error parsing link: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'RECO-System',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: widget.initialScreen,
      routes: {
        '/navigation': (context) => Navigation(),
        '/scanner': (context) => Scanner(),
        '/add_product': (context) => AddProductScreen(),
      },
    );
  }
}
