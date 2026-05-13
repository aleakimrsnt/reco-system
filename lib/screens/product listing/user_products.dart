import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:reco_system/screens/product%20listing/user_product_details.dart';
import 'package:reco_system/screens/product%20listing/user_sale_products.dart';
import 'package:reco_system/screens/product%20listing/user_sold_products.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';

class UserProductsScreen extends StatefulWidget {
  const UserProductsScreen({super.key});

  @override
  _UserProductsScreenState createState() => _UserProductsScreenState();
}

class _UserProductsScreenState extends State<UserProductsScreen> {
  List<Map<String, dynamic>> userSoldProducts = [];
  List<Map<String, dynamic>> userSaleProducts = [];
  List<Map<String, dynamic>> filteredProducts = [];
  TextEditingController searchController = TextEditingController();

  double totalRevenue = 0;
  int totalViews = 0;
  int numSold = 0;
  int numSelling = 0;
  bool isLoading = true;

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
    setState(() {
      isLoading = true;
    });

    User? user = FirebaseAuth.instance.currentUser;
    try {
      QuerySnapshot saleSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: user?.uid)
          .get();

      List<Map<String, dynamic>> saleProducts = [];

      if (saleSnapshot.docs.isNotEmpty) {
        saleProducts = saleSnapshot.docs.map((doc) {
          var data = doc.data() as Map<String, dynamic>;
          return {
            'productId': doc.id,
            'name': data['name'] ?? '',
            'description': data['description'] ?? '',
            'price': data['price'] ?? 0.0,
            'image': data['image'] ?? '',
            'markedAs': data['markedAs'] ?? '',
            'createdAt': data['createdAt'],
            'soldDate': data['soldDate'],
            'soldTo': data['soldTo'] ?? '',
            'userId': data['userId'],
            'classTags': data['classTags'] ?? '',
          };
        }).toList();
      }

