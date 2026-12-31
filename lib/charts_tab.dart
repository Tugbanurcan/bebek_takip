import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ChartsTab extends StatefulWidget {
  final String babyId;
  const ChartsTab({super.key, required this.babyId});

  @override
  State<ChartsTab> createState() => _ChartsTabState();
}

class _ChartsTabState extends State<ChartsTab> {
  // Hangi grafiğin gösterileceğini seçer: 0: Kilo, 1: Boy, 2: Baş Çevresi
  int _selectedCategoryIndex = 0;

  String _formatDate(dynamic date) {
    if (date is Timestamp) return DateFormat('dd MMM yyyy').format(date.toDate());
    return date?.toString() ?? "---";
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      // Verileri tarihe göre sıralı çekiyoruz (Grafik için eskiden yeniye doğru çizilir)
      stream: FirebaseFirestore.instance
          .collection('babies')
          .doc(widget.babyId)
          .collection('healthRecords')
          .orderBy('date', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text("Grafik için yeterli veri bulunamadı."));
        }

        // Seçili kategoriye göre son değeri bulalım
        String latestValue = "---";
        String latestUnit = _selectedCategoryIndex == 0 ? "kg" : "cm";
        String key = _selectedCategoryIndex == 0 ? 'weight' : (_selectedCategoryIndex == 1 ? 'height' : 'head');

        // Listenin sonundan gelerek en güncel rakamı buluyoruz
        for (var i = docs.length - 1; i >= 0; i--) {
          var val = (docs[i].data() as Map<String, dynamic>)[key];
          if (val != null && val != "---") {
            latestValue = val.toString();
            break;
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // 1. Kategori Seçici
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
                child: Row(
                  children: [
                    _buildToggleItem("Kilo", _selectedCategoryIndex == 0, 0),
                    _buildToggleItem("Boy", _selectedCategoryIndex == 1, 1),
                    _buildToggleItem("Baş Çevresi", _selectedCategoryIndex == 2, 2),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // 2. Dinamik Değer Gösterimi
              Text("$latestValue $latestUnit", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const Text("Son ölçüm verisi", style: TextStyle(color: Colors.pinkAccent, fontSize: 12)),

              const SizedBox(height: 20),

              // 3. Grafik Alanı (Placeholder - Buraya fl_chart gelecek)
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.show_chart, size: 50, color: Colors.grey.shade300),
                      const SizedBox(height: 10),
                      Text("${docs.length} veri noktası hazır.", style: TextStyle(color: Colors.grey.shade400)),
                      const Text("Grafik çizimi için fl_chart entegre edin.", style: TextStyle(fontSize: 10, color: Colors.blueGrey)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 4. WHO Bilgi Notu (Kilo için örnek)
              if (_selectedCategoryIndex == 0)
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: const Color(0xFFFFF5F7), borderRadius: BorderRadius.circular(20)),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Color(0xFFFF8A9E)),
                      SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          "Grafik, bebeğinizin gelişim trendini gösterir. Detaylı analiz için WHO Feedback sekmesine bakabilirsiniz.",
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 30),

              // 5. Geçmiş Kayıtlar Başlığı
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Kayıt Geçmişi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 15),

              // 6. Dinamik Liste (Ters sıralama ile en yeni en üstte)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  var data = docs[(docs.length - 1) - index].data() as Map<String, dynamic>;
                  String value = data[key]?.toString() ?? "---";

                  return _buildHistoryRow(
                    _formatDate(data['date']),
                    "$value $latestUnit",
                    data['recordedBy'] ?? "Bilinmiyor",
                    value != "---",
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToggleItem(String title, bool isSelected, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedCategoryIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)] : [],
          ),
          child: Center(
            child: Text(title, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryRow(String date, String value, String person, bool hasData) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: hasData ? Colors.green.shade50 : Colors.grey.shade100,
            child: Icon(
                hasData ? Icons.check : Icons.priority_high,
                size: 14,
                color: hasData ? Colors.green : Colors.grey
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(person, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
              ],
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}