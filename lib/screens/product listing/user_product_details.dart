import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_url_shortener/flutter_url_shortener.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/product%20listing/edit_product_screen.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:audioplayers/audioplayers.dart';

class UserProductDetailsScreen extends StatefulWidget {
  final String productId;
  final String name;
  final String description;
  final String markedAs;
  final String soldTo;
  final String classTags;
  final dynamic price;
  final String imageUrl;
  final dynamic createdAt; // Make sure this can handle date/time formats

  UserProductDetailsScreen({
    required this.productId,
    required this.name,
    required this.description,
    required this.markedAs,
    required this.soldTo,
    required this.price,
    required this.imageUrl,
    required this.createdAt,
    required this.classTags,
  });

  @override
  _UserProductDetailsScreenState createState() =>
      _UserProductDetailsScreenState();
}

class _UserProductDetailsScreenState extends State<UserProductDetailsScreen> {
  late int productId;
  late String name;
  late String description;
  late String markedAs;
  late double price;
  int? quantity;
  late String imageUrl;
  late String classTags;
  late DateTime createdAt;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late String soldTo;
  DateTime? soldDate; // Add soldDate field

  @override
  void initState() {
    super.initState();
    // Initialize with the provided data
    name = widget.name;
    description = widget.description;
    price =
        widget.price is int ? (widget.price as int).toDouble() : widget.price;
    markedAs = widget.markedAs;
    imageUrl = widget.imageUrl;
    soldTo = widget.soldTo;
    classTags = widget.classTags;
    createdAt = widget.createdAt is DateTime
        ? widget.createdAt
        : DateTime.fromMillisecondsSinceEpoch(widget.createdAt);
    _fetchProductDetails(); // Add this line to fetch complete product details including quantity
  }

  Future<void> _fetchProductDetails() async {
    try {
      DocumentSnapshot productSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .doc(widget.productId)
          .get();

      if (productSnapshot.exists) {
        final data = productSnapshot.data() as Map<String, dynamic>;
        setState(() {
          quantity = data['quantity'] ?? 0;
        });
      }

      // Also fetch sold details if applicable
      if (markedAs == 'Sold') {
        _fetchSoldDetails();
      }
    } catch (e) {
      print("Error fetching product details: $e");
    }
  }

  Future<void> _fetchSoldDetails() async {
    try {
      DocumentSnapshot productSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .doc(widget.productId)
          .get();

      if (productSnapshot.exists) {
        final data = productSnapshot.data() as Map<String, dynamic>;
        setState(() {
          // Always update quantity regardless of markedAs status
          quantity = data['quantity'] ?? 0;

          // Only update soldTo and soldDate if product is marked as sold
          if (markedAs == 'Sold') {
            soldTo = data['soldTo'] ?? 'Unknown';
            soldDate = (data['soldDate'] as Timestamp?)?.toDate();
          }
        });
      }
    } catch (e) {
      print("Error fetching product details: $e");
    }
  }

  String _formatClassTags(String classTags) {
    return classTags
        .split('-') // Split by hyphen
        .map((word) =>
            word[0].toUpperCase() + word.substring(1)) // Capitalize each word
        .join(' '); // Join them back with spaces
  }

