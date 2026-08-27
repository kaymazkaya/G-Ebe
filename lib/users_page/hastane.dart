import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';

class HospitalInfoPage extends StatefulWidget {
  const HospitalInfoPage({super.key});

  @override
  State<HospitalInfoPage> createState() => _HospitalInfoPageState();
}

class _HospitalInfoPageState extends State<HospitalInfoPage> {
  String? hospitalName;
  bool? hospitalApproved;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchHospitalInfo();
  }

  Future<void> _fetchHospitalInfo() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        setState(() {
          _error = 'Kullanıcı oturumu bulunamadı.';
          _loading = false;
        });
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('patients')
          .doc(uid)
          .get();

      if (!userDoc.exists) {
        setState(() {
          _error = 'Kullanıcı verisi bulunamadı.';
          _loading = false;
        });
        return;
      }

      final userData = userDoc.data()!;
      hospitalApproved = userData['hastane'] ?? false;
      final String? hastaneId = userData['hastane_id'];

      if (hastaneId == null) {
        setState(() {
          hospitalName = null;
          _loading = false;
        });
        return;
      }

      final hospitalDoc = await FirebaseFirestore.instance
          .collection('hospitals')
          .doc(hastaneId)
          .get();

      if (!hospitalDoc.exists) {
        setState(() {
          _error = 'Hastane bilgisi bulunamadı.';
          _loading = false;
        });
        return;
      }

      hospitalName = hospitalDoc.data()?['name'] ?? 'Bilinmeyen Hastane';

      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Hata oluştu: $e';
        _loading = false;
      });
    }
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('URL açılamadı: $url')));
    }
  }

  Future<void> _showApprovalDialog() async {
    if (hospitalName == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hastaneye Bağlanma Onayı'),
        content: Text(
          '$hospitalName hastanesine bağlanmak istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Reddet'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _approveHospitalConnection();
    }
  }

  Future<void> _approveHospitalConnection() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        setState(() {
          _error = 'Kullanıcı oturumu bulunamadı.';
          _loading = false;
        });
        return;
      }

      await FirebaseFirestore.instance.collection('patients').doc(uid).update({
        'hastane': true,
      });

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$hospitalName hastanesine başarıyla bağlandınız.'),
        ),
      );
    } catch (e) {
      setState(() {
        _error = 'Bağlantı sırasında hata oluştu: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: CirclePainter(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Center(
              child: _loading
                  ? const CircularProgressIndicator()
                  : _error != null
                  ? Text(
                      _error!,
                      style: const TextStyle(color: Colors.red, fontSize: 18),
                      textAlign: TextAlign.center,
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 50),
                        const Text(
                          'Hastane Bilgileri',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 30),
                        if (hospitalName == null)
                          const Text(
                            'Herhangi bir hastane tarafından sisteme eklenmediniz, lütfen hastanenizle iletişime geçiniz.',
                            style: TextStyle(fontSize: 14),
                            textAlign: TextAlign.center,
                          )
                        else if (hospitalApproved == false)
                          Column(
                            children: [
                              Text(
                                '$hospitalName hastanesi onayınızı bekliyor.',
                                style: const TextStyle(fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _showApprovalDialog,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF9B25F9),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                    vertical: 16,
                                  ),
                                ),
                                child: const Text(
                                  'Bağlanmayı Onayla',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            '$hospitalName hastanesine bağlısınız.',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        const SizedBox(height: 40),

                        // Kullanıcı ve hastane sözleşmesi linkleri
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            text: 'Uygulamaya kayıt olarak ',
                            style: const TextStyle(color: Colors.black),
                            children: [
                              TextSpan(
                                text: 'Kullanıcı Sözleşmesini',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () =>
                                      _launchURL('https://www.astronex.dev/'),
                              ),
                              const TextSpan(text: ' ve '),
                              TextSpan(
                                text: 'Hastane Sözleşmesini',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () =>
                                      _launchURL('https://www.astronex.dev/'),
                              ),
                              const TextSpan(text: ' kabul ediyorum.'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 80),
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
    final paint1 = Paint()
      ..color = const Color(0xFFD3A0FF).withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

    final paint2 = Paint()
      ..color = const Color(0xFFFFDFB7).withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

    final paint3 = Paint()
      ..color = const Color(0xFFF9D0F6).withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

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
