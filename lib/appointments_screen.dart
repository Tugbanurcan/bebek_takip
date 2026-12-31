import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'add_appointment_screen.dart';
import 'fever_tracking_screen.dart';
import 'baby_dashboard_screen.dart';
import 'profile_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  final String babyId;
  final String babyName;
  final String birthDate;
  final String photoUrl;

  const AppointmentsScreen({
    super.key,
    required this.babyId,
    required this.babyName,
    required this.birthDate,
    required this.photoUrl,
  });

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  int _selectedIndex = 1;

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    setState(() => _selectedIndex = index);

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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileScreen(
              babyId: widget.babyId,
              babyName: widget.babyName,
              birthDate: widget.birthDate,
              photoUrl: widget.photoUrl,
            ),
          ),
        );
        break;
    }
  }

  Future<void> _deleteAppointment(String docId) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Randevuyu Sil"),
        content: const Text("Bu randevuyu silmek istediğinize emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Vazgeç"),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('babies')
                  .doc(widget.babyId)
                  .collection('appointments')
                  .doc(docId)
                  .delete();
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Sil", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// 🔥 TARİH AYIRMA BURADA DÜZELTİLDİ 🔥
  DateTime parseDate(String dateStr) {
    return DateFormat("dd.MM.yyyy").parse(dateStr);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE0E6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.calendar_month, color: Color(0xFFFF8A9E)),
            ),
            const SizedBox(width: 12),
            const Text(
              "Randevular",
              style: TextStyle(
                color: Color(0xFF2D3142),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('babies')
            .doc(widget.babyId)
            .collection('appointments')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFFFF8A9E)));
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return _buildEmptyState();

          final now = DateTime.now();
          final todayApps = [];
          final futureApps = [];
          final pastApps = [];


          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final date = parseDate(data['date']);

            if (DateUtils.isSameDay(date, now)) {
              todayApps.add(doc);
            } else if (date.isAfter(now)) {
              futureApps.add(doc);
            } else {
              pastApps.add(doc);
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDynamicCalendarStrip(),
                const SizedBox(height: 30),

                if (todayApps.isNotEmpty) ...[
                  _buildSectionHeader("Bugün", "${todayApps.length} Randevu"),
                  const SizedBox(height: 15),
                  ...todayApps.map((doc) => _buildAppointmentCard(doc)),
                  const SizedBox(height: 30),
                ],

                if (futureApps.isNotEmpty) ...[
                  _buildSectionHeader("Gelecek Randevular", "${futureApps.length} Randevu"),
                  const SizedBox(height: 15),
                  ...futureApps.map((doc) => _buildAppointmentCard(doc)),
                  const SizedBox(height: 30),
                ],

                if (pastApps.isNotEmpty) ...[
                  _buildSectionHeader("Geçmiş Randevular", "${pastApps.length} Randevu"),
                  const SizedBox(height: 15),
                  ...pastApps.map((doc) => _buildAppointmentCard(doc)),
                ],
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF8A9E),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AddAppointmentScreen(babyId: widget.babyId)),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),

      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.calendar_today_outlined,
              size: 80, color: Color(0xFFFFE0E6)),
          SizedBox(height: 20),
          Text("Henüz randevu yok",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text("Yeni eklemek için + butonuna basın.",
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDynamicCalendarStrip() {
    DateTime now = DateTime.now();
    DateTime monday = now.subtract(Duration(days: now.weekday - 1));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          Text(
            DateFormat('MMMM yyyy', 'tr_TR').format(now),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              DateTime day = monday.add(Duration(days: index));
              bool isToday = DateUtils.isSameDay(day, now);

              return Column(
                children: [
                  Text(
                    DateFormat('E', 'tr_TR').format(day),
                    style: TextStyle(
                        color: isToday ? Colors.pink : Colors.grey,
                        fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor:
                    isToday ? const Color(0xFFFF8A9E) : Colors.transparent,
                    child: Text(
                      day.day.toString(),
                      style: TextStyle(
                          color: isToday ? Colors.white : Colors.black),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    IconData icon = Icons.medical_services_outlined;
    Color color = Colors.blue;

    if (data['type'] == 'vaccine') {
      icon = Icons.vaccines;
      color = const Color(0xFFFF8A9E);
    } else if (data['type'] == 'eye') {
      icon = Icons.visibility_outlined;
      color = Colors.purple;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['title'] ?? "",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(data['date'] ?? "",
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _deleteAppointment(doc.id),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String badge) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (badge.isNotEmpty)
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE0E6),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                  color: Color(0xFFFF8A9E),
                  fontSize: 11,
                  fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onItemTapped,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFFFF8A9E),
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Ana Sayfa"),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Randevular"),
        BottomNavigationBarItem(icon: Icon(Icons.local_fire_department_outlined), label: "Ateş"),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profil"),
      ],
    );
  }
}
