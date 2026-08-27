import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class ForumShowPage extends StatefulWidget {
  final String postId;
  final Map<String, dynamic> data;

  const ForumShowPage({Key? key, required this.postId, required this.data})
    : super(key: key);

  @override
  State<ForumShowPage> createState() => _ForumShowPageState();
}

class _ForumShowPageState extends State<ForumShowPage> {
  Future<void> _deletePostAndReplies() async {
    final repliesRef = FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc(widget.postId)
        .collection('replies');

    final replies = await repliesRef.get();
    for (var doc in replies.docs) {
      await doc.reference.delete();
    }

    await FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc(widget.postId)
        .delete();

    Navigator.pop(context);
  }

  Future<void> _togglePostLike() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final postRef = FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc(widget.postId);

    setState(() {
      final likes = (widget.data['likes'] ?? []) as List;

      if (likes.contains(userId)) {
        likes.remove(userId);
        postRef.update({
          'likes': FieldValue.arrayRemove([userId]),
        });
      } else {
        likes.add(userId);
        postRef.update({
          'likes': FieldValue.arrayUnion([userId]),
        });
      }

      widget.data['likes'] = likes;
    });
  }

  Widget _buildReplies() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pregnancy_forum')
          .doc(widget.postId)
          .collection('replies')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final replies = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: replies.length,
          itemBuilder: (context, index) {
            final reply = replies[index];
            final data = reply.data() as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['text'] ?? ''),
                  const SizedBox(height: 5),
                  Text(
                    DateFormat(
                      'dd MMM yyyy, HH:mm',
                    ).format(data['createdAt'].toDate()),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final data = widget.data;
    final postLikes = (data['likes'] ?? []) as List;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Forum Detayı"),
        actions: [
          if (currentUserId == data['userId'])
            IconButton(
              icon: const Icon(Iconsax.trash, color: Colors.redAccent),
              onPressed: () async {
                final shouldDelete = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Gönderi Silinsin mi?'),
                    content: const Text(
                      'Bu gönderiyi ve yanıtlarını silmek istiyor musunuz?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('İptal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Sil',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                );

                if (shouldDelete == true) {
                  await _deletePostAndReplies();
                }
              },
            ),
        ],
      ),
      body: Stack(
        children: [
          // Arka plan daireleri ve blur
          CustomPaint(size: Size.infinite, painter: CirclePainter()),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
            child: Container(color: Colors.transparent),
          ),
          // Ana içerik
          SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: // Ana içerik kısmındaki Column'u güncelle
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      data['title'],
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 18,
      ),
    ),
    const SizedBox(height: 10),
    Text(data['content']),
    const SizedBox(height: 10),

    // 🔹 Görsel varsa göster ve tıklanınca büyüt
    if (data['imageUrl'] != null && data['imageUrl'] != "")
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.all(10),
                child: Center(
                  child: Image.network(
                    data['imageUrl'],
                    width: MediaQuery.of(context).size.width * 0.9,
                    height: MediaQuery.of(context).size.height * 0.8,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: MediaQuery.of(context).size.height * 0.8,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.broken_image, size: 50),
                      ),
                    ),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        height: MediaQuery.of(context).size.height * 0.8,
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              data['imageUrl'],
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 180,
                color: Colors.grey[300],
                child: const Center(
                  child: Icon(Icons.broken_image, size: 50),
                ),
              ),
            ),
          ),
        ),
      ),

    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormat(
            'dd MMM yyyy, HH:mm',
          ).format(data['createdAt'].toDate()),
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(
                postLikes.contains(currentUserId)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: postLikes.contains(currentUserId)
                    ? Colors.pink
                    : Colors.grey,
              ),
              onPressed: _togglePostLike,
            ),
            Text('${postLikes.length}'),
          ],
        ),
      ],
    ),
    const SizedBox(height: 10),
    _buildReplies(),
  ],
)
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
