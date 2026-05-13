import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:reco_system/screens/product%20listing/output_for_sale.dart';
import 'package:reco_system/screens/product%20listing/user_product_details.dart';
import 'package:reco_system/screens/product%20listing/user_sold_products.dart';
import 'package:reco_system/screens/product%20listing/user_sale_products.dart';
import 'package:reco_system/screens/profile/profile_screen.dart';
import 'package:reco_system/screens/services/localization_service.dart';
import 'package:reco_system/theme/theme.dart';
// import 'package:syncfusion_flutter_charts/charts.dart';

class SummaryReport extends StatefulWidget {
  const SummaryReport({super.key});

  @override
  _SummaryReportState createState() => _SummaryReportState();
}

class _SummaryReportState extends State<SummaryReport> {
  List<Map<String, dynamic>> userSoldProducts = [];
  List<Map<String, dynamic>> userSaleProducts = [];
  String? currentUserId;
  String? currentUsername;

  Future<void> _fetchCurrentUser() async {
    User? user = FirebaseAuth.instance.currentUser;
    setState(() {
      currentUserId = user?.uid;
    });
    await _fetchUsername();
  }

  Future<void> _fetchUsername() async {
    try {
      if (currentUserId == null) return;

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('Users Credentials')
          .doc(currentUserId)
          .get();

      setState(() {
        currentUsername = userDoc['username'] ?? 'Unknown User';
      });
    } catch (e) {
      print("Error fetching username: $e");
    }
  }

  double totalRevenue = 0;
  int totalViews = 0;
  int numSold = 0; // Class-level variable
  int numSelling = 0; // Added for completeness
  List<ChartData> chartData1 = []; // Views per Date
  List<ChartData> chartData2 = []; // Products Sold per Month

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

  // Details of Sold Products
  Future<void> _fetchSoldProductsReport() async {
    try {
      if (currentUserId == null) return;

      // Sold Products
      QuerySnapshot productSnapshot1 = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: currentUserId)
          .where('markedAs', isEqualTo: 'Sold')
          .get();

      double sumRevenue = 0;
      int soldViews = 0;
      int localNumSelling = 0;
      int localNumSold = 0;

      for (var doc in productSnapshot1.docs) {
        // Safely handle numeric conversions
        var data = doc.data() as Map<String, dynamic>;
        sumRevenue +=
            (data['price'] is num) ? (data['price'] as num).toDouble() : 0.0;
        soldViews +=
            (data['views'] is num) ? (data['views'] as num).toInt() : 0;

        String markedAs = data['markedAs'] ?? '';
        if (markedAs == 'For Sale') {
          localNumSelling++;
        } else if (markedAs == 'Sold') {
          localNumSold++;
        }
      }

      // For Sale Products
      QuerySnapshot productSnapshot2 = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: currentUserId)
          .where('markedAs', isEqualTo: 'For Sale')
          .get();

      int saleViews = 0;

      for (var doc in productSnapshot2.docs) {
        var data = doc.data() as Map<String, dynamic>;
        saleViews +=
            (data['views'] is num) ? (data['views'] as num).toInt() : 0;

        String markedAs = data['markedAs'] ?? '';
        if (markedAs == 'For Sale') {
          localNumSelling++;
        }
      }

