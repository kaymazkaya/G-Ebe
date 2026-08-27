import 'dart:ui';
import 'package:flutter/material.dart';

// Tüm eğitim sayfalarını import ediyoruz
import 'package:gebet/education/education_1.dart';
import 'package:gebet/education/education_10.dart';
import 'package:gebet/education/education_11.dart';
import 'package:gebet/education/education_12.dart';
import 'package:gebet/education/education_13.dart';
import 'package:gebet/education/education_14.dart';
import 'package:gebet/education/education_15.dart';
import 'package:gebet/education/education_16.dart';
import 'package:gebet/education/education_17.dart';
import 'package:gebet/education/education_18.dart';
import 'package:gebet/education/education_19.dart';
import 'package:gebet/education/education_2.dart';
import 'package:gebet/education/education_20.dart';
import 'package:gebet/education/education_21.dart';
import 'package:gebet/education/education_22.dart';
import 'package:gebet/education/education_23.dart';
import 'package:gebet/education/education_24.dart';
import 'package:gebet/education/education_25.dart';
import 'package:gebet/education/education_26.dart';
import 'package:gebet/education/education_27.dart';
import 'package:gebet/education/education_3.dart';
import 'package:gebet/education/education_4.dart';
import 'package:gebet/education/education_5.dart';
import 'package:gebet/education/education_6.dart';
import 'package:gebet/education/education_7.dart';
import 'package:gebet/education/education_8.dart';
import 'package:gebet/education/education_9.dart';

class EgitimlerPage extends StatelessWidget {
  final List<String> egitimTitles = [
    'Gebe Okulunun Amacı ve Hedefi',
    'Antenetal Takip ve Önemi',
    'Gebelik Fizyolojisi Ve Evreleri',
    'Gebelikte Fizyolojik Değişiklikler',
    'Gebelikte Tarama Testleri',
    'Hastaneye Başvurulması Gereken Acil Durum Belirtileri',
    'Gebelik Egzersizleri',
    'Gebelikte Ve Lohusalıkta Beslenme',
    'Sorunlu Gebelerin Beslenmesi',
    'Hamilelikte Diabet Sorunları',
    'Gebelik Psikolojisi',
    'Lohusalık Psikolojisi',
    'Gebelikte Risk Faktörleri',
    'Epidural Anljezi İle Doğum',
    'Yenidoğan Özellikleri ve Problemleri',
    'Aile Planlaması',
    'Doğum Sonrası Egzersiz',
    'Gebelikte Kas İskelet Sistemi Değişiklikleri',
    'Doğumu Kolaylaştıracak Egzersizler',
    'Doğum Sonu Dönem',
    'Anne Sütü ve Emzirmenin Önemi ve Yararları',
    'Perine Masajı',
    'Doğum Mekanizması ve Doğum Yöntemleri',
    'Alternatif Doğum Teknikleri',
    'Ikınma Teknikleri, Masaj ve Nefes Teknikleri',
    'Doğum ağrısı ile ilaçsız baş etme yöntemleri',
    'Kegel Egzersizleri',
  ];

  final List<Widget> egitimPages = [
    Egitim1(),
    Egitim2(),
    Egitim3(),
    Egitim4(),
    Egitim5(),
    Egitim6(),
    Egitim7(),
    Egitim8(),
    Egitim9(),
    Egitim10(),
    Egitim11(),
    Egitim12(),
    Egitim13(),
    Egitim14(),
    Egitim15(),
    Egitim16(),
    Egitim17(),
    Egitim18(),
    Egitim19(),
    Egitim20(),
    Egitim21(),
    Egitim22(),
    Egitim23(),
    Egitim24(),
    Egitim25(),
    Egitim26(),
    Egitim27(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          // Kenarları yumuşatmak istersen
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 250, sigmaY: 250),
            child: AppBar(
              backgroundColor:
                  Colors.white.withOpacity(0.1), // Şeffaf ve cam gibi görünüm
              elevation: 0,
              title: Text(
                "Eğitimler",
                style: TextStyle(color: Colors.black87),
              ),
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          CustomPaint(painter: CirclePainter(), child: Container()),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
              child: Container(color: Colors.white.withOpacity(0.1)),
            ),
          ),
          ListView.builder(
            itemCount: egitimTitles.length,
            itemBuilder: (context, index) {
              String image = 'assets/egitimler/${index + 1}.png';
              String title = egitimTitles[index];

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => egitimPages[index]),
                  );
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 140,
                        height: 80,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(image),
                            fit: BoxFit.cover,
                            colorFilter: ColorFilter.mode(
                              Colors.purple.withOpacity(0.2),
                              BlendMode.darken,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
        Offset(size.width * 0.85, size.height * 0.2), 125, paint1);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.4), 125, paint2);
    canvas.drawCircle(
        Offset(size.width * 0.75, size.height * 0.85), 175, paint3);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
