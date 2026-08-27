import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gebet/main.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey1 = GlobalKey<FormState>();
  bool _obscurePassword = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _adSoyadController = TextEditingController();
  final _telefonController = TextEditingController();
  final _phoneFormatter = MaskTextInputFormatter(
    mask: '0###-###-####',
    filter: {"#": RegExp(r'\d')},
  );

  final firebaseAuth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _adSoyadController.dispose();
    _telefonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: SafeArea(
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: CustomPaint(
        painter: CirclePainter(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kayıt Ol',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Ad Soyad (tek satır)
                    const Text(
                      'Ad Soyad',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: _adSoyadController,
                      decoration: const InputDecoration(
                        hintText: 'Ad ve soyadınızı girin',
                        border: UnderlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().split(' ').length < 2) {
                          return 'Lütfen ad ve soyadınızı girin';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),
                    const Text(
                      'Telefon Numarası',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: _telefonController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [_phoneFormatter],
                      decoration: const InputDecoration(
                        hintText: '05XX-XXX-XXXX',
                        border: UnderlineInputBorder(),
                      ),
                      validator: null, // Validator kaldırıldı
                    ),

                    const SizedBox(height: 20),
                    // E-Posta
                    const Text(
                      'E-Posta',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        hintText: 'E-posta adresinizi yazın',
                        border: UnderlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Lütfen e-posta girin';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),
                    // Şifre
                    const Text(
                      'Şifre',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Şifrenizi yazın',
                        border: const UnderlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Şifre en az 6 karakter olmalı';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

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
                          if (_formKey1.currentState!.validate()) {
                            try {
                              // 📌 Telefon numarası kontrolü kaldırıldı,
                              // herkes kayıt olabilir.
                              final userCredential = await firebaseAuth
                                  .createUserWithEmailAndPassword(
                                    email: _emailController.text.trim(),
                                    password: _passwordController.text.trim(),
                                  );

                              final uid = userCredential.user!.uid;
                              final fullName = _adSoyadController.text.trim();
                              final parts = fullName.split(' ');
                              final ad = parts.first;
                              final soyad = parts.sublist(1).join(' ');

                              await firestore
                                  .collection("patients")
                                  .doc(uid)
                                  .set({
                                    'name': ad,
                                    'surname': soyad,
                                    'email': _emailController.text.trim(),
                                    'id': uid,
                                    'phone': _telefonController.text.trim(),
                                    'check': false,
                                  });

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const Main(),
                                ),
                              );
                            } on FirebaseAuthException catch (e) {
                              String mesaj = 'Bir hata oluştu.';
                              if (e.code == 'email-already-in-use') {
                                mesaj = 'Bu E-posta adresi zaten kayıtlı.';
                              } else if (e.message != null) {
                                mesaj = e.message!;
                              }

                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Hata'),
                                  content: Text(mesaj),
                                  actions: [
                                    TextButton(
                                      child: const Text('Tamam'),
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                    ),
                                  ],
                                ),
                              );
                            } catch (e, stacktrace) {
                              print('Beklenmeyen Hata: $e');
                              print(stacktrace);
                              showDialog(
                                context: context,
                                builder: (context) => const AlertDialog(
                                  title: Text('Hata'),
                                  content: Text('Bilinmeyen bir hata oluştu.'),
                                ),
                              );
                            }
                          }
                        },
                        child: const Text(
                          'Devam Et',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ),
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