  Future<String> getUsernameForCurrentUser() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return '';

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('Users Credentials')
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        return userData['username'] ?? '';
      }
    } catch (e) {
      print("Error fetching username: $e");
    }
    return '';
  }

  Future<Uri> createDynamicLink(String productId) async {
    final username = await getUsernameForCurrentUser();

    // Use your GitHub pages URL that matches the intent filter
    final String url =
        "https://reco-sys.github.io/recosystem-deeplink?product=$productId&id=$productId&user=$username";

    print("Generated Link: $url");
    return Uri.parse(url);
  }

  Future<void> shareProduct(String productId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    String username = '';
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('Users Credentials')
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        username = userData['username'] ?? '';
      }
    } catch (e) {
      print("Error fetching username: $e");
    }

    // Function to format the classTags

    // Create a consistent deep link format that matches your handler
    // Using the recosystem://product/{productId} format
    final String deepLinkUrl = "recosystem://product/$productId?user=$username";

    // For web fallback (when app is not installed)
    final String webUrl =
        "https://reco-system.github.io/deeplink?id=$productId&user=$username";

    print("Generated App Link: $deepLinkUrl");
    print("Generated Web Link: $webUrl");

    String? shortenedUrl;
    try {
      final shortLinkResult =
          await FShort.instance.generateShortenURL(longUrl: webUrl);
      shortenedUrl = shortLinkResult.link;
      print("Shortened URL: $shortenedUrl");
    } catch (e) {
      print("Exception when shortening URL: ${e.toString()}");
    }

    // Create share message with username and both links
    final shareMessage = '''
      Check out this amazing product from RECO-System! 🍃
      Product Name: $name
      Price: PHP ${price.toStringAsFixed(2)}
      Description: $description
      Posted by: @$username

      Open in app: $deepLinkUrl
      Or visit: ${shortenedUrl ?? webUrl}''';
    Share.share(
      shareMessage,
      subject: 'RECO-System Finds! 🍃',
    );
  }

  // Fetch updated data from Firestore
  Future<void> _fetchUpdatedData() async {
    try {
      DocumentSnapshot productSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .doc(widget.productId)
          .get();

      if (productSnapshot.exists) {
        setState(() {
          name = productSnapshot['name'];
          description = productSnapshot['description'];
          price = productSnapshot['price'];
          markedAs = productSnapshot['markedAs'];
          imageUrl = productSnapshot['image'];
          quantity = productSnapshot['quantity'];
          createdAt = (productSnapshot['createdAt'] as Timestamp).toDate();
          soldTo = productSnapshot['soldTo'];
          classTags = productSnapshot['classTags'];
          soldDate = productSnapshot['soldDate'];
          quantity = productSnapshot['quantity'];
        });
      }
    } catch (e) {
      print("Error fetching updated product data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('MMMM dd, yyyy').format(createdAt);
    String? formattedSoldDate =
        soldDate != null ? DateFormat('MMMM dd, yyyy').format(soldDate!) : null;

    return Scaffold(
      backgroundColor: Colors.white, // Set the background to white
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(85.0),
        child: Container(
          decoration: BoxDecoration(
            color: lightColorScheme.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(33),
              bottomRight: Radius.circular(33),
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 25.0),
              child: Text(
                LocalizationService.translate('product_details'),
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            centerTitle: true,
            elevation: 0,
            actions: [
              Padding(
                padding: const EdgeInsets.only(top: 25.0, right: 8.0),
                child: Transform.translate(
                  offset:
                      Offset(-10, 0), // Move the button slightly to the left
                  child: PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'delete':
                          // Show confirmation dialog before deletion
                          _audioPlayer.play(AssetSource(
                              "sounds/error.mp3")); // Play sound immediately
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                title: Text(
                                  LocalizationService.translate(
                                      'want_to_delete_product'),
                                  style: GoogleFonts.urbanist(
                                    textStyle: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                actionsAlignment: MainAxisAlignment.center,
                                actions: [
                                  // Back button
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pop(); // Close the dialog
                                    },
                                    child: Text(
                                      LocalizationService.translate('back'),
                                      style: GoogleFonts.urbanist(
                                        textStyle: TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: BorderSide(color: Colors.grey),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                    ),
                                  ),
                                  // Yes button
                                  TextButton(
                                    onPressed: () async {
                                      try {
                                        // Delete the product from the Products collection
                                        await FirebaseFirestore.instance
                                            .collection('Products')
                                            .doc(widget.productId)
                                            .delete();

                                        Navigator.of(context)
                                            .pop(); // Close the dialog

                                        // Navigate back to the previous screen
                                        Navigator.of(context).pop();

                                        // Optionally, show a success message
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              LocalizationService.translate(
                                                  'product_deleted_successfully'),
                                              style: GoogleFonts.urbanist(
                                                textStyle: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } catch (e) {
                                        // Handle any errors during deletion
                                        Navigator.of(context)
                                            .pop(); // Close the dialog
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              LocalizationService.translate(
                                                  'failed_to_delete'),
                                              style: GoogleFonts.urbanist(
                                                textStyle: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                    child: Text(
                                      LocalizationService.translate('yes'),
                                      style: GoogleFonts.urbanist(
                                        textStyle: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                          break;

                        case 'edit':
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditProductScreen(
                                productId: widget.productId,
                                name: name,
                                description: description,
                                price: price,
                                imageUrl: imageUrl,
                                createdAt: createdAt,
                                markedAs: markedAs,
                                soldTo: soldTo,
                                classTags:
                                    classTags, // Make sure to pass this parameter
                                soldDate:
                                    soldTo == 'null' && markedAs == 'For Sale'
                                        ? Timestamp.now()
                                            .toDate() // Convert to DateTime
                                        : DateTime.now(),
                              ),
                            ),
                          ).then((result) {
                            if (result == true) {
                              // Fetch updated product data after editing
                              _fetchUpdatedData();
                            }
                          });
                          break;

                        case 'markAsDone':
                          // Show dialog to get quantity sold
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              int soldQuantity = 1; // Default quantity
                              TextEditingController quantityController =
                                  TextEditingController(text: '1');

                              return AlertDialog(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                title: Text(
                                  'Mark as Sold',
                                  style: GoogleFonts.urbanist(
                                    textStyle: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Current available quantity: ${quantity ?? 0}',
                                      style: GoogleFonts.urbanist(
                                        textStyle: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    TextField(
                                      controller: quantityController,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                        ),
                                        hintText: LocalizationService.translate(
                                            'enter_quantity_sold'),
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                      ),
                                      onChanged: (value) {
                                        if (value.isNotEmpty) {
                                          soldQuantity =
                                              int.tryParse(value) ?? 1;
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                actionsAlignment: MainAxisAlignment.center,
                                actions: [
                                  // Cancel button
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context)
                                          .pop(); // Close the dialog
                                    },
                                    child: Text(
                                      LocalizationService.translate('cancel'),
                                      style: GoogleFonts.urbanist(
                                        textStyle: TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: BorderSide(color: Colors.grey),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                    ),
                                  ),
                                  // OK button
                                  TextButton(
                                    // Inside the 'markAsDone' case, in the OK button's onPressed callback:
                                    onPressed: () async {
                                      try {
                                        // Get soldQuantity from the text field to ensure we have the correct value
                                        soldQuantity = int.tryParse(
                                                quantityController.text) ??
                                            1;

                                        // First, get the current product data including quantity
                                        DocumentSnapshot productDoc =
                                            await FirebaseFirestore.instance
                                                .collection('Products')
                                                .doc(widget.productId)
                                                .get();

                                        if (!productDoc.exists) {
                                          throw Exception("Product not found");
                                        }

                                        // Get current quantity
                                        Map<String, dynamic> productData =
                                            productDoc.data()
                                                as Map<String, dynamic>;
                                        int currentQuantity =
                                            productData['quantity'] ?? 0;

                                        // Check if there's enough quantity to sell
                                        if (soldQuantity > currentQuantity) {
                                          Navigator.of(context)
                                              .pop(); // Close the dialog
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Cannot sell more than available quantity (${currentQuantity})",
                                                style: GoogleFonts.urbanist(
                                                  textStyle: TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                          return;
                                        }

                                        // Calculate remaining quantity
                                        int remainingQuantity =
                                            currentQuantity - soldQuantity;

                                        // Get current user info for soldTo field
                                        final currentUser =
                                            FirebaseAuth.instance.currentUser;
                                        String username = '';

                                        if (currentUser != null) {
                                          final userDoc =
                                              await FirebaseFirestore.instance
                                                  .collection(
                                                      'Users Credentials')
                                                  .doc(currentUser.uid)
                                                  .get();

                                          if (userDoc.exists) {
                                            final userData = userDoc.data()
                                                as Map<String, dynamic>;
                                            username =
                                                userData['username'] ?? '';
                                          }
                                        }

                                        // Determine the markedAs status based on remaining quantity
                                        String newMarkedAs =
                                            remainingQuantity > 0
                                                ? 'For Sale'
                                                : 'Sold';

                                        // Update the product in Firestore
                                        await FirebaseFirestore.instance
                                            .collection('Products')
                                            .doc(widget.productId)
                                            .update({
                                          'markedAs': newMarkedAs,
                                          'soldTo': username,
                                          'soldDate': Timestamp.now(),
                                          'quantitySold':
                                              soldQuantity, // Add new field for quantity sold
                                          'quantity':
                                              remainingQuantity, // Update remaining quantity
                                        });

                                        // Update local state
                                        setState(() {
                                          markedAs = newMarkedAs;
                                          soldTo = username;
                                          soldDate = DateTime.now();
                                          quantity =
                                              remainingQuantity; // Update local quantity state
                                        });

                                        Navigator.of(context)
                                            .pop(); // Close the dialog

                                        // Show success message
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              remainingQuantity > 0
                                                  ? "Product partially sold (${soldQuantity} units)"
                                                  : LocalizationService.translate(
                                                      'product_marked_as_sold'),
                                              style: GoogleFonts.urbanist(
                                                textStyle: TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } catch (e) {
                                        // Handle errors during update
                                        Navigator.of(context)
                                            .pop(); // Close the dialog
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              LocalizationService.translate(
                                                  'failed_to_update'),
                                              style: GoogleFonts.urbanist(
                                                textStyle: TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        print("Error updating product: $e");
                                      }
                                    },
                                    child: Text(
                                      LocalizationService.translate('ok'),
                                      style: GoogleFonts.urbanist(
                                        textStyle: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      backgroundColor: lightColorScheme.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                          break;
                      }
                    },
                    icon: Icon(Icons.more_vert, color: Colors.white),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    itemBuilder: (BuildContext context) {
                      // Only add 'Mark as Sold' if the product is not already sold
                      List<PopupMenuEntry<String>> items = [
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.black),
                              SizedBox(width: 8),
                              Text(
                                LocalizationService.translate('delete_post'),
                                style: GoogleFonts.urbanist(
                                  textStyle: const TextStyle(
                                      fontSize: 16, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, color: Colors.black),
                              SizedBox(width: 8),
                              Text(
                                LocalizationService.translate('update_post'),
                                style: GoogleFonts.urbanist(
                                  textStyle: const TextStyle(
                                      fontSize: 16, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (markedAs == 'For Sale')
                          PopupMenuItem<String>(
                            value: 'markAsDone',
                            child: Row(
                              children: [
                                Icon(Icons.shopping_cart_checkout,
                                    color: Colors.black),
                                SizedBox(width: 8),
                                Text(
                                  'Mark As Sold',
                                  style: GoogleFonts.urbanist(
                                    textStyle: const TextStyle(
                                        fontSize: 16, color: Colors.black),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ];

                      return items;
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.85,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(12.0),
                        ),
                        child: Image.network(
                          imageUrl,
                          width: double.infinity,
                          height: 220,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 220,
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              markedAs.toUpperCase(),
                              style: GoogleFonts.urbanist(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              name,
                              style: GoogleFonts.urbanist(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: LocalizationService.translate(
                                        'made_with'),
                                    style: GoogleFonts.urbanist(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  TextSpan(
                                    text: _formatClassTags(
                                        classTags), // Processed string
                                    style: GoogleFonts.urbanist(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: lightColorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'PHP ${price.toStringAsFixed(2)}',
                              style: GoogleFonts.urbanist(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: lightColorScheme.primary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Posted on $formattedDate',
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: 4),
                            if (markedAs != 'Sold')
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Quantity Available: ',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    TextSpan(
                                      text: quantity?.toString() ??
                                          '0', // Convert int to string safely // Only this part will be green
                                      style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: lightColorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (markedAs == 'Sold')
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Quantity Available: ',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    TextSpan(
                                      text: quantity?.toString() ??
                                          '0', // Convert int to string safely // Only this part will be green
                                      style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: lightColorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            // if (markedAs == 'Sold')
                            //   Text.rich(
                            //     TextSpan(
                            //       children: [
                            //         TextSpan(
                            //           text: LocalizationService.translate(
                            //               'sold_to'),
                            //           style: GoogleFonts.urbanist(
                            //             fontSize: 14,
                            //             fontWeight: FontWeight.w500,
                            //             color: Colors.grey[600],
                            //           ),
                            //         ),
                            //         TextSpan(
                            //           text:
                            //               soldTo, // Only this part will be green
                            //           style: GoogleFonts.urbanist(
                            //             fontSize: 14,
                            //             fontWeight: FontWeight.bold,
                            //             color: lightColorScheme.primary,
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),
                            SizedBox(height: 4),
                            if (markedAs == 'Sold')
                              Row(
                                children: [
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: LocalizationService.translate(
                                              'sold_on'),
                                          style: GoogleFonts.urbanist(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              formattedSoldDate, // Only this part will be green
                                          style: GoogleFonts.urbanist(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: lightColorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              // Description section
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.85,
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        LocalizationService.translate('description'),
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        description,
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.0),
              // Share your work button
              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.85,
                  height: 50.0,
                  child: ElevatedButton(
                    onPressed: () => shareProduct(widget.productId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lightColorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            LocalizationService.translate('share_your_product'),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.share,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
