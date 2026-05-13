import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class UpdateSoldToFieldPage extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DateTime _getRandomDateBetween(DateTime start, DateTime end) {
    final random = Random();

    // Calculate total days between dates
    final daysDifference = end.difference(start).inDays;

    // Get a random number of days to add (safe integer range)
    final randomDays = random.nextInt(daysDifference + 1);

    // Add the random days to start date
    final randomDate = start.add(Duration(days: randomDays));

    // Add random hours, minutes, and seconds
    final randomHours = random.nextInt(24);
    final randomMinutes = random.nextInt(60);
    final randomSeconds = random.nextInt(60);

    return DateTime(
      randomDate.year,
      randomDate.month,
      randomDate.day,
      randomHours,
      randomMinutes,
      randomSeconds,
    );
  }

  Future<void> _update() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('Products').get();
      WriteBatch batch = _firestore.batch();

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        if (data.containsKey('views')) {
          int viewsCount = data['views'] ?? 0;
          List<dynamic> existingViewsTime = data['viewsTime'] ?? [];

          if (existingViewsTime.length < viewsCount) {
            List<Timestamp> newTimestamps = [];
            Timestamp? createdAt = data['createdAt'] as Timestamp?;

            if (createdAt != null) {
              DateTime startDate = createdAt.toDate();
              DateTime endDate = DateTime(DateTime.now().year, 2, 8, 12, 0);

              if (startDate.isBefore(endDate)) {
                while (newTimestamps.length <
                    (viewsCount - existingViewsTime.length)) {
                  DateTime randomDate =
                      _getRandomDateBetween(startDate, endDate);
                  newTimestamps.add(Timestamp.fromDate(randomDate));
                }

                // Sort timestamps chronologically
                newTimestamps.sort((a, b) => a.compareTo(b));

                batch.update(_firestore.collection('Products').doc(doc.id), {
                  'viewsTime': FieldValue.arrayUnion(newTimestamps),
                });

                print(
                    "Prepared update for ${doc.id}: Adding ${newTimestamps.length} timestamps");
              } else {
                print(
                    "Skipping ${doc.id}: createdAt is after February 8, 12 PM");
              }
            }
          }
        }
      }

      await batch.commit();
      print("Batch update completed successfully!");
    } catch (e) {
      print('Error updating viewsTime: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Products')),
      body: Center(
        child: ElevatedButton(
          onPressed: _update,
          child: const Text('Update'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
