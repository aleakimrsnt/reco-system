import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:reco_system/screens/product%20listing/user_product_details.dart';
import 'package:reco_system/screens/product%20listing/user_products.dart';
import 'package:reco_system/screens/product%20listing/user_sale_products.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';

class UserSoldProducts extends StatefulWidget {
  const UserSoldProducts({super.key});

  @override
  _UserSoldProductsState createState() => _UserSoldProductsState();
}

class _UserSoldProductsState extends State<UserSoldProducts> {
  List<Map<String, dynamic>> userSoldProducts = [];
  List<Map<String, dynamic>> filteredProducts = []; // Add this line
  TextEditingController searchController =
      TextEditingController(); // Add this line

  double totalRevenue = 0;
  int totalViews = 0;
  int numSold = 0;
  int numSelling = 0;

  String _formatDate(dynamic date) {
    if (date == null) return "N/A";
    DateTime parsedDate;
    try {
      if (date is Timestamp) {
        parsedDate = date.toDate();
      } else if (date is String) {
        parsedDate = DateTime.parse(date);
      } else {
        return "Invalid Date";
      }
      return DateFormat("MMMM dd, yyyy").format(parsedDate);
    } catch (e) {
      return "Invalid Date";
    }
  }

  Future<void> _fetchProducts() async {
    User? user = FirebaseAuth.instance.currentUser;
    try {
      QuerySnapshot saleSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: user?.uid)
          .where('markedAs', isEqualTo: 'Sold')
          .get();

      List<Map<String, dynamic>> saleProducts = saleSnapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return {
          'productId': doc.id,
          'name': data['name'] ?? '',
          'description': data['description'] ?? '',
          'price': data['price'] ?? 0.0,
          'image': data['image'] ?? '',
          'createdAt': data['createdAt'],
          'soldDate': data['soldDate'],
          'soldTo': data['soldTo'] ?? '',
          'userId': data['userId'],
          'classTags': data['classTags'] ?? '', // Keep it as a string
        };
      }).toList();

      setState(() {
        userSoldProducts = saleProducts;
        filteredProducts = saleProducts; // Initialize filtered products
      });
    } catch (e) {
      print("Error updating product lists: $e");
    }
  }

  void _filterProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredProducts = userSoldProducts;
      } else {
        filteredProducts = userSoldProducts.where((product) {
          final name = product['name'].toString().toLowerCase();
          final description = product['description'].toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) ||
              description.contains(searchLower);
        }).toList();
      }
    });
  }

  String currentSort = 'None';

  void _sortProducts(String sortBy) {
    setState(() {
      List<Map<String, dynamic>> productsToSort = List.from(filteredProducts);
      switch (sortBy) {
        case 'Name (A-Z)':
          productsToSort.sort((a, b) => (a['name'] ?? '')
              .toString()
              .toLowerCase()
              .compareTo((b['name'] ?? '').toString().toLowerCase()));
          break;
        case 'Price (Low to High)':
          productsToSort.sort((a, b) => (double.parse(a['price'].toString()))
              .compareTo(double.parse(b['price'].toString())));
          break;
        case 'Price (High to Low)':
          productsToSort.sort((a, b) => (double.parse(b['price'].toString()))
              .compareTo(double.parse(a['price'].toString())));
          break;
        case 'Posted Date':
          productsToSort.sort((a, b) {
            DateTime dateA = (a['createdAt'] as Timestamp).toDate();
            DateTime dateB = (b['createdAt'] as Timestamp).toDate();
            return dateB.compareTo(dateA);
          });
          break;
        case 'Sold Date':
          userSoldProducts.sort((a, b) {
            DateTime dateA = (a['soldDate'] as Timestamp).toDate();
            DateTime dateB = (b['soldDate'] as Timestamp).toDate();
            return dateB.compareTo(dateA);
          });
          break;
      }
      filteredProducts = productsToSort;
      currentSort = sortBy;
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 85.0,
                backgroundColor: lightColorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(33),
                    bottomRight: Radius.circular(33),
                  ),
                ),
                title: Padding(
                  padding: const EdgeInsets.only(top: 25.0),
                  child: Text(
                    LocalizationService.translate('your_sold_products'),
                    style: GoogleFonts.urbanist(
                      textStyle: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                leading: Padding(
                  padding: const EdgeInsets.only(top: 25.0),
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(top: 25.0, right: 16.0),
                    child: PopupMenuButton<String>(
                      icon: Icon(Icons.filter_list, color: Colors.white),
                      onSelected: _sortProducts,
                      itemBuilder: (BuildContext context) => [
                        PopupMenuItem<String>(
                          value: 'Name (A-Z)',
                          child: Text(
                            LocalizationService.translate('sort_by_name'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Price (Low to High)',
                          child: Text(
                            LocalizationService.translate('price_low_to_high'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Price (High to Low)',
                          child: Text(
                            LocalizationService.translate('price_high_to_low'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Posted Date',
                          child: Text(
                            LocalizationService.translate(
                                'sort_by_posted_date'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Sold Date',
                          child: Text(LocalizationService.translate(
                              'sort_by_sold_date')),
                        ),
                      ],
                    ),
                  ),
                ],
                centerTitle: true,
              ),
              SliverPadding(
                padding: const EdgeInsets.only(
                  top: 10,
                  left: 16,
                  right: 16,
                  bottom: 100,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Card(
                      elevation: 2,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: Container(
                        height: 55,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              color: lightColorScheme.primary,
                              size: 26,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: searchController,
                                onChanged: _filterProducts,
                                textAlign: TextAlign.left,
                                decoration: InputDecoration(
                                  hintText: 'Search products...',
                                  hintStyle: GoogleFonts.urbanist(
                                    color: Colors.grey.shade400,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                style: GoogleFonts.urbanist(
                                  color: Colors.black87,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            // Add a clear button that shows only when there's text
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: searchController,
                              builder: (context, value, child) {
                                if (value.text.isEmpty)
                                  return SizedBox.shrink();
                                return GestureDetector(
                                  onTap: () {
                                    searchController.clear();
                                    _filterProducts('');
                                  },
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: Colors.grey.shade400,
                                    size: 22,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserProductsScreen(),
                                ),
                              );
                            },
                            child: Card(
                              color: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Center(
                                      child: Text(
                                        LocalizationService.translate('all'),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserSaleProducts(),
                                ),
                              );
                            },
                            child: Card(
                              color: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Center(
                                      child: Text(
                                        LocalizationService.translate(
                                            'for_sale'),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: InkWell(
                            onTap: () {},
                            child: Card(
                              color: lightColorScheme.primary,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Center(
                                      child: Text(
                                        LocalizationService.translate('sold'),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    ...filteredProducts.map((product) {
                      DateTime? createdDateTime;
                      if (product['createdAt'] is Timestamp) {
                        createdDateTime =
                            (product['createdAt'] as Timestamp).toDate();
                      } else if (product['createdAt'] is DateTime) {
                        createdDateTime = product['createdAt'];
                      }

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UserProductDetailsScreen(
                                productId: product['productId'] ?? '',
                                name: product['name'] ?? '',
                                description: product['description'] ?? '',
                                price: product['price'] ?? 0.00,
                                markedAs:
                                    'Sold', // Changed from 'For Sale' to 'Sold'
                                soldTo: product['soldTo'] ?? '',
                                imageUrl: product['image'] ?? '',
                                createdAt: createdDateTime ?? DateTime.now(),
                                classTags: product['classTags'] ??
                                    '', // Keep it as a string
                              ),
                            ),
                          );
                        },
                        child: Card(
                          color: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Container(
                            width: MediaQuery.of(context).size.width * 1,
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    product['image'],
                                    fit: BoxFit.cover,
                                    height: 100,
                                    width:
                                        100, // Set width to prevent stretching
                                    errorBuilder:
                                        (context, error, stackTrace) => Icon(
                                            Icons.image_not_supported,
                                            size: 100,
                                            color: Colors.grey),
                                  ),
                                ),
                                const SizedBox(width: 10),

                                // Product Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product['name'] ?? 'No Name',
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Text(
                                        "₱ ${double.parse(product['price'].toString()).toStringAsFixed(2)}",
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: lightColorScheme.primary,
                                        ),
                                      ),
                                      Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text:
                                                  LocalizationService.translate(
                                                      'posted_on'),
                                              style: GoogleFonts.urbanist(
                                                fontSize: 13,
                                                color: Colors.black,
                                              ),
                                            ),
                                            TextSpan(
                                              text: _formatDate(
                                                  product['createdAt']),
                                              style: GoogleFonts.urbanist(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: lightColorScheme.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text:
                                                  LocalizationService.translate(
                                                      'sold_in'),
                                              style: GoogleFonts.urbanist(
                                                fontSize: 13,
                                                color: Colors.black,
                                              ),
                                            ),
                                            TextSpan(
                                              text: _formatDate(
                                                  product['soldDate']),
                                              style: GoogleFonts.urbanist(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: lightColorScheme.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text:
                                                  LocalizationService.translate(
                                                      'sold_to'),
                                              style: GoogleFonts.urbanist(
                                                fontSize: 13,
                                                color: Colors.black,
                                              ),
                                            ),
                                            TextSpan(
                                              text:
                                                  "@${product['soldTo'] ?? 'Unknown'}",
                                              style: GoogleFonts.urbanist(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: lightColorScheme.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 80,
        child: Stack(
          children: [
            Positioned(
              bottom: 16.0,
              left: MediaQuery.of(context).size.width * 0.1,
              right: MediaQuery.of(context).size.width * 0.1,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                decoration: BoxDecoration(
                  color: lightColorScheme.primary,
                  borderRadius: BorderRadius.circular(30.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5.0,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: Icon(Icons.home_rounded, color: Colors.white),
                      onPressed: () {
                        Navigator.pushNamed(context, '/navigation');
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle_outline, color: Colors.white),
                      onPressed: () {
                        Navigator.pushNamed(context, '/add_product');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
