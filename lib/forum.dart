import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gebet/forum_sorular.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class PregnancyForumPage extends StatefulWidget {
  @override
  State<PregnancyForumPage> createState() => _PregnancyForumPageState();
}

class _PregnancyForumPageState extends State<PregnancyForumPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final Map<String, bool> _showReplies = {};

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Widget _buildReplyItem(
    BuildContext context,
    Map reply,
    String replyUser,
    String postId,
    String replyId,
    List replyLikes,
    bool isOwner,
  ) {
    return GestureDetector(
      onLongPress: () async {
        if (isOwner) {
          final shouldDelete = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Yorumu Sil"),
              content: const Text(
                "Bu yorumu silmek istediğinizden emin misiniz?",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("İptal"),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(
                    "Sil",
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          );

          if (shouldDelete == true) {
            await _deletePostAndReplies(postId); // ✅ Sadece postId gönderiyoruz
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    replyUser,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          replyLikes.contains(
                                FirebaseAuth.instance.currentUser?.uid,
                              )
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color:
                              replyLikes.contains(
                                FirebaseAuth.instance.currentUser?.uid,
                              )
                              ? Colors.pink
                              : Colors.grey,
                        ),
                        onPressed: () =>
                            _toggleReplyLike(postId, replyId, replyLikes),
                        iconSize: 20,
                      ),
                      Text('${replyLikes.length}'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(reply['text'] ?? ''),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addReply(String postId, String replyText) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null && replyText.trim().isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('pregnancy_forum')
          .doc(postId)
          .collection('replies')
          .add({
            'userId': uid,
            'text': replyText.trim(),
            'likes': [],
            'createdAt': Timestamp.now(),
          });
    }
  }

  Future<void> _deletePostAndReplies(String postId) async {
    final repliesRef = FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc(postId)
        .collection('replies');

    final repliesSnapshot = await repliesRef.get();

    // Yorumları tek tek sil
    for (var doc in repliesSnapshot.docs) {
      await doc.reference.delete();
    }

    // Gönderiyi sil
    await FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc(postId)
        .delete();
  }

  Future<void> _togglePostLike(String postId, List likes) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final postRef = FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc(postId);
    final update = likes.contains(uid)
        ? FieldValue.arrayRemove([uid])
        : FieldValue.arrayUnion([uid]);
    await postRef.update({'likes': update});
  }

  Future<void> _toggleReplyLike(
    String postId,
    String replyId,
    List likes,
  ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final replyRef = FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc(postId)
        .collection('replies')
        .doc(replyId);

    final update = likes.contains(uid)
        ? FieldValue.arrayRemove([uid])
        : FieldValue.arrayUnion([uid]);
    await replyRef.update({'likes': update});
  }

  void _showAddPostDialog() {
    File? pickedImage;
    final _formKey = GlobalKey<FormState>();
    String title = "";
    String content = "";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Yeni Gönderi",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Başlık alanı
                    TextFormField(
                      decoration: InputDecoration(
                        hintText: 'Başlık',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (val) => title = val,
                      validator: (val) =>
                          val == null || val.isEmpty ? "Başlık giriniz" : null,
                    ),
                    const SizedBox(height: 10),

                    // İçerik alanı
                    TextFormField(
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Ne paylaşmak istersiniz?',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (val) => content = val,
                      validator: (val) =>
                          val == null || val.isEmpty ? "İçerik giriniz" : null,
                    ),
                    const SizedBox(height: 15),

                    // Resim ekle butonu
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final picked = await picker.pickImage(
                              source: ImageSource.gallery,
                            );
                            if (picked != null) {
                              setState(() {
                                pickedImage = File(picked.path);
                              });
                            }
                          },
                          icon: const Icon(
                            Iconsax.gallery,
                            color: Colors.black,
                          ),
                          label: const Text(
                            "Resim Ekle",
                            style: TextStyle(color: Colors.black),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[200],
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (pickedImage != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              pickedImage!,
                              height: 50,
                              width: 50,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Kaydet butonu
                    ElevatedButton(
                      onPressed: () async {
                        final formState = _formKey.currentState;
                        if (formState != null && formState.validate()) {
                          await _addPostWithImage(title, content, pickedImage);
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        minimumSize: const Size(double.infinity, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Gönder",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// 🔹 Görselli post ekleme işlemi
  Future<void> _addPostWithImage(
    String title,
    String content,
    File? pickedImage,
  ) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || title.isEmpty || content.isEmpty) return;

    // Aynı başlık + içerik kontrolü
    final querySnapshot = await FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .where('title', isEqualTo: title)
        .get();

    for (var doc in querySnapshot.docs) {
      if (doc['content'] == content) {
        // Aynı içerik varsa uyarı
        return showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Dikkat"),
            content: const Text(
              "Bu soru zaten bulunmaktadır. Lütfen ona bakınız.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Tamam"),
              ),
            ],
          ),
        );
      }
    }

    // Resim yükleme
    String? imageUrl;
    if (pickedImage != null) {
      final ref = FirebaseStorage.instance.ref().child(
        "pregnancy_forum/${DateTime.now().millisecondsSinceEpoch}.jpg",
      );
      await ref.putFile(pickedImage);
      imageUrl = await ref.getDownloadURL();
    }

    // Firestore kaydı
    final docRef = FirebaseFirestore.instance
        .collection('pregnancy_forum')
        .doc();

    await docRef.set({
      'forumId': docRef.id,
      'title': title,
      'content': content,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.now(),
      'userId': uid,
      'likes': [],
    });
  }

  void _showReplyDialog(String postId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        // Controller buraya taşındı
        final TextEditingController _replyController = TextEditingController();

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _replyController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Yanıtınızı yazın...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () async {
                      if (_replyController.text.trim().isNotEmpty) {
                        await _addReply(postId, _replyController.text.trim());
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size(double.infinity, 45),
                    ),
                    child: const Text(
                      "Yanıtla",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPostItem(DocumentSnapshot post) {
    final data = post.data() as Map<String, dynamic>;
    final postId = post.id;
    final showReplies = _showReplies[postId] ?? false;
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final List postLikes = (data['likes'] ?? []) as List;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ForumShowPage(postId: postId, data: data),
          ),
        );
      },
      onLongPress: () async {
        if (currentUserId == data['userId']) {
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
            await _deletePostAndReplies(postId);
          }
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data['title'],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const Divider(),
              Text(data['content']),
              const SizedBox(height: 10),

              // 🔹 Burada görseli ekliyoruz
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
                              width:
                                  MediaQuery.of(context).size.width *
                                  0.9, // %90 genişlik
                              height:
                                  MediaQuery.of(context).size.height *
                                  0.8, // %80 yükseklik
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.8,
                                  color: Colors.grey[300],
                                  child: const Center(
                                    child: Icon(Icons.broken_image, size: 50),
                                  ),
                                );
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                          0.8,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                        ),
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
                    ).format((data['createdAt'] as Timestamp).toDate()),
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
                        onPressed: () => _togglePostLike(postId, postLikes),
                      ),
                      Text('${postLikes.length}'),
                      IconButton(
                        icon: const Icon(Icons.reply, color: Colors.blueGrey),
                        onPressed: () => _showReplyDialog(postId),
                      ),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('pregnancy_forum')
                            .doc(postId)
                            .collection('replies')
                            .orderBy('createdAt', descending: true)
                            .snapshots(),
                        builder: (context, replySnapshot) {
                          if (!replySnapshot.hasData)
                            return const SizedBox.shrink();
                          int count = replySnapshot.data!.docs.length;
                          return Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  showReplies
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: Colors.blueGrey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _showReplies[postId] = !showReplies;
                                  });
                                },
                              ),
                              Text('$count'),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              if (showReplies) _buildReplies(postId),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplies(String postId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pregnancy_forum')
          .doc(postId)
          .collection('replies')
          .orderBy('createdAt', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Henüz yanıt yok."));
        }

        final replies = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: replies.map((replyDoc) {
            final reply = replyDoc.data() as Map<String, dynamic>;
            final replyId = replyDoc.id;
            final isOwner =
                reply['userId'] == FirebaseAuth.instance.currentUser?.uid;
            final List replyLikes = (reply['likes'] ?? []) as List;

            // Burada artık FutureBuilder yok, direkt reply gösteriyoruz
            return _buildReplyItem(
              context,
              reply,
              reply['userId'], // kullanıcı adını direkt userId olarak gösterebilirsin
              postId,
              replyId,
              replyLikes,
              isOwner,
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: _showAddPostDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Stack(
        children: [
          // Arka plan: daire ve blur
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: CirclePainter(),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 125, sigmaY: 125),
            child: Container(color: Colors.transparent),
          ),
          // İçerik
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('pregnancy_forum')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final posts = snapshot.data!.docs;
              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: posts.length,
                itemBuilder: (context, index) => _buildPostItem(posts[index]),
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
