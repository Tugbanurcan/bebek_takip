import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/zscore_manager.dart'; // Enum ve loadZScoreData burada
import 'detailed_growth_report.dart';

class WhoFeedbackScreen extends StatelessWidget {
  final String babyId;
  final String gender;
  final int totalMonths;

  const WhoFeedbackScreen({
    super.key,
    required this.babyId,
    required this.gender,
    required this.totalMonths,
  });

  // --- VERİ ÇEKME VE İŞLEME ---
  Future<Map<String, dynamic>> _fetchFullAnalysisData() async {
    // 1. Bebeğin Doğum Tarihini Al
    var babyDoc = await FirebaseFirestore.instance.collection('babies').doc(babyId).get();
    List<String> p = (babyDoc.data()?['birthDate'] as String).split('.');
    DateTime birthDate = DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]));

    // 2. Sağlık Kayıtlarını Çek (Son 20 kayıt)
    var snapshot = await FirebaseFirestore.instance
        .collection('babies')
        .doc(babyId)
        .collection('healthRecords')
        .orderBy('date', descending: true)
        .limit(20)
        .get();

    // 3. En güncel kaydı bulma fonksiyonu
    Map<String, dynamic>? findLatest(String field) {
      for (var doc in snapshot.docs) {
        var val = doc.data()[field];
        if (val != null && double.tryParse(val.toString()) != null && double.parse(val.toString()) > 0) {
          return {
            'value': double.parse(val.toString()),
            'date': (doc.data()['date'] as Timestamp).toDate(),
          };
        }
      }
      return null;
    }

    var latestWeight = findLatest('weight');
    var latestHeight = findLatest('height');
    var latestHead   = findLatest('head');

    // 4. WHO Verilerini Yükle
    String genderKey = (gender.toLowerCase() == 'erkek' || gender.toLowerCase() == 'boy') ? 'boy' : 'girl';

    Future<Map<String, dynamic>?> getWhoData(Map<String, dynamic>? record, MeasurementType type) async {
      if (record == null) return null;

      DateTime recordDate = record['date'];
      double value = record['value'];

      int ageMonth = (recordDate.year - birthDate.year) * 12 + recordDate.month - birthDate.month;
      ageMonth = ageMonth.clamp(0, 60);

      List<ZScoreData> allWho = await loadZScoreData(genderKey, type);
      ZScoreData who = allWho.firstWhere((e) => e.month == ageMonth, orElse: () => allWho.first);

      return {
        'value': value,
        'date': recordDate,
        'who': who,
        'month': ageMonth
      };
    }

    return {
      'weight': await getWhoData(latestWeight, MeasurementType.weight),
      'height': await getWhoData(latestHeight, MeasurementType.height),
      'head':   await getWhoData(latestHead, MeasurementType.head),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        title: const Text("Bütüncül Gelişim Analizi", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(color: Colors.black),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _fetchFullAnalysisData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF8A9E)));
          }
          if (snapshot.hasError) {
            return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text("Hata: ${snapshot.error}")));
          }

          final data = snapshot.data!;
          final weightData = data['weight'];
          final heightData = data['height'];
          final headData   = data['head'];

          if (weightData == null && heightData == null && headData == null) {
            return const Center(child: Text("Henüz hiç sağlık verisi girilmemiş."));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // 1. KİLO KARTI
                if (weightData != null) ...[
                  _buildWeightAnalysisContent(weightData['value'], weightData['who'], weightData['date']),
                  const SizedBox(height: 20),
                ],

                // 2. BOY KARTI
                if (heightData != null) ...[
                  _buildHeightAnalysisContent(heightData['value'], heightData['who'], heightData['date']),
                  const SizedBox(height: 20),
                ] else ...[
                  _buildEmptyCard("Boy Verisi Girilmedi", Icons.height, Colors.blue),
                  const SizedBox(height: 20),
                ],

                // 3. BAŞ ÇEVRESİ KARTI
                if (headData != null) ...[
                  _buildHeadAnalysisContent(headData['value'], headData['who'], headData['date']),
                  const SizedBox(height: 40),
                ] else ...[
                  _buildEmptyCard("Baş Çevresi Girilmedi", Icons.face_retouching_natural, Colors.purple),
                  const SizedBox(height: 40),
                ],

                // 4. TÜM RAPORLAR BUTONU (DÜZELTİLEN YER BURASI)
                // Artık 4.1 gibi tek sayı değil, tüm Map objesini gönderiyoruz
                if (weightData != null || heightData != null || headData != null)
                  _buildBottomButton(context, weightData, heightData, headData),

                const SizedBox(height: 20),
                _buildDisclaimer(),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- YARDIMCI WIDGETLAR ---

  // BUTON (GÜNCELLENMİŞ HALİ)
  Widget _buildBottomButton(
      BuildContext context,
      Map<String, dynamic>? weightData,
      Map<String, dynamic>? heightData,
      Map<String, dynamic>? headData,
      ) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF8A9E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          shadowColor: const Color(0xFFFF8A9E).withOpacity(0.4),
        ),
        onPressed: () {
          // Verileri paketleyip detay sayfasına gönderiyoruz
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => DetailedGrowthReport(
                    weightData: weightData,
                    heightData: heightData,
                    headData: headData,
                  )
              )
          );
        },
        child: const Text("Tüm Raporları İncele", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  // KİLO ANALİZ KARTI
  Widget _buildWeightAnalysisContent(double weight, ZScoreData who, DateTime recordDate) {
    double diffFromIdeal = (weight - who.sd0).abs();
    double idealThreshold = who.sd0 * 0.02;

    String title, description;
    Color color;
    IconData icon;

    if (weight < who.sd2neg) {
      title = "Biraz Destek Gerekebilir";
      description = "Bebeğinizin kilosu yaşıtlarına göre biraz düşük.";
      color = Colors.orange;
      icon = Icons.info_outline;
    } else if (weight > who.sd2) {
      title = "Gelişim Takibi Önemli";
      description = "Kilo alımı biraz hızlı görünüyor.";
      color = Colors.redAccent;
      icon = Icons.warning_amber_rounded;
    } else if (diffFromIdeal <= idealThreshold) {
      title = "Tam İdeal Nokta!";
      description = "Kilo tam olarak dünya standartlarında.";
      color = Colors.green;
      icon = Icons.stars_rounded;
    } else {
      title = "Her Şey Yolunda!";
      description = "Kilo sağlıklı aralıkta.";
      color = Colors.green;
      icon = Icons.check_circle_outline;
    }

    return _buildGenericAnalysisCard("Kilo Analizi", title, description, "$weight kg", recordDate, color, icon);
  }

  // BOY ANALİZ KARTI
  Widget _buildHeightAnalysisContent(double height, ZScoreData who, DateTime recordDate) {
    String title, description;
    Color color;
    IconData icon;

    if (height < who.sd2neg) {
      title = "Gelişim Desteklenmeli";
      description = "Boy uzaması yaşıtlarına göre yavaş.";
      color = Colors.orange;
      icon = Icons.warning_amber_rounded;
    } else if (height > who.sd2) {
      title = "Maşallah, Boyu Uzun!";
      description = "Bebeğiniz yaşıtlarına göre daha uzun.";
      color = Colors.blueAccent;
      icon = Icons.north_east;
    } else {
      title = "Boyu Tam İdeal";
      description = "Boy uzaması standartlarla uyumlu.";
      color = Colors.blue;
      icon = Icons.rule;
    }

    return _buildGenericAnalysisCard("Boy Analizi", title, description, "$height cm", recordDate, color, icon);
  }

  // BAŞ ÇEVRESİ KARTI
  Widget _buildHeadAnalysisContent(double head, ZScoreData who, DateTime recordDate) {
    String title, description;
    Color color;
    IconData icon;

    if (head < who.sd2neg) {
      title = "Takip Edilmeli";
      description = "Baş çevresi gelişimi biraz yavaş.";
      color = Colors.purple.shade300;
      icon = Icons.priority_high_rounded;
    } else if (head > who.sd2) {
      title = "Hızlı Gelişim";
      description = "Baş çevresi ortalamanın üzerinde.";
      color = Colors.purpleAccent;
      icon = Icons.psychology_alt;
    } else {
      title = "İdeal Gelişim";
      description = "Baş çevresi olması gereken aralıkta.";
      color = Colors.deepPurple;
      icon = Icons.face_retouching_natural;
    }

    return _buildGenericAnalysisCard("Baş Çevresi", title, description, "$head cm", recordDate, color, icon);
  }

  // ORTAK KART TASARIMI
  Widget _buildGenericAnalysisCard(String title, String mainMessage, String description, String value, DateTime date, Color color, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
              Icon(icon, color: color),
            ],
          ),
          const SizedBox(height: 15),
          Text(mainMessage, textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black87, height: 1.3, fontSize: 13)),

          const SizedBox(height: 20),
          Divider(color: color.withOpacity(0.2), height: 1),
          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: color.withOpacity(0.9))),
              _buildCardFooter(date),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 15),
          Text(text, style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          const Icon(Icons.add_circle_outline, color: Colors.grey)
        ],
      ),
    );
  }

  Widget _buildCardFooter(DateTime date) {
    final int daysDiff = DateTime.now().difference(date).inDays;
    final bool isOld = daysDiff > 30;
    final String dateFormatted = DateFormat('dd.MM.yyyy').format(date);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: isOld ? Colors.orange.withOpacity(0.15) : Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isOld ? Colors.orange.withOpacity(0.3) : Colors.transparent)
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isOld ? Icons.warning_amber_rounded : Icons.calendar_today, size: 12, color: isOld ? Colors.orange.shade800 : Colors.black54),
          const SizedBox(width: 6),
          Text(
            isOld ? "Veri Eski ($dateFormatted)" : dateFormatted,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isOld ? Colors.orange.shade900 : Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 20.0),
      child: Text(
        "Bu analiz WHO (Dünya Sağlık Örgütü) standartları referans alınarak oluşturulmuştur.",
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11, color: Colors.grey),
      ),
    );
  }
}