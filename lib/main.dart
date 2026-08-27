import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gebet/acil.dart';
import 'package:gebet/ebe.dart';
import 'package:gebet/education/egitimler.dart';
import 'package:gebet/home.dart';
import 'package:gebet/notification.dart';
import 'package:gebet/users_page/details.dart';
import 'package:gebet/users_page/detay.dart';
import 'package:gebet/users_page/login.dart';
import 'package:gebet/calender.dart';
import 'package:gebet/forum.dart';
import 'package:gebet/users_page/profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') {
      rethrow;
    }
    // Zaten native tarafta initialize olmuş, sorun değil, devam ediyoruz.
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasData) {
          return const Main();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}

class Main extends StatefulWidget {
  const Main({super.key});

  @override
  State<Main> createState() => _MainState();
}

class _MainState extends State<Main> {
  Map<String, dynamic>? userData;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<Widget> _sayfalar = [
    HomeScreen(),
    SchedulePage(),
    EbePage(),
    PregnancyForumPage(),
    AcilPage(),
  ];

  int _selectedIndex = 0;
  String usersname = "";
  String list = "";
  String? profileUrl; // Firebase Storage'dan profil fotoğrafı URL'si

  @override
  void initState() {
    super.initState();
    _showFeelingDialogIfNeeded();
    _loadUserData();
    _getUserName().then(
      (_) => _control().then(
        (_) =>
            _checkPregnancyStatus().then((_) => _updatePregnancyWeekIfNeeded()),
      ),
    );
  }

