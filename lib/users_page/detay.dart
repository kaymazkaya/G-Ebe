import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gebet/main.dart';

class OBS extends StatefulWidget {
  const OBS({super.key});

  @override
  State<OBS> createState() => _OBSState();
}

class _OBSState extends State<OBS> {
  final GlobalKey<FormState> _formKey4 = GlobalKey<FormState>();

  String? _pregnancyWeek = "Seçiniz";
  String? _babyWeight = "Seçiniz";
  bool _smokes = false;
  bool _hasChronic = false;
  bool _work = false;
  String? dogumbilg = "Seçiniz";

  final firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void dispose() {
    super.dispose();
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
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Önceki Hamilelik Bilgileri',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        'Önceki Doğum Şekliniz',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 5),
                      DropdownButtonFormField<String>(
                        value: dogumbilg,
                        items: ['Seçiniz', 'Normal', 'Sezeryan']
                            .map(
                              (String value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            dogumbilg = newValue;
                          });
                        },
                        decoration: const InputDecoration(
                          border: UnderlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == 'Seçiniz' || value == null) {
                            return 'Doğum yöntemini seçiniz';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Önceki Doğumunuzda Doğan Bebeğin Kilosu',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 5),
                      DropdownButtonFormField<String>(
                        value: _babyWeight,
                        items:
                            <String>[
                              'Seçiniz',
                              '2.4 kg altı',
                              '2.5 ve 3.5 kg arası ',
                              '3.5 kg üzeri',
                            ].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _babyWeight = newValue;
                          });
                        },
                        decoration: const InputDecoration(
                          border: UnderlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == 'Seçiniz') {
                            return 'Bebeğin kilosunu seçiniz';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Checkbox(
                            value: _smokes,
                            onChanged: (value) {
                              setState(() {
                                _smokes = value!;
                              });
                            },
                          ),
                          const Text('Düşük/Kürtaj Yaptınız mı?'),
                        ],
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Checkbox(
                            value: _hasChronic,
                            onChanged: (value) {
                              setState(() {
                                _hasChronic = value!;
                              });
                            },
                          ),
                          const Text('Gebelikte hastalık yaşadınız mı?'),
                        ],
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Checkbox(
                            value: _work,
                            onChanged: (value) {
                              setState(() {
                                _work = value!;
                              });
                            },
                          ),
                          const Text('Genetik rahatsızlık tanısı kondu mu?'),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9B25F9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            if (_formKey4.currentState?.validate() ?? false) {
                              try {
                                final currentUser = _auth.currentUser;
                                if (currentUser != null) {
                                  String uid = currentUser.uid;
                                  await firebaseFirestore
                                      .collection("patients")
                                      .doc(uid)
                                      .set({
                                        "details": {
                                          "pastPregnancy": {
                                            "pregnancyWeek": _pregnancyWeek,
                                            "birthType": dogumbilg,
                                            "babyWeight": _babyWeight,
                                            "miscarry": _smokes
                                                ? "Evet"
                                                : "Hayır",
                                            "diseaseWhilePregnant": _hasChronic
                                                ? "Evet"
                                                : "Hayır",
                                            "geneticDisease": _work
                                                ? "Evet"
                                                : "Hayır",
                                            "check": 'false',
                                          },
                                        },
                                      }, SetOptions(merge: true));

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Bilgiler başarıyla kaydedildi.',
                                      ),
                                    ),
                                  );
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(builder: (_) => Main()),
                                    (Route<dynamic> route) => false,
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Kullanıcı oturumu bulunamadı.',
                                      ),
                                    ),
                                  );
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Hata: ${e.toString()}'),
                                  ),
                                );
                              }
                            }
                          },
                          child: const Text(
                            'Kaydet',
                            style: TextStyle(fontSize: 16, color: Colors.white),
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
