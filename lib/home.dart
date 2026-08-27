import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:gebet/education/egitimler.dart';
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
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iconsax/iconsax.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen());
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  final FixedExtentScrollController _scrollController =
      FixedExtentScrollController();
  int _selectedPregnancyNumber = 0;
  Map<String, dynamic> _weeksData = {};
  int _selectedWeek = 10; // Scroll'dan seçilen geçici değer

  final FirebaseAuth _auth = FirebaseAuth.instance;
  Future<void> _fetchWeeksData() async {
    final snapshot = await FirebaseFirestore.instance.collection('weeks').get();
    final Map<String, dynamic> tempData = {};

    for (var doc in snapshot.docs) {
      tempData[doc.id] = doc.data();
    }

    if (!mounted) return;
    setState(() {
      _weeksData = tempData;
    });
  }

  Future<void> _fetchPregnancyWeek() async {
    final user = _auth.currentUser;
    if (user != null) {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('patients')
          .doc(user.uid)
          .get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        final pregnancyWeek =
            data?['details']?['personalDetails']?['pregnancyWeek'];

        if (!mounted) return;
        setState(() {
          _selectedPregnancyNumber =
              int.tryParse(pregnancyWeek?.toString() ?? '1') ?? 1;
        });

        _scrollController.animateToItem(
          _selectedPregnancyNumber,
          duration: Duration(
            milliseconds: (_selectedPregnancyNumber * 40).clamp(100, 1000),
          ),
          curve: Curves.easeOutExpo,
        );
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Burada gelen veri 40 olsun
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.jumpToItem(_selectedWeek - 1);
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchWeeksData();
    _fetchPregnancyWeek();
    _selectedWeek = _selectedPregnancyNumber;

    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.0, end: 5.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String getTrimester(int week) {
    if (week <= 12) {
      return "1. Trimester";
    } else if (week <= 26) {
      return "2. Trimester";
    } else {
      return "3. Trimester";
    }
  }

  final renk = Colors.black;
  final List<Map<String, String>> babyData = [
    {"week": "4", "height": "1 mm", "weight": "0.1 gr"},
    {"week": "5", "height": "3 mm", "weight": "0.2 gr"},
    {"week": "6", "height": "5 mm", "weight": "0.4 gr"},
    {"week": "7", "height": "1 cm", "weight": "0.8 gr"},
    {"week": "8", "height": "1.6 cm", "weight": "1.2 gr"},
    {"week": "9", "height": "2.3 cm", "weight": "2 gr"},
    {"week": "10", "height": "3.2 cm", "weight": "4 gr"},
    {"week": "11", "height": "4.1 cm", "weight": "7 gr"},
    {"week": "12", "height": "5.2 cm", "weight": "14 gr"},
    {"week": "13", "height": "6.3 cm", "weight": "23 gr"},
    {"week": "14", "height": "7.5 cm", "weight": "43 gr"},
    {"week": "15", "height": "9 cm", "weight": "70 gr"},
    {"week": "16", "height": "10.3 cm", "weight": "100 gr"},
    {"week": "17", "height": "11.3 cm", "weight": "140 gr"},
    {"week": "18", "height": "13.3 cm", "weight": "190 gr"},
    {"week": "19", "height": "15 cm", "weight": "240 gr"},
    {"week": "20", "height": "16 cm", "weight": "300 gr"},
    {"week": "21", "height": "26 cm", "weight": "360 gr"},
    {"week": "22", "height": "27 cm", "weight": "430 gr"},
    {"week": "23", "height": "28 cm", "weight": "500 gr"},
    {"week": "24", "height": "30 cm", "weight": "600 gr"},
    {"week": "25", "height": "33 cm", "weight": "700 gr"},
    {"week": "26", "height": "35 cm", "weight": "800 gr"},
    {"week": "27", "height": "37 cm", "weight": "900 gr"},
    {"week": "28", "height": "38 cm", "weight": "1.0 kg"},
    {"week": "29", "height": "39 cm", "weight": "1.15 kg"},
    {"week": "30", "height": "40 cm", "weight": "1.3 kg"},
    {"week": "31", "height": "41 cm", "weight": "1.5 kg"},
    {"week": "32", "height": "42 cm", "weight": "1.7 kg"},
    {"week": "33", "height": "43 cm", "weight": "1.9 kg"},
    {"week": "34", "height": "44 cm", "weight": "2.1 kg"},
    {"week": "35", "height": "45 cm", "weight": "2.3 kg"},
    {"week": "36", "height": "46 cm", "weight": "2.5 kg"},
    {"week": "37", "height": "47 cm", "weight": "2.8 kg"},
    {"week": "38", "height": "48 cm", "weight": "3.0 kg"},
    {"week": "39", "height": "49 cm", "weight": "3.2 kg"},
    {"week": "40", "height": "50 cm", "weight": "3.4 kg"},
  ];

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    Map<String, String> currentBabyData =
        babyData[(_selectedPregnancyNumber < babyData.length)
            ? _selectedPregnancyNumber
            : babyData.length - 1];

    return Scaffold(
      body: Stack(
        children: [
          CustomPaint(painter: CirclePainter(), child: Container()),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
              child: Container(color: Colors.white.withOpacity(0.1)),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 30),
            child: Column(
              children: [
                Container(
                  width: size.width,
                  height: 374,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC3B4).withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${_selectedPregnancyNumber + 4}. Hafta",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              getTrimester(_selectedPregnancyNumber + 4),
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const Spacer(),
                            AnimatedBuilder(
                              animation: _animationController,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(0, _animation.value),
                                  child: child,
                                );
                              },
                              child: Align(
                                alignment: Alignment(0, 0),
                                child: Container(
                                  width: 150,
                                  height: 190,
                                  child: Image.asset(
                                    'assets/imag/bebek.png',
                                    width: size.width * 0.4,
                                    height: size.height * 0.2,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Icon(Iconsax.ruler, color: Colors.black),
                                    SizedBox(width: 8),
                                    Text(
                                      "\nBoy\n${currentBabyData["height"]}",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(width: 10),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text("|", style: TextStyle(fontSize: 30)),
                                  ],
                                ),
                                SizedBox(width: 10),
                                Row(
                                  children: [
                                    Icon(Iconsax.weight, color: Colors.black),
                                    SizedBox(width: 8),
                                    Text(
                                      "\nAğırlık\n${currentBabyData["weight"]}",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Sağdaki ListWheelScrollView ve Çember
                      Container(
                        width: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                        child: ListWheelScrollView.useDelegate(
                          itemExtent: 40,
                          perspective: 0.005,
                          diameterRatio: 2,
                          physics: const FixedExtentScrollPhysics(),
                          controller: _scrollController,
                          onSelectedItemChanged: (index) {
                            setState(() {
                              _selectedPregnancyNumber =
                                  index; // VERİ: 0–36 arası tutulur
                            });
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 37, // 4–40 arasında 37 adet değer
                            builder: (context, index) {
                              int displayValue =
                                  index + 4; // GÖRÜNTÜ: 4’ten başlar
                              return Center(
                                child: Text(
                                  "$displayValue",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Poppins',
                                    color: (_selectedPregnancyNumber == index)
                                        ? Colors.black
                                        : Colors.black54,
                                    fontWeight:
                                        (_selectedPregnancyNumber == index)
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10),
                Container(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "${_selectedPregnancyNumber + 4}. Hafta Ayrıntıları",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 120,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: _buildInfoCard(
                          "Senin Gelişimin",
                          "Bu hafta neler oluyor?",
                          "assets/imag/senin_gelisimin.png",
                        ),
                      ),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: () {},

                        child: _buildInfoCard(
                          "Bebeğin Gelişimi",
                          "Bu hafta neler oluyor?",
                          "assets/imag/bebek.png",
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
FutureBuilder<QuerySnapshot>(
  future: FirebaseFirestore.instance.collection('meet').get(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return SizedBox();
    }

    String currentUid = FirebaseAuth.instance.currentUser!.uid;
    DateTime now = DateTime.now();

    var userMeetDocs = snapshot.data!.docs.where((doc) {
      List users = doc['users'] ?? [];
      Timestamp? meetTimestamp = doc['date'];
      if (meetTimestamp == null) return false;
      DateTime meetDate = meetTimestamp.toDate();

      return users.contains(currentUid) &&
          meetDate.isBefore(now.add(const Duration(days: 1)));
    }).toList();

    if (userMeetDocs.isEmpty) {
      return SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Online Eğitimler",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                "Tümü",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: userMeetDocs.length,
            separatorBuilder: (context, index) => SizedBox(width: 10),
            itemBuilder: (context, index) {
              final data = userMeetDocs[index].data() as Map<String, dynamic>;
              String title = data['title'] ?? 'Eğitim Başlığı';
              String imageAsset = data['imageUrl'] ?? 'assets/meet.jpg';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 150,
                      height: 80,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(imageAsset),
                          fit: BoxFit.cover,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  SizedBox(height: 5),
                  SizedBox(
                    width: 150,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: 10),
      ],
    );
  },
),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Eğitimler",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EgitimlerPage(), // Eğitim 3 için sayfa yönlendirme
                          ),
                        );
                      },
                      child: Text(
                        "Tümü",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  child: Container(
                    height: 150, // Daha fazla alan sağladık
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 27,
                      itemBuilder: (context, index) {
                        List<String> egitimTitles = [
                          'Gebe Okulunun Amacı ve Hedefi',
                          'Antenetal Takip ve Önemi',
                          'Gebelik Fizyolojisi Ve Evreleri',
                          'Gebelikte Fizyolojik Değişiklikler',
                          'Gebelikte Tarama Testleri',
                          'Hastaneye Başvurulması Gereken Durum Belirtileri',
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

                        String image = '';
                        switch (index) {
                          case 0:
                            image = 'assets/egitimler/1.png';
                            break;
                          case 1:
                            image = 'assets/egitimler/2.png';
                            break;
                          case 2:
                            image = 'assets/egitimler/3.png';
                            break;
                          case 3:
                            image = 'assets/egitimler/4.png';
                            break;
                          case 4:
                            image = 'assets/egitimler/5.png';
                            break;
                          case 5:
                            image = 'assets/egitimler/6.png';
                            break;
                          case 6:
                            image = 'assets/egitimler/7.png';
                            break;
                          case 7:
                            image = 'assets/egitimler/8.png';
                            break;
                          case 8:
                            image = 'assets/egitimler/9.png';
                            break;
                          case 9:
                            image = 'assets/egitimler/10.png';
                            break;
                          case 10:
                            image = 'assets/egitimler/11.png';
                            break;
                          case 11:
                            image = 'assets/egitimler/12.png';
                            break;
                          case 12:
                            image = 'assets/egitimler/13.png';
                            break;
                          case 13:
                            image = 'assets/egitimler/14.png';
                            break;
                          case 14:
                            image = 'assets/egitimler/15.png';
                            break;
                          case 15:
                            image = 'assets/egitimler/16.png';
                            break;
                          case 16:
                            image = 'assets/egitimler/17.png';
                            break;
                          case 17:
                            image = 'assets/egitimler/18.png';
                            break;
                          case 18:
                            image = 'assets/egitimler/19.png';
                            break;
                          case 19:
                            image = 'assets/egitimler/20.png';
                            break;
                          case 20:
                            image = 'assets/egitimler/21.png';
                            break;
                          case 21:
                            image = 'assets/egitimler/22.png';
                            break;
                          case 22:
                            image = 'assets/egitimler/23.png';
                            break;
                          case 23:
                            image = 'assets/egitimler/24.png';
                            break;
                          case 24:
                            image = 'assets/egitimler/25.png';
                            break;
                          case 25:
                            image = 'assets/egitimler/26.png';
                            break;
                          case 26:
                            image = 'assets/egitimler/27.png';
                            break;
                          default:
                            image =
                                'assets/egitimler/1.png'; // Varsayılan resim
                            break;
                        }

                        String title = egitimTitles[index];
                        if (index == 0) {
                          title = egitimTitles[0]; // 1. başlık
                        } else if (index == 1) {
                          title = egitimTitles[1]; // 2. başlık
                        } else if (index == 2) {
                          title = egitimTitles[2]; // 3. başlık
                        } else if (index == 3) {
                          title = egitimTitles[3]; // 4. başlık
                        } else if (index == 4) {
                          title = egitimTitles[4]; // 5. başlık
                        } else if (index == 5) {
                          title = egitimTitles[5]; // 6. başlık
                        } else if (index == 6) {
                          title = egitimTitles[6]; // 7. başlık
                        } else if (index == 7) {
                          title = egitimTitles[7]; // 8. başlık
                        } else if (index == 8) {
                          title = egitimTitles[8]; // 9. başlık
                        } else if (index == 9) {
                          title = egitimTitles[9]; // 10. başlık
                        } else if (index == 10) {
                          title = egitimTitles[10]; // 11. başlık
                        } else if (index == 11) {
                          title = egitimTitles[11]; // 12. başlık
                        } else if (index == 12) {
                          title = egitimTitles[12]; // 13. başlık
                        } else if (index == 13) {
                          title = egitimTitles[13]; // 14. başlık
                        } else if (index == 14) {
                          title = egitimTitles[14]; // 15. başlık
                        } else if (index == 15) {
                          title = egitimTitles[15]; // 16. başlık
                        } else if (index == 16) {
                          title = egitimTitles[16]; // 17. başlık
                        } else if (index == 17) {
                          title = egitimTitles[17]; // 18. başlık
                        } else if (index == 18) {
                          title = egitimTitles[18]; // 19. başlık
                        } else if (index == 19) {
                          title = egitimTitles[19]; // 20. başlık
                        } else if (index == 20) {
                          title = egitimTitles[20]; // 21. başlık
                        } else if (index == 21) {
                          title = egitimTitles[21]; // 22. başlık
                        } else if (index == 22) {
                          title = egitimTitles[22]; // 23. başlık
                        } else if (index == 23) {
                          title = egitimTitles[23]; // 24. başlık
                        } else if (index == 24) {
                          title = egitimTitles[24]; // 25. başlık
                        } else if (index == 25) {
                          title = egitimTitles[25]; // 26. başlık
                        } else {
                          title = egitimTitles[26]; // 27. başlık
                        }
                        return Padding(
                          padding: const EdgeInsets.only(right: 10.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (index == 0) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim1(),
                                      ),
                                    );
                                  } else if (index == 1) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim2(),
                                      ),
                                    );
                                  } else if (index == 2) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim3(),
                                      ),
                                    );
                                  } else if (index == 3) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim4(),
                                      ),
                                    );
                                  } else if (index == 4) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim5(),
                                      ),
                                    );
                                  } else if (index == 5) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim6(),
                                      ),
                                    );
                                  } else if (index == 6) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim7(),
                                      ),
                                    );
                                  } else if (index == 7) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim8(),
                                      ),
                                    );
                                  } else if (index == 8) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim9(),
                                      ),
                                    );
                                  } else if (index == 9) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim10(),
                                      ),
                                    );
                                  } else if (index == 10) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim11(),
                                      ),
                                    );
                                  } else if (index == 11) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim12(),
                                      ),
                                    );
                                  } else if (index == 12) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim13(),
                                      ),
                                    );
                                  } else if (index == 13) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim14(),
                                      ),
                                    );
                                  } else if (index == 14) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim15(),
                                      ),
                                    );
                                  } else if (index == 15) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim16(),
                                      ),
                                    );
                                  } else if (index == 16) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim17(),
                                      ),
                                    );
                                  } else if (index == 17) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim18(),
                                      ),
                                    );
                                  } else if (index == 18) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim19(),
                                      ),
                                    );
                                  } else if (index == 19) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim20(),
                                      ),
                                    );
                                  } else if (index == 20) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim21(),
                                      ),
                                    );
                                  } else if (index == 21) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim22(),
                                      ),
                                    );
                                  } else if (index == 22) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim23(),
                                      ),
                                    );
                                  } else if (index == 23) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim24(),
                                      ),
                                    );
                                  } else if (index == 24) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim25(),
                                      ),
                                    );
                                  } else if (index == 25) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim26(),
                                      ),
                                    );
                                  } else if (index == 26) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Egitim27(),
                                      ),
                                    );
                                  }
                                  // Diğer index'leri aynı şekilde ekleyebilirsin
                                },
                                child: Container(
                                  width: 150,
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
                              ),
                              SizedBox(height: 5),
                              Container(
                                width: 170,
                                child: Text(
                                  title,
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String subtitle, String imagePath) {
    return Container(
      width: 295,
      height: 100,
      decoration: BoxDecoration(
        color: Color(0x2671D3CB), // %15 opaklıkta mavi (0x26 = %15)
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Image.asset(imagePath, width: 60, height: 100, fit: BoxFit.cover),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontFamily: 'Poppins',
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
    final paint1 = Paint()..color = Color(0xFFD3A0FF);
    final paint2 = Paint()..color = Color(0xFFFFDFB7);
    final paint3 = Paint()..color = Color(0xFFF9D0F6);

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