  Future<void> _showFeelingDialogIfNeeded() async {
    if (userData != null && (userData!['pregnancyWeek'] ?? 0) >= 24) {
      await Future.delayed(Duration(milliseconds: 500));

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text("Anne, beni hissettin mi?"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/image/baby.png', width: 100, height: 100),
              const SizedBox(height: 16),
              const Text(
                "Evet dedikçe beni hissettiğini bana söylemiş oluyorsun",
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                User? user = _auth.currentUser;
                if (user != null) {
                  DocumentReference docRef = _firestore
                      .collection('patients')
                      .doc(user.uid);

                  await _firestore.runTransaction((transaction) async {
                    DocumentSnapshot snapshot = await transaction.get(docRef);

                    int currentFeel = 0;
                    if (snapshot.exists && snapshot.data() != null) {
                      currentFeel = (snapshot.get('feel') ?? 0) as int;
                    } else {
                      // Belge yoksa oluştur
                      transaction.set(docRef, {'feel': 0});
                    }

                    transaction.update(docRef, {'feel': currentFeel + 1});
                  });
                }

                Navigator.of(context).pop();
              },
              child: const Text("Evet"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Hayır"),
            ),
          ],
        ),
      );
    }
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
      userDataMap['photoUrl'] = data?['photoUrl'];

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

      // Kullanıcı verisi yüklendikten sonra dialogu göster
      _showFeelingDialogIfNeeded();
    } catch (e) {
      debugPrint('Veri yüklenirken hata oluştu: $e');
    }
  }

  Future<void> _getUserName() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await _firestore
          .collection('patients')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        if (mounted) {
          setState(() {
            usersname = userDoc['name'];
          });
        }
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DetailsPage()),
          (Route<dynamic> route) => false, // Tüm önceki sayfaları siler
        );
      }
    }
  }

  Future<void> _control() async {
    User? user = _auth.currentUser;

    if (user != null) {
      DocumentSnapshot userDoc = await _firestore
          .collection('patients')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      if (userDoc.exists) {
        var data = userDoc.data() as Map<String, dynamic>;

        // detay > hamilelik > Boy kontrolü
        final boy = data['details']?['personalDetails']?['height'];

        if (boy != null) {
          setState(() {
            list = boy;
          });
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const DetailsPage()),
            (Route<dynamic> route) => false,
          );
        }
      }
    }
  }

  Future<void> _checkPregnancyStatus() async {
    User? user = _auth.currentUser;

    if (user != null) {
      DocumentSnapshot userDoc = await _firestore
          .collection('patients')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      if (userDoc.exists) {
        var data = userDoc.data() as Map<String, dynamic>;

        // 1. Hamilelik ve bebek kilosu kontrolü
        final hamilelikMap = data['details']?['personalDetails'];
        final eskiHamilelikMap = data['details']?['pastPregnancy'];

        final int? kacinciHamilelik = hamilelikMap != null
            ? (hamilelikMap['pregnancyOrder'] is int
                  ? hamilelikMap['pregnancyOrder']
                  : int.tryParse(hamilelikMap['pregnancyOrder'].toString()))
            : null;

        final bebeginKilosu = eskiHamilelikMap != null
            ? eskiHamilelikMap['babyWeight']
            : null;

        if (kacinciHamilelik != null &&
            kacinciHamilelik > 1 &&
            (bebeginKilosu == null || bebeginKilosu.toString().isEmpty)) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const OBS()),
            (Route<dynamic> route) => false,
          );
          return;
        }
      }
    }
  }

  Future<void> _updatePregnancyWeekIfNeeded() async {
    User? user = _auth.currentUser;

    if (user != null) {
      DocumentReference docRef = _firestore
          .collection('patients')
          .doc(user.uid);
      DocumentSnapshot snapshot = await docRef.get();

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        final personalDetails = data['details']?['personalDetails'];

        if (personalDetails != null &&
            personalDetails['firstEntryDate'] != null &&
            personalDetails['pregnancyWeek'] != null) {
          Timestamp firstEntryTimestamp = personalDetails['firstEntryDate'];
          DateTime firstEntryDate = firstEntryTimestamp.toDate();
          DateTime now = DateTime.now();

          int difference = now.difference(firstEntryDate).inDays;

          if (difference >= 7) {
            int currentWeek = personalDetails['pregnancyWeek'];
            int updatedWeek = currentWeek + 1;

            await docRef.update({
              'details.personalDetails.pregnancyWeek': updatedWeek,
              'details.personalDetails.firstEntryDate': Timestamp.fromDate(now),
            });

            print(
              'Haftalık güncelleme yapıldı: $updatedWeek. Kullanıcı: ${user.uid}',
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64), // 56 + 8
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Profil Resmi ve Kullanıcı Adı
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfilePage()),
                    );
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        child: ClipOval(
                          child:
                              userData != null && userData!['photoUrl'] != null
                              ? Image.network(
                                  userData!['photoUrl'],
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    // Network image yüklenemezse fallback asset
                                    return Image.asset(
                                      'assets/imag/users.jpeg',
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,
                                    );
                                  },
                                )
                              : Image.asset(
                                  'assets/imag/users.jpeg',
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'Merhaba ',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                                TextSpan(
                                  text: usersname,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            "Tekrar Hoşgeldin",
                            style: TextStyle(color: Colors.black, fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Bildirim Butonu
              IconButton(
                icon: const Icon(
                  Iconsax.notification,
                  size: 33,
                  color: Colors.black,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: ClipOval(
                    child: userData != null && userData!['photoUrl'] != null
                        ? Image.network(
                            userData!['photoUrl'],
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              // Network image yüklenemezse fallback asset
                              return Image.asset(
                                'assets/imag/users.jpeg',
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                              );
                            },
                          )
                        : Image.asset(
                            'assets/imag/users.jpeg',
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  usersname.isNotEmpty ? usersname : 'Kullanıcı',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            ListTile(
              leading: Icon(Iconsax.danger),
              title: Text('Risk Tespiti'),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Iconsax.message_question),
              title: Text('Sıkça Sorulan Sorular'),
              onTap: null,
            ),
            ListTile(
              leading: Icon(Iconsax.user),
              title: Text('Uzman Görüşleri'),
              onTap: () {},
            ),

            ListTile(
              leading: Icon(Iconsax.book),
              title: Text('Eğitimler'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => EgitimlerPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Iconsax.video),
              title: Text('Online Eğitimler'),
              onTap: () {},
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.blue.shade300, Colors.purple.shade700],
          ),
        ),
        child: _sayfalar[_selectedIndex],
      ),
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
          child: Theme(
            // <--- Buraya eklendi
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              splashFactory: NoSplash.splashFactory,
            ),
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
                currentIndex: _selectedIndex,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                selectedItemColor: Colors.black,
                unselectedItemColor: Colors.black,
                onTap: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                items: [
                  BottomNavigationBarItem(
                    icon: Icon(Iconsax.home, size: 26, color: Colors.black),
                    label: 'Anasayfa',
                    activeIcon: Icon(
                      Iconsax.home,
                      size: 26,
                      color: Colors.purple,
                    ),
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(
                      Iconsax.calendar_1, // Bu outlined (çizgili) versiyon
                      size: 26,
                      color: Colors.black,
                    ),
                    label: 'Takvim',
                    activeIcon: Icon(
                      Iconsax.calendar_1, // Bu dolu (bold) versiyon olabilir
                      size: 26,
                      color: Colors.purple,
                    ),
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Iconsax.user, size: 32, color: Colors.black),
                    label: 'Ebem',
                    activeIcon: Icon(
                      Iconsax.user,
                      size: 32,
                      color: Colors.purple,
                    ),
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Iconsax.message, size: 26, color: Colors.black),
                    label: 'Forum',
                    activeIcon: Icon(
                      Iconsax.message,
                      size: 26,
                      color: Colors.purple,
                    ),
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(
                      Iconsax.warning_2,
                      size: 26,
                      color: Colors.black,
                    ),
                    label: 'Acil',
                    activeIcon: Icon(
                      Iconsax.warning_2,
                      size: 26,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
