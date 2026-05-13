import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reco_system/screens/chat/inbox.dart';
import 'package:reco_system/screens/product%20listing/add_products.dart';
import 'package:reco_system/screens/product%20listing/product_details.dart';
import 'package:reco_system/screens/product%20listing/user_product_details.dart';
import 'package:reco_system/screens/product%20listing/user_product_details.dart';
import 'package:reco_system/screens/product%20listing/user_products.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
import 'package:reco_system/screens/product%20listing/output_for_sale.dart';

class EcospaceTab extends StatefulWidget {
  @override
  _EcospaceTabState createState() => _EcospaceTabState();
}

class _EcospaceTabState extends State<EcospaceTab> {
  String searchText = '';

  // Fetch products that belong to the current user
  Future<List<Map<String, dynamic>>> _fetchProducts() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("User not logged in");
        return [];
      }

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: user.uid)
          .get();

      List<Map<String, dynamic>> products = querySnapshot.docs.map((doc) {
        return {
          'productId': doc.id,
          'name': doc['name'],
          'description': doc['description'],
          'price': doc['price'],
          'markedAs': doc['markedAs'],
          'soldTo': doc['soldTo'],
          'classTags': doc['classTags'],
          'image': doc['image'],
          'createdAt': doc['createdAt'],
        };
      }).toList();

      return products;
    } catch (e) {
      print("Error fetching products: $e");
      return [];
    }
  }

  // Fetch products that are for sale by other users
  Future<List<Map<String, dynamic>>> _fetchProductsForSale() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("User not logged in");
        return [];
      }

      QuerySnapshot productSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isNotEqualTo: user.uid)
          .where('markedAs', isEqualTo: 'For Sale')
          .get();

      List<Map<String, dynamic>> products = await Future.wait(
        productSnapshot.docs.map((doc) async {
          DocumentSnapshot userDoc = await FirebaseFirestore.instance
              .collection('Users Credentials')
              .doc(doc['userId'])
              .get();

          return {
            'productId': doc.id,
            'name': doc['name'],
            'description': doc['description'],
            'price': doc['price'],
            'markedAs': doc['markedAs'],
            'image': doc['image'],
            'username': userDoc.exists ? userDoc['username'] : 'Unknown User',
            'sellerId': doc['userId'],
            'classTags': doc['classTags'],
            'createdAt': doc['createdAt'],
          };
        }).toList(),
      );

      // Sort products by createdAt in descending order, then take the latest 5
      products.sort((a, b) =>
          (b['createdAt'] as Timestamp).compareTo(a['createdAt'] as Timestamp));

      return products.take(5).toList();
    } catch (e) {
      print("Error fetching products for sale: $e");
      return [];
    }
  }

  void _navigateToChat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => InboxScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fixed Header Section with Search Bar and Chat Icon
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TextField(
                            onChanged: (value) {
                              setState(() {
                                searchText = value;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: LocalizationService.translate(
                                  'search_by_product_name'),
                              hintStyle: GoogleFonts.urbanist(
                                fontStyle: FontStyle.italic,
                                fontSize: 15.0,
                                color: Color.fromARGB(255, 99, 99, 99),
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: lightColorScheme.primary,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                borderSide: BorderSide(
                                  color: lightColorScheme.primary,
                                  width: 2.0,
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: _navigateToChat,
                        child: CircleAvatar(
                          backgroundColor: lightColorScheme.primary,
                          child: Icon(Icons.chat_bubble, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Fixed Tab Section Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          LocalizationService.translate("products_on_eco"),
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis, // Prevent overflow
                          maxLines: 1,
                          style: GoogleFonts.urbanist(
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Color.fromARGB(255, 0, 0, 0),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize:
                            MainAxisSize.min, // Keep minimal horizontal space
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserProductsScreen(),
                                ),
                              );
                            },
                            child: Text(
                              LocalizationService.translate('view'),
                              style: GoogleFonts.urbanist(
                                textStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                              width: 4), // Adjust space between text and icon
                          IconButton(
                            icon: Icon(Icons.arrow_forward, color: Colors.grey),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserProductsScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Ongoing products Section
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchProducts(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              lightColorScheme.primary),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    List<Map<String, dynamic>> products = snapshot.data ?? [];
                    if (products.isEmpty) {
                      return Center(
                          child: Text(LocalizationService.translate(
                              'No ongoing products found.')));
                    }
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: products.map((product) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      UserProductDetailsScreen(
                                    productId: product['productId'],
                                    name: product['name'],
                                    description: product['description'],
                                    price: product['price'],
                                    markedAs: product['markedAs'],
                                    soldTo: product['soldTo'],
                                    imageUrl: product['image'],
                                    classTags: product['classTags'] ?? '',
                                    createdAt:
                                        (product['createdAt'] as Timestamp)
                                            .toDate(),
                                  ),
                                ),
                              );
                            },
                            child: _buildproductCard(product),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),

                // "Add More Products" Button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AddProductScreen()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: lightColorScheme.primary, width: 2.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.0),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        LocalizationService.translate('add_more_products'),
                        style: GoogleFonts.urbanist(
                          textStyle: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: lightColorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Section for "Outputs for Sale"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        LocalizationService.translate("products_for_sale"),
                        textAlign: TextAlign.left,
                        style: GoogleFonts.urbanist(
                          textStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Color.fromARGB(255, 0, 0, 0),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize:
                            MainAxisSize.min, // Keep minimal horizontal space
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OutputForSaleScreen(),
                                ),
                              );
                            },
                            child: Text(
                              LocalizationService.translate('view'),
                              style: GoogleFonts.urbanist(
                                textStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                              width:
                                  4), // Adjust space between text and icon as needed
                          IconButton(
                            icon: Icon(Icons.arrow_forward, color: Colors.grey),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OutputForSaleScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Products for Sale Section
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchProductsForSale(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              lightColorScheme.primary),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    List<Map<String, dynamic>> products = snapshot.data ?? [];
                    if (products.isEmpty) {
                      return Center(child: Text('No products found.'));
                    }
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: products.map((product) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailsScreen(
                                    productId: product['productId'],
                                    name: product['name'],
                                    description: product['description'],
                                    price: product['price'],
                                    markedAs: product['markedAs'],
                                    imageUrl: product['image'],
                                    sellerUsername: product['username'],
                                    classTags: product['classTags'],
                                    sellerId: product['sellerId'],
                                    createdAt: product['createdAt'] != null
                                        ? (product['createdAt'] as Timestamp)
                                            .toDate()
                                        : DateTime.now(),
                                  ),
                                ),
                              );
                            },
                            child: _buildProductCard(product),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper function for building the product card
  Widget _buildproductCard(Map<String, dynamic> product) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 3.0),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Container(
        width: 150,
        height: 230, // Set a fixed height for uniform card size
        padding: EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          border: Border.all(color: lightColorScheme.primary, width: 2.0),
          borderRadius: BorderRadius.circular(14.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.network(
                product['image'],
                height: 130, // Set fixed height for the image
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 130, // Match the height to keep cards uniform
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 8),
            Container(
              height: 40, // Set a fixed height for the text container
              child: Text(
                product['name'],
                style: GoogleFonts.urbanist(fontSize: 14.0),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper function for building the product card
  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 8.0),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Container(
        width: 150, // Fixed width for all cards
        height: 230, // Fixed height for uniformity
        padding: EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.network(
                product['image'],
                height: 120, // Fixed height for the image
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 120, // Match the height to keep cards uniform
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 8),
            Container(
              height: 36, // Fixed height for the product name text
              child: Text(
                product['name'],
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.0,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'PHP ${product['price'].toStringAsFixed(2)}',
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.bold,
                fontSize: 12.0,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'by @${product['username']}',
              style: GoogleFonts.urbanist(
                fontSize: 12.0,
                color: Colors.grey,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
