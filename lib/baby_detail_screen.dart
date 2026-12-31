import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Diğer sayfalarınızın importları
import 'add_data_screen.dart';
import 'development_tracking_screen.dart';
import 'who_feedback_screen.dart'; // Yeni oluşturduğumuz şık tasarım sayfası

class BabyDetailScreen extends StatefulWidget {
  final String babyId;
  final String babyName;

  const BabyDetailScreen({super.key, required this.babyId, required this.babyName});

  @override
  State<BabyDetailScreen> createState() => _BabyDetailScreenState();
}

class _BabyDetailScreenState extends State<BabyDetailScreen> {
  int _activeTabIndex = 0;

  // Yaş hesaplama mantığı
  Map<String, dynamic> _calculateDetailedAge(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr == '---' || birthDateStr.isEmpty) {
      return {"text": "Yaş Bilinmiyor", "totalMonths": 0};
    }
    try {
      List<String> parts = birthDateStr.split('.');
      DateTime birthDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      DateTime now = DateTime.now();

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

      String ageText = "";
      if (years > 0) ageText += "$years Yıl ";
      if (months > 0) ageText += "$months Ay ";
      if (days > 0) ageText += "$days Gün";

      return {
        "text": ageText.isEmpty ? "Bugün Doğdu" : ageText,
        "totalMonths": (years * 12) + months
      };
    } catch (e) {
      return {"text": "Tarih Hatalı", "totalMonths": 0};
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('babies').doc(widget.babyId).snapshots(),
      builder: (context, babySnapshot) {
        if (!babySnapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        var babyData = babySnapshot.data!.data() as Map<String, dynamic>?;
        String birthDate = babyData?['birthDate'] ?? '---';
        var ageInfo = _calculateDetailedAge(birthDate);

        return Scaffold(
          backgroundColor: const Color(0xFFFBFBFB),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: const BackButton(color: Colors.black),
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.settings, color: Colors.black))
            ],
            title: const Text("Bebek Detayı", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildProfileSection(babyData, ageInfo['text'], birthDate),
                const SizedBox(height: 30),
                _buildTabMenu(),
                const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
                _buildTabContent(babyData?['gender'] ?? 'Kız', ageInfo['totalMonths']),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: const Color(0xFFFF8A9E),
            child: const Icon(Icons.add, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AddDataScreen(babyId: widget.babyId))),
          ),
        );
      },
    );
  }

  Widget _buildProfileSection(Map<String, dynamic>? babyData, String ageText, String birthDate) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFD1DC), width: 3),
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[200],
                backgroundImage: NetworkImage(babyData?['photoUrl'] ?? 'https://cdn-icons-png.flaticon.com/512/822/822118.png'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8, bottom: 8),
              child: CircleAvatar(radius: 8, backgroundColor: Colors.green),
            )
          ],
        ),
        const SizedBox(height: 15),
        Text(babyData?['name'] ?? widget.babyName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFFFFEBF0), borderRadius: BorderRadius.circular(15)),
          child: Text(ageText, style: const TextStyle(color: Color(0xFFFF8A9E), fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        const SizedBox(height: 10),
        Text("Doğum Tarihi: $birthDate", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
      ],
    );
  }

  Widget _buildTabMenu() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTabTrigger("Veriler", 0),
          _buildTabTrigger("Grafikler", 1),
          _buildTabTrigger("WHO Feedback", 2),
        ],
      ),
    );
  }

  Widget _buildTabTrigger(String title, int index) {
    bool isActive = _activeTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTabIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: isActive ? const Color(0xFFFF8A9E) : Colors.transparent, width: 3)),
        ),
        child: Text(title, style: TextStyle(color: isActive ? const Color(0xFFFF8A9E) : Colors.grey, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }

  Widget _buildTabContent(String gender, int totalMonths) {
    if (_activeTabIndex == 0) return DataTabContent(babyId: widget.babyId);
    if (_activeTabIndex == 1) return _buildChartRedirect();

    // WHO Feedback sekmesine tıklandığında bir yönlendirme kartı gösteriyoruz
    return Padding(
      padding: const EdgeInsets.all(50.0),
      child: Column(
        children: [
          const Icon(Icons.analytics_outlined, size: 80, color: Color(0xFFFFEBF0)),
          const SizedBox(height: 20),
          const Text(
            "Gelişim Analiz Raporu",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Butona basıldığında tam ekran rapor sayfasına gider
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WhoFeedbackScreen(
                    babyId: widget.babyId,
                    gender: gender,
                    totalMonths: totalMonths,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8A9E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text("Raporu Görüntüle", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildChartRedirect() {
    return Padding(
      padding: const EdgeInsets.all(50.0),
      child: Column(
        children: [
          const Icon(Icons.auto_graph, size: 80, color: Color(0xFFFFEBF0)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DevelopmentTrackingScreen(babyId: widget.babyId))),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF8A9E), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text("Grafikleri Görüntüle", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// --- VERİLER TABI İÇERİĞİ ---
class DataTabContent extends StatelessWidget {
  final String babyId;
  const DataTabContent({super.key, required this.babyId});

  String _formatDate(dynamic date) {
    if (date is Timestamp) return DateFormat('dd.MM.yyyy').format(date.toDate());
    return date?.toString() ?? "---";
  }

  bool _isValid(dynamic val) => val != null && val.toString() != "" && val.toString() != "---";

  String _formatWeightChange(double diffKg) {
    if (diffKg == 0) return "0 g";
    bool isPos = diffKg > 0;
    double absDiff = diffKg.abs();
    String sign = isPos ? "+" : "-";
    if (absDiff >= 1.0) return "$sign${absDiff.toStringAsFixed(1)} kg";
    return "$sign${(absDiff * 1000).toInt()}g";
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('babies')
          .doc(babyId)
          .collection('healthRecords')
          .orderBy('date', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(padding: EdgeInsets.all(50), child: Text("Henüz veri girilmemiş."));
        }

        final docs = snapshot.data!.docs;
        String lastWeight = "---", lastWeightDate = "---";
        String lastHeight = "---", lastHeightDate = "---";
        String weightChangeText = "0 g", heightChangeText = "0 cm";

        List<double> validWeights = docs.map((d) => double.tryParse((d.data() as Map<String, dynamic>)['weight'].toString()) ?? 0.0).where((w) => w > 0).toList();
        List<double> validHeights = docs.map((d) => double.tryParse((d.data() as Map<String, dynamic>)['height'].toString()) ?? 0.0).where((h) => h > 0).toList();

        for (var i = docs.length - 1; i >= 0; i--) {
          var data = docs[i].data() as Map<String, dynamic>;
          if (lastWeight == "---" && _isValid(data['weight'])) {
            lastWeight = data['weight'].toString();
            lastWeightDate = _formatDate(data['date']);
          }
          if (lastHeight == "---" && _isValid(data['height'])) {
            lastHeight = data['height'].toString();
            lastHeightDate = _formatDate(data['date']);
          }
        }

        if (validWeights.length >= 2) weightChangeText = _formatWeightChange(validWeights.last - validWeights[validWeights.length - 2]);
        if (validHeights.length >= 2) {
          double diff = validHeights.last - validHeights[validHeights.length - 2];
          heightChangeText = diff >= 0 ? "+${diff.toStringAsFixed(1)} cm" : "${diff.toStringAsFixed(1)} cm";
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(child: _buildStatCard(title: "Son Kilo", value: "$lastWeight kg", change: weightChangeText, icon: Icons.scale_outlined, subtext: lastWeightDate)),
                  const SizedBox(width: 15),
                  Expanded(child: _buildStatCard(title: "Son Boy", value: "$lastHeight cm", change: heightChangeText, icon: Icons.height, subtext: lastHeightDate)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Ölçüm Geçmişi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton(onPressed: () {}, child: const Text("Tümünü Gör", style: TextStyle(color: Color(0xFFFF8A9E)))),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              itemBuilder: (context, i) {
                var doc = docs[(docs.length - 1) - i];
                return _buildHistoryCard(doc, context);
              },
            ),
            const SizedBox(height: 100),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({required String title, required String value, required String change, required IconData icon, required String subtext}) {
    bool isPositive = change.startsWith('+');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF8F0F2), borderRadius: BorderRadius.circular(25)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(icon, color: const Color(0xFFFF8A9E), size: 18)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: isPositive ? const Color(0xFFDFFFE9) : Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
                child: Text(change, style: TextStyle(color: isPositive ? Colors.green : Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(subtext, style: TextStyle(color: Colors.grey[400], fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(QueryDocumentSnapshot doc, BuildContext context) {
    var data = doc.data() as Map<String, dynamic>;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.fromLTRB(14, 14, 5, 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)]),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.monitor_weight_outlined, color: Colors.blue, size: 20)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Boy/Kilo Ölçümü", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text("${data['recordedBy'] ?? 'Aile'} tarafından girildi", style: TextStyle(color: Colors.grey[500], fontSize: 11)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(_formatDate(data['date']), style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 4),
            Text("${data['weight'] ?? '---'} kg / ${data['height'] ?? '---'} cm", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
            onSelected: (val) { if (val == 'delete') _deleteRecord(doc.reference, context); },
            itemBuilder: (ctx) => [const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 20), SizedBox(width: 8), Text("Sil", style: TextStyle(color: Colors.red))]))],
          )
        ],
      ),
    );
  }

  void _deleteRecord(DocumentReference ref, BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Kaydı Sil?"),
        content: const Text("Bu ölçüm verisi kalıcı olarak silinecektir."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Vazgeç")),
          TextButton(onPressed: () { ref.delete(); Navigator.pop(ctx); }, child: const Text("Evet, Sil", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}