      if (mounted) {
        setState(() {
          userSaleProducts = saleProducts;
          filteredProducts = saleProducts;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error updating product lists: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _filterProducts(String query) {
    if (!mounted) return;

    setState(() {
      if (query.isEmpty) {
        filteredProducts = userSaleProducts;
      } else {
        filteredProducts = userSaleProducts.where((product) {
          final name = (product['name'] ?? '').toString().toLowerCase();
          final description =
              (product['description'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) ||
              description.contains(searchLower);
        }).toList();
      }
    });
  }

  String currentSort = 'None';

  void _sortProducts(String sortBy) {
    if (!mounted || filteredProducts.isEmpty) return;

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
          productsToSort.sort((a, b) {
            double priceA = double.tryParse(a['price']?.toString() ?? '0') ?? 0;
            double priceB = double.tryParse(b['price']?.toString() ?? '0') ?? 0;
            return priceA.compareTo(priceB);
          });
          break;
        case 'Price (High to Low)':
          productsToSort.sort((a, b) {
            double priceA = double.tryParse(a['price']?.toString() ?? '0') ?? 0;
            double priceB = double.tryParse(b['price']?.toString() ?? '0') ?? 0;
            return priceB.compareTo(priceA);
          });
          break;
        case 'Posted Date':
          productsToSort.sort((a, b) {
            if (a['createdAt'] == null || b['createdAt'] == null) {
              return 0;
            }
            DateTime dateA = (a['createdAt'] as Timestamp).toDate();
            DateTime dateB = (b['createdAt'] as Timestamp).toDate();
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
                    'Your Products',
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
                          child: Text('Sort by Name'),
                        ),
                        PopupMenuItem<String>(
                          value: 'Price (Low to High)',
                          child: Text('Price: Low to High'),
                        ),
                        PopupMenuItem<String>(
                          value: 'Price (High to Low)',
                          child: Text('Price: High to Low'),
                        ),
                        PopupMenuItem<String>(
                          value: 'Posted Date',
                          child: Text('Sort by Posted Date'),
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
                    SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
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
                                        LocalizationService.translate('all'),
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
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => UserSoldProducts(),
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
                                        LocalizationService.translate('sold'),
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
                      ],
                    ),
                    SizedBox(height: 5),
                    isLoading
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : filteredProducts.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Text(
                                    'No products found',
                                    style: GoogleFonts.urbanist(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              )
                            : Column(
                                children: filteredProducts.map((product) {
                                  DateTime? createdDateTime;
                                  if (product['createdAt'] is Timestamp) {
                                    createdDateTime =
                                        (product['createdAt'] as Timestamp)
                                            .toDate();
                                  } else if (product['createdAt'] is DateTime) {
                                    createdDateTime = product['createdAt'];
                                  }

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              UserProductDetailsScreen(
                                            productId:
                                                product['productId'] ?? '',
                                            name: product['name'] ?? '',
                                            description:
                                                product['description'] ?? '',
                                            price: product['price'] ?? 0.00,
                                            markedAs: product['markedAs'] ?? '',
                                            soldTo: product['soldTo'] ?? '',
                                            imageUrl: product['image'] ?? '',
                                            createdAt: createdDateTime ??
                                                DateTime.now(),
                                            classTags:
                                                product['classTags'] ?? '',
                                          ),
                                        ),
                                      );
                                    },
                                    child: Card(
                                      color: Colors.white,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                      child: Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                1,
                                        padding: const EdgeInsets.all(10.0),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: product['image'] != null &&
                                                      product['image']
                                                          .toString()
                                                          .isNotEmpty
                                                  ? Image.network(
                                                      product['image'],
                                                      fit: BoxFit.cover,
                                                      height: 100,
                                                      width: 100,
                                                      errorBuilder: (context,
                                                              error,
                                                              stackTrace) =>
                                                          Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 100,
                                                              color:
                                                                  Colors.grey),
                                                    )
                                                  : Icon(
                                                      Icons.image_not_supported,
                                                      size: 100,
                                                      color: Colors.grey),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    product['name'] ??
                                                        'No Name',
                                                    style: GoogleFonts.urbanist(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  Text(
                                                    "₱ ${double.tryParse(product['price']?.toString() ?? '0')?.toStringAsFixed(2) ?? '0.00'}",
                                                    style: GoogleFonts.urbanist(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: lightColorScheme
                                                          .primary,
                                                    ),
                                                  ),
                                                  Text.rich(
                                                    TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: LocalizationService
                                                              .translate(
                                                                  'posted_on'),
                                                          style: GoogleFonts
                                                              .urbanist(
                                                            fontSize: 13,
                                                            color: Colors.black,
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text: _formatDate(
                                                              product[
                                                                  'createdAt']),
                                                          style: GoogleFonts
                                                              .urbanist(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                lightColorScheme
                                                                    .primary,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Text.rich(
                                                    TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: 'Made with ',
                                                          style: GoogleFonts
                                                              .urbanist(
                                                            fontSize: 13,
                                                            color: Colors.black,
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text: product[
                                                              'classTags'],
                                                          style: GoogleFonts
                                                              .urbanist(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                lightColorScheme
                                                                    .primary,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      if (product['markedAs'] ==
                                                          'For Sale')
                                                        Icon(Icons.sell,
                                                            color:
                                                                lightColorScheme
                                                                    .primary,
                                                            size:
                                                                18), // "For Sale" icon
                                                      if (product['markedAs'] ==
                                                          'Sold')
                                                        Icon(
                                                            Icons.shopping_cart,
                                                            color:
                                                                lightColorScheme
                                                                    .error,
                                                            size:
                                                                18), // "Sold" icon
                                                      SizedBox(
                                                          width:
                                                              5), // Adds spacing between icon and text
                                                      Text(
                                                        product['markedAs'] ??
                                                            'No Name',
                                                        style: GoogleFonts
                                                            .urbanist(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.black,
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
                                  );
                                }).toList(),
                              ),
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
