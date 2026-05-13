import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/chat/chat_message.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  final String name;
  final String description;
  final dynamic price;
  final String markedAs;
  final String imageUrl;
  final DateTime createdAt;
  final String sellerUsername;
  final String classTags;
  final String sellerId;

  ProductDetailsScreen({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.markedAs,
    required this.imageUrl,
    required this.sellerUsername,
    required this.classTags,
    required this.sellerId,
    required this.createdAt,
  });

  @override
  _ProductDetailsScreenState createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late String productId;
  late String name;
  late String description;
  late dynamic price;
  late String markedAs;
  late String imageUrl;
  late DateTime createdAt;
  late String sellerUsername;
  late String classTags;
  late String sellerId;
  // Helper method to format price
  String _formatPrice() {
    if (price is int) {
      return 'PHP ${(price as int).toDouble().toStringAsFixed(2)}';
    } else if (price is double) {
      return 'PHP ${price.toStringAsFixed(2)}';
    } else {
      return 'PHP ${price.toString()}';
    }
  }

  @override
  void initState() {
    super.initState();
    name = widget.name;
    description = widget.description;
    price =
        widget.price is int ? (widget.price as int).toDouble() : widget.price;
    markedAs = widget.markedAs;
    imageUrl = widget.imageUrl;
    createdAt = widget.createdAt;
    classTags = widget.classTags;
    sellerUsername = widget.sellerUsername;
    sellerId = widget.sellerId;
    _incrementViews();
  }

  Future<void> _incrementViews() async {
    try {
      await FirebaseFirestore.instance
          .collection('Products')
          .doc(widget.productId)
          .update({
        'views': FieldValue.increment(1),
        'viewsTime':
            FieldValue.arrayUnion([Timestamp.now()]), // Add current timestamp
      });
      print(
          'Views incremented and timestamp added for product: ${widget.productId}');
    } catch (e) {
      print('Error incrementing views: $e');
    }
  }

  String _formatClassTags(String classTags) {
    return classTags
        .split('-') // Split by hyphen
        .map((word) =>
            word[0].toUpperCase() + word.substring(1)) // Capitalize each word
        .join(' '); // Join them back with spaces
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                              _formatPrice(), // Using the helper method here
                              style: GoogleFonts.urbanist(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'by @$sellerUsername',
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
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
              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.85,
                  height: 50.0,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatMessage(
                            sellerUsername: sellerUsername,
                            sellerId: sellerId,
                          ),
                        ),
                      );
                    },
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
                            LocalizationService.translate('message_seller'),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chat_bubble,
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
