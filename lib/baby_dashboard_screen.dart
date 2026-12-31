import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'baby_detail_screen.dart';
import 'milestone_screen.dart';
import 'vaccine_calendar_screen.dart';
import 'ai_chat_page.dart';

import 'appointments_screen.dart';
import 'fever_tracking_screen.dart';
import 'profile_screen.dart';

class BabyDashboardScreen extends StatefulWidget {
  final String babyId;
  final String babyName;
  final String photoUrl;
  final String birthDate;

  const BabyDashboardScreen({
    super.key,
    required this.babyId,
    required this.babyName,
    required this.photoUrl,
    required this.birthDate,
  });

  @override
  State<BabyDashboardScreen> createState() => _BabyDashboardScreenState();
}

class _BabyDashboardScreenState extends State<BabyDashboardScreen> {
  int _selectedIndex = 0;

  // --- HASSAS YAŞ HESAPLAMA ---
  String _calculateDashboardAge(String birthDateStr) {
    if (birthDateStr == "---" || birthDateStr.isEmpty) return "---";
    try {
      var parts = birthDateStr.split('.');
      var birthDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      var now = DateTime.now();

      int years = now.year - birthDate.year;
      int months = now.month - birthDate.month;
      int days = now.day - birthDate.day;

      if (days < 0) {
        months -= 1;
        days += DateTime(now.year, now.month, 0).day;
      }
      if (months < 0) {
        years -= 1;
        months += 12;
      }

      int totalMonths = (years * 12) + months;
      if (totalMonths == 0) {
        var diffDays = now.difference(birthDate).inDays;
        return "$diffDays Günlük";
      }
      return "$totalMonths Aylık";
    } catch (e) {
      return "--";
    }
  }

