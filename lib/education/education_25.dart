import 'package:flutter/material.dart';
import 'package:gebet/main.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'dart:ui';

void main() => runApp(Egitim25());

class Egitim25 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: YouTubePlayerScreen(),
    );
  }
}

class YouTubePlayerScreen extends StatefulWidget {
  @override
  _YouTubePlayerScreenState createState() => _YouTubePlayerScreenState();
}

class _YouTubePlayerScreenState extends State<YouTubePlayerScreen> {
  late YoutubePlayerController _controller;
  bool _isFullScreen = false;

  @override
  void initState() {
    super.initState();
    // YouTube Video ID from the URL
    const videoId = '2awelpKrFpY';
    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    )..addListener(() {
        // Dinleyici ile tam ekran durumunu takip edin
        if (_controller.value.isFullScreen != _isFullScreen) {
          setState(() {
            _isFullScreen = _controller.value.isFullScreen;
          });
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isFullScreen
          ? null // Tam ekran modundayken AppBar'ı gizle
          : AppBar(
              title: Text('Eğitim 25'),
              leading: SafeArea(
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Main(),
                    ),
                  ), // Geri gitme işlevi
                ),
              ),
            ),
      body: Stack(
        children: [
          // Arka plan daireleri
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: CirclePainter(),
          ),

          // Blur efekti
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
              child: Container(color: Colors.transparent),
            ),
          ),

          // YouTube ve metin içeriği
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isFullScreen
                ? YoutubePlayer(
                    key: const ValueKey('fullscreen'),
                    controller: _controller,
                    showVideoProgressIndicator: true,
                    progressColors: const ProgressBarColors(
                      playedColor: Colors.red,
                      handleColor: Colors.redAccent,
                    ),
                  )
                : Column(
                    key: const ValueKey('normal'),
                    children: [
                      YoutubePlayer(
                        controller: _controller,
                        showVideoProgressIndicator: true,
                        progressColors: const ProgressBarColors(
                          playedColor: Colors.red,
                          handleColor: Colors.redAccent,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'Ikınma Teknikleri, Masaj ve Nefes Teknikleri',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// Arka plan çizen sınıf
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
