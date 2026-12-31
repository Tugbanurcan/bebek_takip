import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_baby_screen.dart';

import 'baby_dashboard_screen.dart';

class BabyListScreen extends StatelessWidget {
  const BabyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mevcut giriş yapmış kullanıcının ID'sini alıyoruz
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7), // Açık pembe arka plan
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF8A9E), // Tasarımdaki pembe tonu
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
            "Bebeklerim",
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
      ),
      // StreamBuilder ile 'babies' koleksiyonunu userId'ye göre filtreleyerek canlı dinliyoruz
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('babies')
            .where('userId', isEqualTo: currentUserId) // Güvenlik: Sadece kullanıcıya ait veriler
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Bir hata oluştu, lütfen internetinizi kontrol edin."));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF8A9E)));
          }

          // --- DURUM 1: LİSTE BOŞSA ---
          if (snapshot.data == null || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.child_friendly_outlined, size: 100, color: Colors.pink.withOpacity(0.1)),
                    const SizedBox(height: 20),
                    const Text(
                      "Henüz bir bebek kaydınız bulunmuyor.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black54),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Bebeğinizin bilgilerini + butonundan kaydetmeye başlayın.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),
            );
          }

          // --- DURUM 2: LİSTE DOLUYSA ---
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              // Her bir bebek dokümanını alıyoruz
              QueryDocumentSnapshot babyDoc = snapshot.data!.docs[index];

              return _buildBabyCard(babyDoc, context);
            },
          );
        },
      ),

      // Bebek Ekleme Sayfasına Yönlendiren Buton
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddBabyScreen())
          );
        },
        backgroundColor: const Color(0xFFFF8A9E),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  // Bebek Kartı Widget'ı (Hataların giderildiği güncel sürüm)
  Widget _buildBabyCard(QueryDocumentSnapshot baby, BuildContext context) {
    // Verileri güvenli bir şekilde çekiyoruz
    final String name = baby['name'] ?? "İsimsiz";
    final String date = baby['birthDate'] ?? "--.--.----";
    final String photoUrl = baby['photoUrl'] ?? "";

    return InkWell(
      onTap: () {
        // Tıklanan bebeğin ID'sini ve ismini detay sayfasına gönderiyoruz
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BabyDashboardScreen(
              babyId: baby.id,
              babyName: name,
              photoUrl: photoUrl,
              birthDate: date,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(25),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          children: [
            // Bebek Profil Resmi veya Varsayılan İkon
            CircleAvatar(
              radius: 30,
              backgroundColor: const Color(0xFFFDE7E7),
              backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child: photoUrl.isEmpty ? const Icon(Icons.person, color: Colors.grey) : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.cake, size: 14, color: Colors.redAccent),
                      const SizedBox(width: 5),
                      Text(
                          date,
                          style: const TextStyle(color: Colors.grey, fontSize: 13)
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)
          ],
        ),
      ),
    );
  }
}