  // Alt menü tıklama yönetimi
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AppointmentsScreen(babyId: widget.babyId,babyName:widget.babyName,birthDate:widget.birthDate,photoUrl:widget.photoUrl))
      ).then((_) {

        setState(() => _selectedIndex = 0);
      });
    } else if (index == 2) {
      Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => FeverTrackingScreen(babyId: widget.babyId,babyName:widget.babyName,birthDate:widget.birthDate,photoUrl:widget.photoUrl))
      ).then((_) {

        setState(() => _selectedIndex = 0);
      });
      print("Ateş takip sayfasına yönlendiriliyor...");
    } else if (index == 3) {
      Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfileScreen(babyId: widget.babyId,babyName:widget.babyName,birthDate:widget.birthDate,photoUrl:widget.photoUrl))
      ).then((_) {

        setState(() => _selectedIndex = 0);
      });

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. ÜST KISIM (PROFİL) ---
              _buildHeader(),
              const SizedBox(height: 30),

              // --- 2. CANLI VERİ KARTLARI (KİLO & BOY) ---
              _buildHealthDataStream(),
              const SizedBox(height: 30),

              const Text(
                "Hızlı Erişim",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
              ),
              const SizedBox(height: 15),

              // --- 3. MENÜ KARTLARI (GRID) ---
              _buildMenuGrid(context),
            ],
          ),
        ),
      ),
      // --- 4. ALT MENÜ ---
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // --- WIDGET PARÇALARI ---

  Widget _buildHeader() {
    return Row(
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFF8A9E), width: 2),
              ),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                backgroundImage: widget.photoUrl.isNotEmpty ? NetworkImage(widget.photoUrl) : null,
                child: widget.photoUrl.isEmpty ? const Icon(Icons.person, color: Colors.grey) : null,
              ),
            ),
            const Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: Colors.white,
                child: Icon(Icons.check_circle, color: Colors.green, size: 18),
              ),
            )
          ],
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Merhaba, ${widget.babyName}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 12, color: Colors.green),
                  const SizedBox(width: 5),
                  Text(
                    _calculateDashboardAge(widget.birthDate),
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            )
          ],
        ),
       /*const Spacer(),
        _buildNotificationButton(), */
      ],
    );
  }

  /*Widget _buildNotificationButton() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]),
      child: IconButton(
        icon: const Icon(Icons.notifications_none, color: Colors.grey),
        onPressed: () {},
      ),
    );
  }*/

  Widget _buildHealthDataStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('babies')
          .doc(widget.babyId)
          .collection('healthRecords')
          .orderBy('date', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        String displayWeight = "---";
        String displayHeight = "---";

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          final docs = snapshot.data!.docs;
          for (var i = docs.length - 1; i >= 0; i--) {
            var data = docs[i].data() as Map<String, dynamic>;
            var w = data['weight']?.toString();
            if (w != null && w.isNotEmpty && w != "---") {
              displayWeight = w;
              break;
            }
          }
          for (var i = docs.length - 1; i >= 0; i--) {
            var data = docs[i].data() as Map<String, dynamic>;
            var h = data['height']?.toString();
            if (h != null && h.isNotEmpty && h != "---") {
              displayHeight = h;
              break;
            }
          }
        }

        return Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                title: "Kilo",
                value: displayWeight,
                unit: "kg",
                status: displayWeight != "---" ? "Güncel" : "Veri Yok",
                icon: Icons.monitor_weight_outlined,
                iconColor: Colors.green,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildInfoCard(
                title: "Boy",
                value: displayHeight,
                unit: "cm",
                status: displayHeight != "---" ? "Güncel" : "Veri Yok",
                icon: Icons.straighten,
                iconColor: Colors.blue,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.1,
      children: [
        _buildMenuCard(
          title: "Fiziksel\nAnaliz",
          icon: Icons.medical_services_outlined,
          color: const Color(0xFFFF8A9E),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BabyDetailScreen(babyId: widget.babyId, babyName: widget.babyName))),
        ),
        _buildMenuCard(
          title: "Aşı\nTakvimi",
          icon: Icons.vaccines_outlined,
          color: Colors.cyan,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VaccineCalendarScreen(babyId: widget.babyId, babyName: widget.babyName, birthDateString: widget.birthDate))),
        ),
        _buildMenuCard(
          title: "Dönüm\nNoktaları",
          icon: Icons.extension,
          color: Colors.orange,
          onTap: () {
            int ageMonths = 0;
            try {
              var parts = widget.birthDate.split('.');
              var birthDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
              var now = DateTime.now();
              ageMonths = (now.year - birthDate.year) * 12 + now.month - birthDate.month;
              if (now.day < birthDate.day) ageMonths--;
              if (ageMonths < 0) ageMonths = 0;
            } catch (e) { ageMonths = 0; }
            Navigator.push(context, MaterialPageRoute(builder: (context) => MilestoneScreen(babyId: widget.babyId, currentAgeMonths: ageMonths)));
          },
        ),
        _buildMenuCard(
          title: "AI Asistanına\nSor",
          icon: Icons.smart_toy_outlined,
          color: Colors.purpleAccent,
          isNew: true,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BabyHealthChat(babyId: widget.babyId, babyName: widget.babyName, birthDate: widget.birthDate))),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))]),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFFF8A9E),
        unselectedItemColor: Colors.grey.shade400,
        showUnselectedLabels: true,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Ana Sayfa"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Randevular"),
          BottomNavigationBarItem(icon: Icon(Icons.local_fire_department_outlined), label: "Ateş"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profil"),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String value, required String unit, required String status, required IconData icon, required Color iconColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color(0xFFFF8A9E).withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 5),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 15),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
            if (value != "---") Padding(padding: const EdgeInsets.only(bottom: 4, left: 4), child: Text(unit, style: const TextStyle(fontSize: 14, color: Colors.grey))),
          ]),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: status == "Veri Yok" ? Colors.grey.withOpacity(0.1) : iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(status, style: TextStyle(color: status == "Veri Yok" ? Colors.grey : iconColor, fontSize: 10, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildMenuCard({required String title, required IconData icon, required Color color, required VoidCallback onTap, bool isNew = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: const Color(0xFFFF8A9E).withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Stack(
          children: [
            Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 28)),
                const SizedBox(height: 12),
                Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF2D3142))),
              ]),
            ),
            if (isNew) Positioned(top: 10, right: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(10)), child: const Text("YENİ", style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
          ],
        ),
      ),
    );
  }
}