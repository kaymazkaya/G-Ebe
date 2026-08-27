import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  bool? isAllowed; // null = yükleniyor, true = izinli, false = reddedildi
  String? _hospitalName;
  bool _hasPendingRequest = false;
  List<Map<String, dynamic>> allTasks = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _checkPermission();
    fetchTasksFromFirebase();
  }

  String _formatDate(String rawDate) {
    try {
      // Firestore'dan gelen date stringini DateTime'a çevir
      DateTime parsedDate = DateTime.parse(rawDate);
      // Tersten formatla: DD MM YYYY
      return DateFormat('dd MM yyyy').format(parsedDate);
    } catch (e) {
      return rawDate; // Eğer parse edemezse olduğu gibi bırak
    }
  }

  Future<void> _checkPermission() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      setState(() => isAllowed = false);
      return;
    }

    final doc = await _firestore.collection('patients').doc(uid).get();
    final data = doc.data();

    if (doc.exists) {
      final isChecked = data?['check'] == true;
      final hospitalId = data?['hospitalId'];

      if (!isChecked && hospitalId != null) {
        final hospitals = await _firestore
            .collection('hospitals')
            .where('id', isEqualTo: hospitalId)
            .limit(1)
            .get();

        if (hospitals.docs.isNotEmpty) {
          setState(() {
            _hasPendingRequest = true;
            _hospitalName = hospitals.docs.first.data()['name'];
          });
        }
      }

      setState(() => isAllowed = isChecked);
    } else {
      setState(() => isAllowed = false);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> fetchTasksFromFirebase() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: uid)
        .orderBy('date')
        .get();

    List<Map<String, dynamic>> loadedTasks = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final date = data['date'] ?? 'Tarih Yok';
      final time = data['time'] ?? 'Saat Yok';
      final notes = data['notes'] ?? 'Not Yok';

      loadedTasks.add({'date': date, 'time': time, 'title': notes});
    }

    if (mounted) {
      setState(() {
        allTasks = loadedTasks;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isAllowed == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (isAllowed == false) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            CustomPaint(
              size: MediaQuery.of(context).size,
              painter: CirclePainter(),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
                child: Container(color: Colors.white.withOpacity(0.5)),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  if (_hasPendingRequest)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: Colors.amber[50],
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '📋 ${_hospitalName ?? "Bir hastane"} sistemine eklenmek için istek aldınız.',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final uid = _auth.currentUser?.uid;
                                      if (uid != null) {
                                        await _firestore
                                            .collection('patients')
                                            .doc(uid)
                                            .update({'check': true});
                                        setState(() {
                                          isAllowed = true;
                                          _hasPendingRequest = false;
                                        });
                                        _showSnackbar(
                                          "Hesabınız onaylandı",
                                          Colors.green,
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      "Onayla",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green[600],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final uid = _auth.currentUser?.uid;
                                      if (uid != null) {
                                        await _firestore
                                            .collection('patients')
                                            .doc(uid)
                                            .update({
                                              'hospitalId': FieldValue.delete(),
                                              'check': false,
                                            });
                                        setState(() {
                                          _hasPendingRequest = false;
                                        });
                                        _showSnackbar(
                                          "İstek reddedildi",
                                          Colors.redAccent,
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      "Sil",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red[400],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.02),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: const Text(
                  "🔒 Bu bölüme erişim için özel hastane kaydınızın bulunması gerekiyor.\n📋 Lütfen kayıt işlemlerinizi tamamladıktan sonra tekrar deneyin.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: CirclePainter(),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
              child: Container(color: Colors.white.withOpacity(0.1)),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: allTasks.length,
                  itemBuilder: (context, index) {
                    final task = allTasks[index];
                    final date = task['date'];
                    final time = task['time'];
                    final title = task['title'];

                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9D0F6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.event_note,
                            size: 20,
                            color: Colors.deepPurple,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatDate(date) + " - $time",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black45,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()..color = const Color(0xFFD3A0FF);
    final paint2 = Paint()..color = const Color(0xFFFFDFB7);
    final paint3 = Paint()..color = const Color(0xFFF9D0F6);

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.2),
      125,
      paint1,
    );
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.4), 125, paint2);
    canvas.drawCircle(
      Offset(size.width * 0.75, size.height * 0.85),
      175,
      paint3,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
