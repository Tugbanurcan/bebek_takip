import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Tarih formatı için

// Dosya yollarını kendi projene göre kontrol et
import '../data/vaccine_data.dart';
import '../widgets/add_vaccine_modal.dart';

class VaccineCalendarScreen extends StatefulWidget {
  final String babyId;
  final String babyName;
  final String birthDateString;

  const VaccineCalendarScreen({
    Key? key,
    required this.babyId,
    required this.babyName,
    required this.birthDateString,
  }) : super(key: key);

  @override
  State<VaccineCalendarScreen> createState() => _VaccineCalendarScreenState();
}

class _VaccineCalendarScreenState extends State<VaccineCalendarScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _babyAgeInMonths = 0;

  @override
  void initState() {
    super.initState();
    _calculateAge();
  }

  // --- YAŞ HESAPLAMA ---
  void _calculateAge() {
    try {
      var parts = widget.birthDateString.split('.');
      var birthDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      var now = DateTime.now();
      int age = (now.year - birthDate.year) * 12 + (now.month - birthDate.month);
      if (now.day < birthDate.day) age--;
      setState(() => _babyAgeInMonths = age < 0 ? 0 : age);
    } catch (e) {
      print("Tarih hatası: $e");
    }
  }

  // --- AŞI DURUMUNU DEĞİŞTİRME (KAYDET/SİL) ---
  Future<void> _toggleVaccine(String vaccineName, bool isCompleted) async {
    final docRef = _firestore.collection('babies').doc(widget.babyId).collection('vaccinations').doc(vaccineName);
    if (isCompleted) {
      await docRef.set({
        'vaccineName': vaccineName,
        'completedDate': FieldValue.serverTimestamp(),
        'isCompleted': true
      });
    } else {
      await docRef.delete();
    }
  }

  // --- DÜZELTME BURADA: Sadece ID değil, TÜM VERİYİ çekiyoruz ---
  Stream<List<DocumentSnapshot>> _getAllVaccines() {
    return _firestore
        .collection('babies')
        .doc(widget.babyId)
        .collection('vaccinations')
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5), // Tatlı pembe arka plan
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Aşı Takvimi", style: TextStyle(color: Color(0xFF4A4A4A), fontWeight: FontWeight.bold)),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF4A4A4A)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: IconButton(icon: const Icon(Icons.calendar_today_outlined, size: 20, color: Colors.black87), onPressed: () {}),
          )
        ],
      ),
      body: StreamBuilder<List<DocumentSnapshot>>(
        stream: _getAllVaccines(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final allDocs = snapshot.data ?? [];

          // 1. Standart listedeki tikleri kontrol etmek için sadece ID'leri alıyoruz
          final completedVaccineIds = allDocs.map((doc) => doc.id).toList();

          // 2. ÖZEL AŞILARI BULMA MANTIĞI (EKLEMEN GEREKEN KISIM BU)
          // Standart listedeki tüm aşı isimlerini bir havuzda topla
          final standardVaccineNames = AsiTakvimiData.liste.expand((element) => element.asilar).toList();

          // Firebase'den gelen ama standart listede OLMAYANLARI ayıkla (Grip, Menenjit vs.)
          final customVaccines = allDocs.where((doc) => !standardVaccineNames.contains(doc.id)).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Başlık
              const Text("Bebeğinizin ayına göre önerilen aşılar", style: TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 15),

              // Yaş Bilgisi
              Container(
                width: 160,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, color: Color(0xFF80E0A7), size: 12),
                    const SizedBox(width: 8),
                    Text("Bebeğiniz: $_babyAgeInMonths Aylık", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // --- STANDART AŞI LİSTESİ ---
              ...AsiTakvimiData.liste.map((donem) {
                return _buildVisualCard(donem, completedVaccineIds);
              }).toList(),

              // --- EĞER ÖZEL AŞI VARSA BURADA GÖSTER ---
              if (customVaccines.isNotEmpty) ...[
                const SizedBox(height: 30),
                const Padding(
                  padding: EdgeInsets.only(left: 10, bottom: 10),
                  child: Text("Özel / Diğer Aşılar", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF4A4A4A))),
                ),
                // Özel aşı kartlarını oluştur
                ...customVaccines.map((doc) => _buildCustomVaccineCard(doc)).toList(),
              ],

              const SizedBox(height: 20),

            ],
          );
        },
      ),
      // Aşı Ekle Butonu
      floatingActionButton: Container(
        height: 50,
        width: 140,
        margin: const EdgeInsets.only(bottom: 10),
        child: FloatingActionButton.extended(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              builder: (context) => AddVaccineModal(babyId: widget.babyId),
            );
          },
          backgroundColor: const Color(0xFF80E0A7),
          elevation: 4,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text("Aşı Ekle", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // --- STANDART AŞI KARTI TASARIMI ---
  Widget _buildVisualCard(AsiDonemi donem, List<String> completedIds) {
    bool isPassed = _babyAgeInMonths > donem.ay;
    bool isCurrent = _babyAgeInMonths == donem.ay;
    bool isAllDone = donem.asilar.every((asi) => completedIds.contains(asi));

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sol Sütun (Timeline)
          SizedBox(
            width: 50,
            child: Column(
              children: [
                Text("${donem.ay}.", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                const Text("Ay", style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isAllDone ? const Color(0xFFE8F5E9) : (isPassed ? const Color(0xFFFFEBEE) : const Color(0xFFFFF8E1)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isAllDone ? Icons.check : (isPassed ? Icons.close : Icons.hourglass_bottom),
                    color: isAllDone ? Colors.green : (isPassed ? Colors.red : Colors.orange),
                    size: 18,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Sağ Kart
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.pink.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(isAllDone ? "TAMAMLANDI" : "BEKLENİYOR", style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(8)),
                          child: const Text("Yaklaşıyor", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      else
                        Text(donem.donemAdi, style: const TextStyle(color: Color(0xFF80E0A7), fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...donem.asilar.map((asiAdi) {
                    bool isChecked = completedIds.contains(asiAdi);
                    return InkWell(
                      onTap: () => _toggleVaccine(asiAdi, !isChecked),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(Icons.circle, size: 6, color: Colors.grey[300]),
                            const SizedBox(width: 8),
                            Expanded(child: Text(asiAdi, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF333333)))),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 24, height: 24,
                              decoration: BoxDecoration(
                                color: isChecked ? const Color(0xFF80E0A7) : Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: isChecked ? const Color(0xFF80E0A7) : Colors.grey.shade300, width: 2),
                              ),
                              child: isChecked ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- EKLENMESİ GEREKEN: ÖZEL AŞI KARTI TASARIMI ---
  Widget _buildCustomVaccineCard(DocumentSnapshot doc) {
    Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;
    String name = doc.id; // Belge adı (örn: grip)

    // Tarihi formatla
    String dateStr = "";
    if (data != null && data.containsKey('completedDate') && data['completedDate'] != null) {
      Timestamp t = data['completedDate'];
      dateStr = DateFormat('dd.MM.yyyy').format(t.toDate());
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF80E0A7).withOpacity(0.5)),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFE8F5E9), shape: BoxShape.circle),
            child: const Icon(Icons.vaccines, color: Color(0xFF80E0A7), size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF333333))),
                // TARİH BURADA GÖSTERİLİYOR
                if (dateStr.isNotEmpty)
                  Text("Yapıldı: $dateStr", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
          // Silme Butonu
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Aşıyı Sil"),
                  content: const Text("Bu kaydı silmek istediğinize emin misiniz?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("İptal")),
                    TextButton(
                      onPressed: () {
                        doc.reference.delete();
                        Navigator.pop(ctx);
                      },
                      child: const Text("Sil", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          )
        ],
      ),
    );
  }


}