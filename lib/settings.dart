import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseUpdateApp extends StatelessWidget {
  const FirebaseUpdateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: FirebaseUpdatePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FirebaseUpdatePage extends StatefulWidget {
  const FirebaseUpdatePage({super.key});

  @override
  State<FirebaseUpdatePage> createState() => _FirebaseUpdatePageState();
}

class _FirebaseUpdatePageState extends State<FirebaseUpdatePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _checkAndUpdatePregnancyWeeks();
  }

  Future<void> _checkAndUpdatePregnancyWeeks() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('patients')
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final personalDetails = data['details']?['personalDetails'];

        if (personalDetails != null &&
            personalDetails['firstEntryDate'] != null &&
            personalDetails['pregnancyWeek'] != null) {
          final Timestamp firstEntryTimestamp =
              personalDetails['firstEntryDate'];
          final DateTime firstEntryDate = firstEntryTimestamp.toDate();
          final DateTime now = DateTime.now();

          final differenceInDays = now.difference(firstEntryDate).inDays;

          if (differenceInDays >= 7) {
            final int currentWeek = personalDetails['pregnancyWeek'];
            final int updatedWeek = currentWeek + 1;

            await doc.reference.update({
              'details.personalDetails.pregnancyWeek': updatedWeek,
              'details.personalDetails.firstEntryDate': Timestamp.fromDate(now),
            });

            print('Updated doc ${doc.id}: pregnancyWeek -> $updatedWeek');
          }
        }
      }
    } catch (e) {
      print('Hata oluştu: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text("Veriler kontrol edildi.")));
  }
}
