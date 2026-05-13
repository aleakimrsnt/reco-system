import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reco_system/screens/product%20listing/user_product_details.dart';

class SoldProducts extends StatelessWidget {
  // Assuming _getUserProducts() is a method that fetches user products.
  Future<List<Map<String, dynamic>>> _getUserProducts() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      QuerySnapshot productsSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: user.uid)
          .where('markedAs', isNotEqualTo: 'For Sale')
          .get();
      return productsSnapshot.docs
          .map((doc) => {
                ...doc.data() as Map<String, dynamic>,
                'productId': doc.id,
              })
          .toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getUserProducts(),
      builder: (context, productsSnapshot) {
        // Handling loading state
        if (productsSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(Color.fromRGBO(46, 127, 60, 1)),
            ),
          );
        }

        // Handling error state
        if (productsSnapshot.hasError) {
          // Log the error
          print('Error fetching products: ${productsSnapshot.error}');

          return Center(
            child: Text(
              'Error: ${productsSnapshot.error}',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        // Extract products list from snapshot
        List<Map<String, dynamic>> products = productsSnapshot.data ?? [];

        // Handling empty product list
        if (products.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'No products available. Add some products!',
              style: TextStyle(color: Colors.grey, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          );
        }

        // Display products in a GridView
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 20.0,
              mainAxisExtent: 150,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];

              // Safely handle data extraction
              final String imageUrl = product['image'] ?? '';
              final String name = product['name'] ?? 'Product Name';
              final String description = product['description'] ?? '';
              final double price =
                  (product['price'] as num?)?.toDouble() ?? 0.0;
              final String classTags = product['classTags'] ?? '';

              final String markedAs = product['markedAs'] ?? '';
              final String soldTo = product['soldTo'] ?? '';
              final createdAtValue = product['createdAt'];
              DateTime createdAtDateTime =
                  _getProductCreationDate(createdAtValue);

              return GestureDetector(
                onTap: () {
                  // Navigate to product details screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserProductDetailsScreen(
                        productId: product['productId'],
                        name: name,
                        description: description,
                        price: price,
                        markedAs: markedAs,
                        soldTo: soldTo,
                        imageUrl: imageUrl,
                        createdAt: createdAtDateTime,
                        classTags: classTags,
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      print('Error loading image: $error');
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.broken_image,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Utility function to safely convert timestamp to DateTime
  DateTime _getProductCreationDate(dynamic createdAtValue) {
    if (createdAtValue is Timestamp) {
      return createdAtValue.toDate();
    } else if (createdAtValue is int) {
      return DateTime.fromMillisecondsSinceEpoch(createdAtValue);
    }
    return DateTime.now(); // Fallback to current date
  }
}
