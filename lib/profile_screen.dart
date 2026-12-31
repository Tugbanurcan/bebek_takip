import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import 'fever_tracking_screen.dart';
import 'appointments_screen.dart';
import 'baby_dashboard_screen.dart';
import 'baby_list_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String babyId;
  final String babyName;
  final String birthDate;
  final String photoUrl;

  const ProfileScreen({
    super.key,
    required this.babyId,
    required this.babyName,
    required this.birthDate,
    required this.photoUrl,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 3; // Profil sayfası seçili

  // --- SAYFA GEÇİŞ FONKSİYONU ---
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Sayfa yönlendirme mantığı
    switch (index) {
      case 0:
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => BabyDashboardScreen(
              babyId: widget.babyId,
              babyName: widget.babyName,
              birthDate: widget.birthDate,
              photoUrl: widget.photoUrl,
            ),
          ),
              (route) => false,
        );

        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AppointmentsScreen(
              babyId: widget.babyId,
              babyName: widget.babyName,
              birthDate: widget.birthDate,
              photoUrl: widget.photoUrl,
            ),
          ),
        );

        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => FeverTrackingScreen(
              babyId: widget.babyId,
              babyName: widget.babyName,
              birthDate: widget.birthDate,
              photoUrl: widget.photoUrl,
            ),
          ),
        );

        break;
      case 3:

        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Container(
              height: 250,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildMainProfileCard(),
                  const SizedBox(height: 30),

                  // --- TIKLANABİLİR MENÜ BUTONLARI ---
                  _buildMenuOption(Icons.face_retouching_natural, "Bebeklerim", () {
                    print("Bebeklerim tıklandı");
                    Navigator.push(context, MaterialPageRoute(builder: (context) => BabyListScreen()));
                  }),
                  _buildMenuOption(Icons.calendar_month, "Randevular", () {
                    print("Randevular tıklandı");
                    Navigator.push(context, MaterialPageRoute(builder: (context) => AppointmentsScreen(babyId: widget.babyId,babyName:widget.babyName,birthDate:widget.birthDate,photoUrl:widget.photoUrl)));
                  }),


                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // --- DİNAMİK PROFİL KARTI ---
  Widget _buildMainProfileCard() {
    return Container(
      width: 280,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(FirebaseAuth.instance.currentUser?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.data() == null) {
            return const Text("Veri bulunamadı");
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;
          String name = userData['name'] ?? "Kullanıcı";
          String email = userData['email'] ?? "";

          String formattedDate = "Bilinmiyor";
          if (userData['createdAt'] != null) {
            Timestamp t = userData['createdAt'];
            formattedDate = DateFormat('dd.MM.yyyy').format(t.toDate());
          }

          return Column(
            children: [
              _buildAvatar(),
              const SizedBox(height: 15),
              Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(email, style: const TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Üyelik: $formattedDate",
                  style: const TextStyle(color: Color(0xFFFF8A9E), fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: Color(0xFFF3F4F6),
          child: Icon(Icons.person, size: 60, color: Colors.grey),
        ),
        GestureDetector(
          onTap: () {
            // Fotoğraf değiştirme fonksiyonu buraya
          },
          child: const CircleAvatar(
            radius: 15,
            backgroundColor: Color(0xFFFF8A9E),
            child: Icon(Icons.camera_alt, size: 14, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.settings, color: Color(0xFF2D3142)),
          Text("Profil", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _buildMenuOption(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFFF8A9E)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap, // Butona basıldığında çalışacak fonksiyon
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onItemTapped, // Tıklama olayını bağladık
      selectedItemColor: const Color(0xFFFF8A9E),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Ana Sayfa"),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Randevular"),
        BottomNavigationBarItem(icon: Icon(Icons.local_fire_department), label: "Ateş"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
      ],
    );
  }
}