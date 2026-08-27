import 'dart:io';
import 'dart:ui';
import 'package:gebet/users_page/login.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? userData;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final userDocRef = FirebaseFirestore.instance
          .collection('patients')
          .doc(uid);
      final docSnapshot = await userDocRef.get();

      if (!docSnapshot.exists) {
        debugPrint("Belge bulunamadı.");
        return;
      }

      final data = docSnapshot.data();
      final userDataMap = <String, dynamic>{};

      userDataMap['name'] = data?['name'] ?? "Bilinmiyor";
      userDataMap['photoUrl'] = data?['photoUrl']; // 🔹 profil resmi url

      final personalDetails = data?['details']?['personalDetails'];

      if (personalDetails == null) {
        debugPrint("Kişisel veriler bulunamadı.");
        return;
      }

      userDataMap['pregnancyOrder'] =
          int.tryParse(personalDetails['pregnancyOrder'].toString()) ?? 0;
      userDataMap['pregnancyWeek'] =
          int.tryParse(personalDetails['pregnancyWeek'].toString()) ?? 0;
      userDataMap['bmi'] =
          double.tryParse(personalDetails['bmi'].toString()) ?? 0.0;
      userDataMap['weight'] =
          double.tryParse(personalDetails['weight'].toString()) ?? 0.0;
      userDataMap['height'] =
          int.tryParse(personalDetails['height'].toString()) ?? 0;

      setState(() {
        userData = userDataMap;
      });
    } catch (e) {
      debugPrint('Veri yüklenirken hata oluştu: $e');
    }
  }

  Future<void> _pickAndUploadImage() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600, // boyutu küçült
      maxHeight: 600,
      imageQuality: 70,
    );

    if (pickedFile == null) return;

    File file = File(pickedFile.path);

    try {
      final ref = FirebaseStorage.instance.ref().child(
        'patients_profile_pictures/$uid.jpg',
      );

      // 🔹 Yükleme sırasında progress göstermek için
      final uploadTask = ref.putFile(file);

      // Progress listener
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Fotoğraf yükleniyor...'),
          content: StreamBuilder<TaskSnapshot>(
            stream: uploadTask.snapshotEvents,
            builder: (context, snapshot) {
              double progress = 0;
              if (snapshot.hasData) {
                final snap = snapshot.data!;
                progress = snap.bytesTransferred / snap.totalBytes;
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 10),
                  Text('${(progress * 100).toStringAsFixed(0)}%'),
                ],
              );
            },
          ),
        ),
      );

      await uploadTask; // upload tamamlanana kadar bekle
      Navigator.of(context).pop(); // progress dialog kapat

      // 🔹 Download URL al
      final downloadUrl = await ref.getDownloadURL();

      // 🔹 Firestore güncelle
      await FirebaseFirestore.instance.collection('patients').doc(uid).update({
        'photoUrl': downloadUrl,
      });

      setState(() {
        userData?['photoUrl'] =
            "$downloadUrl?v=${DateTime.now().millisecondsSinceEpoch}";
      });
    } catch (e) {
      Navigator.of(context).pop(); // hata olsa bile dialog kapat
      debugPrint("Fotoğraf yüklenirken hata: $e");
    }
  }

  Widget _buildInfoTile(
    String label,
    String value, {
    bool isCentered = false,
    Widget? leading, // ⚡ Burayı ekledik
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading:
            leading ?? const Icon(Icons.info_outline, color: Colors.deepPurple),
        title: isCentered
            ? Center(child: Text(label, textAlign: TextAlign.center))
            : Text(label),
        subtitle: isCentered
            ? Center(
                child: Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              )
            : Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildExtraBox() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.pink.shade100.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.pinkAccent),
      ),
      child: Row(
        children: const [
          Icon(Icons.favorite, color: Colors.pinkAccent),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Sağlıklı bir hamilelik dönemi için seni destekliyoruz 💖',
              style: TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: Stack(
        children: [
          CustomPaint(painter: CirclePainter(), child: Container()),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
            child: Container(color: Colors.white.withOpacity(0.1)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: userData == null
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap:
                              _pickAndUploadImage, // Fotoğraf yükleme fonksiyonu
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey.shade200,
                            child: ClipOval(
                              child:
                                  userData != null &&
                                      userData!['photoUrl'] != null
                                  ? Image.network(
                                      userData!['photoUrl'],
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        // Network image yüklenemezse fallback asset
                                        return Image.asset(
                                          'assets/imag/users.jpeg',
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    )
                                  : Image.asset(
                                      'assets/imag/users.jpeg',
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          userData!['name'] ?? "Yok",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        _buildInfoTile(
                          "Gebelik",
                          "${userData!['pregnancyOrder'] ?? 'Bilinmiyor'}. Hamileliğiniz",
                        ),
                        _buildInfoTile(
                          "Hafta",
                          "${userData!['pregnancyWeek']+4} . Haftadasınız",
                        ),
                        _buildInfoTile(
                          "Vücut Kitle İndeksiniz",
                          "${userData!['bmi'] ?? 'Bilinmiyor'}",
                        ),
                        _buildInfoTile(
                          "Kilonuz",
                          "${userData!['weight'] ?? 'Bilinmiyor'} kg",
                          leading: GestureDetector(
                            onTap: () {
                              final weightController = TextEditingController(
                                text: userData!['weight'].toString(),
                              );

                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text(
                                    "Kilonuzu Güncelleyin (kg)",
                                  ),
                                  content: TextField(
                                    controller: weightController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      hintText: "Kilonuzu girin",
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: const Text(
                                        "İptal",
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () async {
                                        final newWeight = double.tryParse(
                                          weightController.text.trim(),
                                        );
                                        if (newWeight != null) {
                                          final uid = FirebaseAuth
                                              .instance
                                              .currentUser
                                              ?.uid;
                                          if (uid != null) {
                                            await FirebaseFirestore.instance
                                                .collection('patients')
                                                .doc(uid)
                                                .update({
                                                  'details.personalDetails.weight':
                                                      newWeight,
                                                });

                                            setState(() {
                                              userData!['weight'] = newWeight;
                                              final heightCm =
                                                  userData!['height'] ?? 0;
                                              if (heightCm > 0) {
                                                userData!['bmi'] =
                                                    (newWeight /
                                                            ((heightCm / 100) *
                                                                (heightCm /
                                                                    100)))
                                                        .toStringAsFixed(2);
                                              }
                                            });
                                          }
                                        }
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text(
                                        "Kaydet",
                                        style: TextStyle(color: Colors.black),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.info_outline,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),
                        _buildInfoTile(
                          "Boyunuz",
                          "${userData!['height'] ?? 'Bilinmiyor'} cm",
                        ),
                        const SizedBox(height: 20),
                        _buildExtraBox(),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                            if (!mounted) return;
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => LoginPage(),
                              ),
                              (route) => false,
                            );
                          },
                          icon: const Icon(Icons.logout, color: Colors.white),
                          label: const Text('Çıkış Yap'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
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
