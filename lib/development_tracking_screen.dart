import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DevelopmentTrackingScreen extends StatefulWidget {
  final String babyId;
  const DevelopmentTrackingScreen({super.key, required this.babyId});

  @override
  State<DevelopmentTrackingScreen> createState() => _DevelopmentTrackingScreenState();
}

class _DevelopmentTrackingScreenState extends State<DevelopmentTrackingScreen> {
  int _selectedStatIndex = 0;

  final List<String> _dbFields = ['weight', 'height', 'head'];
  final List<String> _units = ['kg', 'cm', 'cm'];
  final List<String> _titles = ['Kilo Gelişimi', 'Boy Gelişimi', 'Baş Çevresi'];


  String _formatFullDate(dynamic date) {
    if (date is Timestamp) return DateFormat('dd.MM.yyyy').format(date.toDate());
    return date?.toString() ?? "---";
  }

  @override
  Widget build(BuildContext context) {
    String currentField = _dbFields[_selectedStatIndex];
    String currentUnit = _units[_selectedStatIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text("Gelişim Takibi", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection('babies')
            .doc(widget.babyId)
            .collection('healthRecords')
            .orderBy('date', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Henüz grafik için veri girilmemiş."));
          }

          var allDocs = snapshot.data!.docs;
          var filteredDocs = allDocs.where((doc) {
            var val = doc[currentField].toString();
            return val != "---" && val.isNotEmpty;
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildTopToggle(),
                const SizedBox(height: 30),

                if (filteredDocs.isNotEmpty) ...[
                  Text(filteredDocs.last[currentField].toString(),
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
                  Text(currentUnit, style: const TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 10),
                  _buildLastUpdateBadge(filteredDocs.last['date']),
                ],
                const SizedBox(height: 30),

                _buildDetailedChartCard(filteredDocs, currentField),

                const SizedBox(height: 25),
                // WHO Statik metin kaldırıldı, sadece ikon/boş kart yapısı kaldı (Dinamik veri için hazır)
                _buildReferenceCard(),

                const SizedBox(height: 30),
                _buildHistorySection(filteredDocs.reversed.toList(), currentField, currentUnit),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailedChartCard(List<QueryDocumentSnapshot> docs, String field) {
    List<FlSpot> spots = [];
    for (int i = 0; i < docs.length; i++) {
      double val = double.tryParse(docs[i][field].toString()) ?? 0;
      spots.add(FlSpot(i.toDouble(), val));
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(5, 20, 20, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Column(
        children: [
          Text(_titles[_selectedStatIndex], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          SizedBox(
            height: 240,
            child: docs.isEmpty
                ? const Center(child: Text("Henüz veri yok"))
                : LineChart(_mainChartData(spots, docs)),
          ),
        ],
      ),
    );
  }

  LineChartData _mainChartData(List<FlSpot> spots, List<QueryDocumentSnapshot> docs) {
    return LineChartData(
      gridData: FlGridData(
        show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.05), strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true, reservedSize: 35,
            getTitlesWidget: (value, meta) => Text(value.toStringAsFixed(1), style: const TextStyle(color: Colors.grey, fontSize: 9)),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true, reservedSize: 60, interval: 1,
            getTitlesWidget: (value, meta) {
              int index = value.toInt();
              if (index >= 0 && index < docs.length) {
                // HATA ÇÖZÜMÜ: Timestamp'i DateTime'a çevirip parçalara ayırıyoruz
                DateTime dt;
                if (docs[index]['date'] is Timestamp) {
                  dt = (docs[index]['date'] as Timestamp).toDate();
                } else {
                  // Eğer hala eski String veriler varsa crash olmaması için
                  return const Text("");
                }

                String day = dt.day.toString();
                String monthName = _getMonthName(dt.month.toString());
                String year = dt.year.toString().substring(2);

                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Column(
                    children: [
                      Text(day, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                      Text(monthName, style: const TextStyle(color: Colors.grey, fontSize: 9)),
                      Text("'$year", style: const TextStyle(color: Colors.grey, fontSize: 8)),
                    ],
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: const Color(0xFFFF8A9E),
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
              radius: 4, color: Colors.white, strokeWidth: 2, strokeColor: const Color(0xFFFF8A9E),
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [const Color(0xFFFF8A9E).withOpacity(0.2), const Color(0xFFFF8A9E).withOpacity(0.0)],
            ),
          ),
        ),
      ],
    );
  }

  String _getMonthName(String monthNum) {
    const months = ["", "Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"];
    int idx = int.tryParse(monthNum) ?? 0;
    return (idx > 0 && idx < 13) ? months[idx] : "";
  }

  Widget _buildHistorySection(List<QueryDocumentSnapshot> docs, String field, String unit) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Geçmiş Kayıtlar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () {}, child: const Text("HEPSİNİ GÖR", style: TextStyle(color: Color(0xFFFF8A9E)))),
          ],
        ),
        if (docs.isEmpty) const Text("Kayıt bulunamadı."),
        ...docs.asMap().entries.map((entry) {
          int idx = entry.key;
          var doc = entry.value;

          String changeText = "-";
          if (idx < docs.length - 1) {
            double current = double.tryParse(doc[field].toString()) ?? 0;
            double prev = double.tryParse(docs[idx + 1][field].toString()) ?? 0;
            double diff = current - prev;
            if (diff != 0) changeText = "${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)}$unit";
          }

          return _buildHistoryItem(_formatFullDate(doc['date']), "${doc[field]} $unit", changeText, !changeText.contains('-'));
        }),
      ],
    );
  }

  Widget _buildLastUpdateBadge(dynamic date) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFFFEBF0), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.calendar_today, size: 12, color: Color(0xFFFF8A9E)),
        const SizedBox(width: 6),
        Text("Son ölçüm: ${_formatFullDate(date)}", style: const TextStyle(color: Color(0xFFFF8A9E), fontSize: 11, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildTopToggle() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
      child: Row(children: List.generate(3, (i) => _toggleItem(["Kilo", "Boy", "Baş"][i], i))),
    );
  }

  Widget _toggleItem(String label, int index) {
    bool isSel = _selectedStatIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedStatIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: isSel ? const Color(0xFFFFEBF0) : Colors.transparent, borderRadius: BorderRadius.circular(25)),
          child: Center(child: Text(label, style: TextStyle(color: isSel ? const Color(0xFFFF8A9E) : Colors.grey, fontWeight: FontWeight.bold))),
        ),
      ),
    );
  }

  // Statik WHO metni kaldırıldı, sadece tasarım iskeleti kaldı
  Widget _buildReferenceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFFFFF2F5), borderRadius: BorderRadius.circular(25)),
      child: const Row(children: [
        Icon(Icons.info_outline, color: Color(0xFFFF8A9E)),
        SizedBox(width: 15),
        Expanded(child: Text("Analiz sonuçları WHO standartlarına göre hesaplanmaktadır.", style: TextStyle(fontSize: 12, color: Colors.grey))),
      ]),
    );
  }

  Widget _buildHistoryItem(String date, String value, String change, bool isUp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isUp ? Colors.green.shade50 : Colors.orange.shade50,
            child: Icon(isUp ? Icons.trending_up : Icons.horizontal_rule, color: isUp ? Colors.green : Colors.orange, size: 18),
          ),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(date, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ])),
          if (change != "-") Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: isUp ? Colors.green.shade50 : Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
            child: Text(change, style: TextStyle(color: isUp ? Colors.green : Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ],
      ),
    );
  }
}