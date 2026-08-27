import 'package:flutter/material.dart';
import 'dart:ui';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      extendBodyBehindAppBar: true, // AppBar'ın arkasına da çizmeye devam etsin
      body: Stack(
        children: [
          // Arka plan daireler
          CustomPaint(painter: CirclePainter(), child: Container()),

          // Blur efekti
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
              child: Container(color: Colors.white.withOpacity(0.1)),
            ),
          ),

          // Ortadaki yazı
          const Center(
            child: Text(
              "Yakında aktif olacak",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                fontFamily: 'Dancing',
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
