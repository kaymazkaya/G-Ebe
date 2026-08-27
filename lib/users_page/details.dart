import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gebet/main.dart';
import 'package:gebet/users_page/detay.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hamilelik Bilgileri',
      theme: ThemeData(primarySwatch: Colors.purple),
      home: const DetailsPage(),
    );
  }
}

class DetailsPage extends StatefulWidget {
  const DetailsPage({super.key});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final GlobalKey<FormState> _formKey5 = GlobalKey<FormState>();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _chronicController = TextEditingController();
  final TextEditingController _workController = TextEditingController();

  String? _selectedPregnancyNumber;
  String? _selectedNumber = 'Seçiniz';
  String? _age;
  String selectedBirthWeight = 'Seçiniz';
  String selectedBirthCount = 'Seçiniz';
  int veri = 0;
  int sayi = 12;

  bool _smokes = false;
  bool _drinks = false;
  bool _hasChronic = false;
  bool _work = false;

  final firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _chronicController.dispose();
    _workController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Arka plan çemberleri
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: CirclePainter(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Center(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hamilelik Bilgileri',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),

                      const Text('Yaşınız', style: TextStyle(fontSize: 14)),
                      const SizedBox(height: 5),
                      DropdownButtonFormField<String>(
                        value: selectedBirthWeight,
                        items:
                            <String>[
                              'Seçiniz',
                              '18 Yaş Altı',
                              '18-34 Yaş Arası',
                              '35-40 Yaş Arası',
                              '40 Yaş üzeri',
                            ].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedBirthWeight = newValue!;
                          });
                        },
                        decoration: const InputDecoration(
                          border: UnderlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == 'Seçiniz') {
                            return 'Yaşınızı seçin.';
                          }
                          _age = value;
                          return null;
                        },
                      ),
                      SizedBox(height: 20),
                      const Text(
                        'Kaçıncı Hamileliğiniz',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 5),
                      DropdownButtonFormField<String>(
                        value: _selectedNumber,
                        items:
                            <String>[
                              'Seçiniz',
                              '1',
                              '2',
                              '3',
                              '4',
                              '5',
                              '6',
                              '7',
                              '8',
                              '9',
                              '10',
                            ].map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedNumber = newValue!;
                          });
                        },
                        decoration: const InputDecoration(
                          border: UnderlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == 'Seçiniz') {
                            return 'Kaçıncı hamileliğiniz olduğunu seçiniz.';
                          }
                          _age = value;
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Hamilelik Haftası',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 5),
                      DropdownButtonFormField<String>(
                        value: selectedBirthCount,
                        items:
                            ['Seçiniz', ...List.generate(37, (i) => '${i + 4}')]
                                .map(
                                  (String value) => DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedBirthCount = newValue!;
                          });
                        },
                        decoration: const InputDecoration(
                          border: UnderlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == 'Seçiniz') {
                            return 'Hamilelik haftasını seçin.';
                          }
                          _selectedPregnancyNumber = value;
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          SizedBox(
                            width: 150,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Boyunuz (cm)',
                                  style: TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 5),
                                TextFormField(
                                  controller: _heightController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: 'Boyunuzu girin',
                                    border: UnderlineInputBorder(),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Boyunuzu girin.';
                                    }
                                    final height = double.tryParse(value);
                                    if (height == null || height > 200) {
                                      return 'Lütfen boyunuzu doğru giriniz.';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 40),
                          SizedBox(
                            width: 150,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kilonuz (kg)',
                                  style: TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 5),
                                TextFormField(
                                  controller: _weightController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: 'Kilonuzu girin',
                                    border: UnderlineInputBorder(),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Kilonuzu girin.';
                                    }
                                    final weight = double.tryParse(value);
                                    if (weight == null || weight > 200) {
                                      return 'Lütfen kilonuzu doğru giriniz.';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // Sigara checkbox
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Checkbox(
                                  value: _smokes,
                                  onChanged: (value) {
                                    setState(() {
                                      _smokes = value!;
                                    });
                                  },
                                ),
                                const Flexible(
                                  child: Text('Sigara kullanıyor musunuz?'),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Checkbox(
                                  value: _drinks,
                                  onChanged: (value) {
                                    setState(() {
                                      _drinks = value!;
                                    });
                                  },
                                ),
                                const Flexible(
                                  child: Text('Alkol kullanıyor musunuz?'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      // Kronik rahatsızlık checkbox
                      Row(
                        children: [
                          Checkbox(
                            value: _hasChronic,
                            onChanged: (value) {
                              setState(() {
                                _hasChronic = value!;
                              });
                            },
                          ),
                          const Text('Kronik rahatsızlığınız var mı?'),
                        ],
                      ),

                      if (_hasChronic)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: TextFormField(
                            controller: _chronicController,
                            decoration: const InputDecoration(
                              hintText: 'Kronik rahatsızlığınızı yazınız',
                              border: UnderlineInputBorder(),
                            ),
                            validator: (value) {
                              if (_hasChronic &&
                                  (value == null || value.isEmpty)) {
                                return 'Lütfen kronik rahatsızlığınızı yazınız.';
                              }
                              return null;
                            },
                          ),
                        ),
                      // Kronik rahatsızlık checkbox
                      Row(
                        children: [
                          Checkbox(
                            value: _work,
                            onChanged: (value) {
                              setState(() {
                                _work = value!;
                              });
                            },
                          ),
                          const Text('Çalışıyor musunuz?'),
                        ],
                      ),

                      if (_work)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: TextFormField(
                            controller: _workController,
                            decoration: const InputDecoration(
                              hintText: 'Mesleğinizi Yazınız',
                              border: UnderlineInputBorder(),
                            ),
                            validator: (value) {
                              if (_work && (value == null || value.isEmpty)) {
                                return 'Lütfen kronik rahatsızlığınızı yazınız.';
                              }
                              return null;
                            },
                          ),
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
                            if (_formKey5.currentState?.validate() ?? false) {
                              try {
                                final currentUser = _auth.currentUser;
                                if (currentUser != null) {
                                  double height =
                                      double.parse(_heightController.text) /
                                      100;
                                  double weight = double.parse(
                                    _weightController.text,
                                  );
                                  double bmi = weight / (height * height);
                                  String uid = currentUser.uid;
await firebaseFirestore
    .collection("patients")
    .doc(uid)
    .set(
  {
    "details": {
      "personalDetails": {
        "pregnancyOrder": int.parse(_selectedNumber!),
        "pregnancyWeek": int.parse(_selectedPregnancyNumber!) - 4,
        "age": (() {
          int ageInt = int.tryParse(_age.toString()) ?? 0;
          return ageInt == 1
              ? "18 Yaş Altı"
              : ageInt == 2
                  ? "18-34 Yaş Arası"
                  : ageInt == 3
                      ? "35-40 Yaş Arası"
                      : ageInt == 4
                          ? "40 Yaş Üstü"
                          : "Bilinmiyor";
        })(),
        "height": _heightController.text,
        "weight": _weightController.text,
        "bmi": bmi.toStringAsFixed(2),
        "smoke": _smokes ? "Evet" : "Hayır",
        "alcohol": _drinks ? "Evet" : "Hayır",
        "chronicDisease": _hasChronic ? _chronicController.text : "Yok",
        "workingStatus": _work ? _workController.text : "Yok",
        "firstEntryDate": FieldValue.serverTimestamp(), // <-- ilk kayıt zamanı
      },
    },
  },
                                        SetOptions(merge: true),
                                      ); // Bu, diğer verilerin silinmesini önler
                                  // Yönlendirme kısmı
                                  if (_selectedNumber == '1') {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const Main(),
                                      ),
                                    );
                                  } else {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const OBS(),
                                      ),
                                    );
                                  }
                                }
                              } catch (e) {
                                print('Hata: $e'); // Hata konsola yazdırılır
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Bir hata oluştu.'),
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
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