      // Views Chart Data
      QuerySnapshot productSnapshot3 = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: currentUserId)
          .get();

      Map<String, int> viewsCountByDate = {};

      for (var doc in productSnapshot3.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        if (data.containsKey('viewsTime') && data['viewsTime'] is List) {
          List<dynamic> viewsTimeList = data['viewsTime'];

          for (var timestamp in viewsTimeList) {
            DateTime? date;

            if (timestamp is Timestamp) {
              date = timestamp.toDate();
            } else if (timestamp is String) {
              try {
                date = _parseFirestoreDateString(timestamp);
              } catch (e) {
                print("Error parsing date string: $e");
                continue;
              }
            }

            if (date != null) {
              String formattedDate =
                  "${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
              viewsCountByDate[formattedDate] =
                  (viewsCountByDate[formattedDate] ?? 0) + 1;
            }
          }
        }
      }

      // Convert to chart data
      List<ChartData> chartPoints1 = viewsCountByDate.entries
          .map((entry) => ChartData(entry.key, entry.value))
          .toList()
        ..sort((a, b) => a.label.compareTo(b.label));

      // Products Sold Per Month
      Map<String, int> soldCountByMonth = {};
      QuerySnapshot productSnapshot4 = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: currentUserId)
          .where('markedAs', isEqualTo: 'Sold')
          .get();

      for (var doc in productSnapshot4.docs) {
        var data = doc.data() as Map<String, dynamic>;
        var soldDate = data['soldDate'];

        DateTime? date;
        if (soldDate is Timestamp) {
          date = soldDate.toDate();
        } else if (soldDate is String) {
          date = _parseFirestoreDateString(soldDate);
        }

        if (date != null) {
          String formattedMonth =
              "${date.year}-${date.month.toString().padLeft(2, '0')}";
          soldCountByMonth[formattedMonth] =
              (soldCountByMonth[formattedMonth] ?? 0) + 1;
        }
      }

      List<ChartData> chartPoints2 = soldCountByMonth.entries
          .map((entry) => ChartData(entry.key, entry.value))
          .toList()
        ..sort((a, b) => a.label.compareTo(b.label));

      setState(() {
        chartData1 = chartPoints1;
        chartData2 = chartPoints2;
        totalRevenue = sumRevenue;
        totalViews = soldViews + saleViews;
        numSold = localNumSold;
        numSelling = localNumSelling;
      });

      // Update product lists
      await _updateProductLists();
    } catch (e) {
      print("Error in _fetchSoldProductsReport: $e");
    }
  }

  Future<void> _updateProductLists() async {
    try {
      // Fetch sold products
      QuerySnapshot soldSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: currentUserId)
          .where('markedAs', isEqualTo: 'Sold')
          .get();

      List<Map<String, dynamic>> soldProducts = soldSnapshot.docs.map((doc) {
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
          'username': currentUsername,
        };
      }).toList();

      // Fetch products for sale
      QuerySnapshot saleSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('userId', isEqualTo: currentUserId)
          .where('markedAs', isEqualTo: 'For Sale')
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
          'userId': data['userId'],
          'username': currentUsername,
        };
      }).toList();

      setState(() {
        userSoldProducts = soldProducts;
        userSaleProducts = saleProducts;
      });
    } catch (e) {
      print("Error updating product lists: $e");
    }
  }

  DateTime? _parseFirestoreDateString(String dateString) {
    try {
      // Convert Firestore date string to DateTime
      return DateTime.parse(dateString);
    } catch (e) {
      try {
        // Handle Firestore formatted dates like "February 8, 2025 at 12:10:00 PM UTC+8"
        return DateTime.parse(
            dateString.replaceAll(" at ", "T").replaceAll(" UTC+8", ""));
      } catch (e) {
        print("Failed to parse date: $dateString");
        return null;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchCurrentUser().then((_) => _fetchSoldProductsReport());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(85.0), // Set the custom height
        child: Container(
          child: AppBar(
            backgroundColor: Colors.transparent,
            title: Padding(
              padding: const EdgeInsets.only(top: 25.0), // Adjust this padding
              child: Text(
                LocalizationService.translate('summary_report'),
                style: GoogleFonts.urbanist(
                  textStyle: TextStyle(
                    color: lightColorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            leading: IconButton(
              padding: const EdgeInsets.only(top: 25.0),
              icon: Icon(Icons.arrow_back, color: lightColorScheme.primary),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(top: 25.0, right: 8.0),
                child: StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('Users Credentials')
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    // Check if the snapshot data exists and is valid
                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      return const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Color.fromRGBO(46, 127, 60, 1)),
                      );
                    }

                    var userData =
                        snapshot.data!.data() as Map<String, dynamic>;

                    // Set default values in case the profile data is missing or null
                    String profilePicUrl = userData['profile_picture'] ?? '';
                    String initial = userData['profile_initial'] ?? '';
                    Color profileColor = userData['profile_color'] != null
                        ? Color(userData['profile_color'])
                        : lightColorScheme.primary;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ProfileScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2.0),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: lightColorScheme.primary,
                            width: 2.0,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 16.0,
                          backgroundColor: profilePicUrl.isEmpty
                              ? profileColor
                              : Colors.transparent,
                          backgroundImage: profilePicUrl.isNotEmpty
                              ? NetworkImage(profilePicUrl)
                              : null,
                          child: profilePicUrl.isEmpty
                              ? Text(
                                  initial,
                                  style: const TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            centerTitle: true,
            elevation: 0, // Remove shadow for a flat look
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 16),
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
                  width: MediaQuery.of(context).size.width * 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocalizationService.translate('total_revenue')
                                  .toUpperCase(),
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(
                              height: 2,
                            ),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '₱ ',
                                    style: GoogleFonts.urbanist(
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                      color: lightColorScheme.primary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: totalRevenue.toStringAsFixed(
                                        2), // Only this part will be green

                                    style: GoogleFonts.urbanist(
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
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
              SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocalizationService.translate('product_views')
                                  .toUpperCase(),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(
                              height: 2,
                            ),
                            Text(
                              totalViews.toString(),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.urbanist(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: lightColorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  Expanded(
                    child: Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocalizationService.translate('sold_products')
                                  .toUpperCase(),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(
                              height: 2,
                            ),
                            Text(
                              numSold.toString(),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.urbanist(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: lightColorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width * 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment
                                  .spaceBetween, // Ensures left and right alignment
                              children: [
                                Text(
                                  LocalizationService.translate(
                                      'product_views_chart'),
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  totalViews
                                      .toString(), // Replace with your desired text
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: lightColorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 2,
                            ),
                            // SfCartesianChart(
                            //   primaryXAxis: CategoryAxis(
                            //     title: AxisTitle(
                            //       text: "Date (MM-DD)",
                            //       textStyle: GoogleFonts.urbanist(
                            //         textStyle: TextStyle(
                            //           fontSize: 11,
                            //           color: Colors.black,
                            //           fontWeight: FontWeight.bold,
                            //         ),
                            //       ), // Adjust the font size as needed
                            //     ),
                            //   ),
                            //   primaryYAxis: NumericAxis(
                            //     title: AxisTitle(
                            //       text: LocalizationService.translate(
                            //           'views_count'),
                            //       textStyle: GoogleFonts.urbanist(
                            //         textStyle: TextStyle(
                            //           fontSize: 11,
                            //           color: Colors.black,
                            //           fontWeight: FontWeight.bold,
                            //         ),
                            //       ), // Adjust the font size as needed// Adjust the font size as needed
                            //     ),
                            //   ),
                            //   tooltipBehavior: TooltipBehavior(enable: true),
                            //   series: <LineSeries<ChartData, String>>[
                            //     LineSeries<ChartData, String>(
                            //       dataSource: chartData1,
                            //       xValueMapper: (ChartData data, _) =>
                            //           data.label,
                            //       yValueMapper: (ChartData data, _) =>
                            //           data.value,
                            //       dataLabelSettings:
                            //           DataLabelSettings(isVisible: true),
                            //       markerSettings:
                            //           MarkerSettings(isVisible: true),
                            //       color: lightColorScheme.primary, // Line color
                            //     ),
                            //   ],
                            // ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 6),
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width * 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocalizationService.translate(
                                  'sold_products_per_month'),
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(
                              height: 2,
                            ),
                            // chart 2
                            // SfCartesianChart(
                            //   primaryXAxis: CategoryAxis(
                            //     title: AxisTitle(
                            //       text: "Month (YYYY-MM)",
                            //       textStyle: GoogleFonts.urbanist(
                            //         textStyle: TextStyle(
                            //           fontSize: 11,
                            //           color: Colors.black,
                            //           fontWeight: FontWeight.bold,
                            //         ),
                            //       ), // Adjust the font size as needed),
                            //     ),
                            //   ),
                            //   primaryYAxis: NumericAxis(
                            //     title: AxisTitle(
                            //       text: LocalizationService.translate(
                            //               'products_sold')
                            //           .toUpperCase(),
                            //       textStyle: GoogleFonts.urbanist(
                            //         textStyle: TextStyle(
                            //           fontSize: 11,
                            //           color: Colors.black,
                            //           fontWeight: FontWeight.bold,
                            //         ),
                            //       ),
                            //     ),
                            //   ),
                            //   tooltipBehavior: TooltipBehavior(enable: true),
                            //   series: <ChartSeries<ChartData, String>>[
                            //     ColumnSeries<ChartData, String>(
                            //       dataSource: chartData2,
                            //       xValueMapper: (ChartData data, _) =>
                            //           data.label, // Month (YYYY-MM)
                            //       yValueMapper: (ChartData data, _) =>
                            //           data.value, // Sold Count
                            //       dataLabelSettings:
                            //           DataLabelSettings(isVisible: true),
                            //       color: lightColorScheme
                            //           .primary, // Customize bar color
                            //     ),
                            //   ],
                            // )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sold Products
              Padding(
                padding: const EdgeInsets.only(left: 7.0, right: 7.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      LocalizationService.translate(
                          'sold_products'.toUpperCase()),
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
                                builder: (context) => UserSoldProducts(),
                              ),
                            );
                          },
                          child: Text(
                            'View More',
                            style: GoogleFonts.urbanist(
                              textStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.arrow_forward, color: Colors.grey),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserSoldProducts(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: userSoldProducts.take(2).map((product) {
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
                            markedAs: 'Sold',
                            soldTo: product['soldTo'] ?? '',
                            imageUrl: product['image'] ?? '',
                            classTags: product['classTags'] ?? '',
                            createdAt: createdDateTime ??
                                DateTime.now(), // Pass DateTime object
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
                                width: 100, // Set width to prevent stretching
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(Icons.image_not_supported,
                                        size: 100, color: Colors.grey),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Product Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                          text: "Posted on ",
                                          style: GoogleFonts.urbanist(
                                            fontSize: 13,
                                            color: Colors.black,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              _formatDate(product['createdAt']),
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
                                          text: "Sold in ",
                                          style: GoogleFonts.urbanist(
                                            fontSize: 13,
                                            color: Colors.black,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              _formatDate(product['soldDate']),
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
                                          text: "Sold to ",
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
              ),
              SizedBox(
                height: 8,
              ),

              // Sold Products
              Padding(
                padding: const EdgeInsets.only(left: 7.0, right: 7.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PRODUCTS FOR SALE',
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
                                builder: (context) => UserSaleProducts(),
                              ),
                            );
                          },
                          child: Text(
                            'View More',
                            style: GoogleFonts.urbanist(
                              textStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.arrow_forward, color: Colors.grey),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserSaleProducts(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: userSaleProducts.take(2).map((product) {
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
                            markedAs: 'For Sale',
                            soldTo: product['soldTo'] ?? '',
                            imageUrl: product['image'] ?? '',
                            classTags: product['classTags'] ?? '',
                            createdAt: createdDateTime ??
                                DateTime.now(), // Pass DateTime object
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
                                width: 100, // Set width to prevent stretching
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(Icons.image_not_supported,
                                        size: 100, color: Colors.grey),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Product Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 15),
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
                                          text: "Posted on ",
                                          style: GoogleFonts.urbanist(
                                            fontSize: 13,
                                            color: Colors.black,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              _formatDate(product['createdAt']),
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
              ),
              SizedBox(
                height: 8,
              ),
            ],
          ),
        ),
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

class ChartData {
  final String label; // Date (MM-DD)
  final int value; // Count of views

  ChartData(this.label, this.value);
}
