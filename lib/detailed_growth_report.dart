import 'package:flutter/material.dart';
import '../services/zscore_manager.dart';

class DetailedGrowthReport extends StatelessWidget {
  final Map<String, dynamic>? weightData;
  final Map<String, dynamic>? heightData;
  final Map<String, dynamic>? headData;

  const DetailedGrowthReport({
    super.key,
    this.weightData,
    this.heightData,
    this.headData,
  });

  @override
  Widget build(BuildContext context) {
    // Hafif toz pembe arka plan rengi
    final Color softPinkBackground = const Color(0xFFFFF5F6);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: softPinkBackground, // ARKA PLAN ARTIK PEMBE 🌸
        appBar: AppBar(
          title: const Text("Detaylı Gelişim Raporu", style: TextStyle(color: Colors.black87, fontSize: 17, fontWeight: FontWeight.bold)),
          backgroundColor: softPinkBackground, // AppBar da pembe
          elevation: 0,
          centerTitle: true,
          leading: const BackButton(color: Colors.black87),
          bottom: const TabBar(
            labelColor: Color(0xFFFF8A9E), // Seçili sekme koyu pembe
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFFFF8A9E),
            indicatorSize: TabBarIndicatorSize.label,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: "Kilo", icon: Icon(Icons.monitor_weight_outlined)),
              Tab(text: "Boy", icon: Icon(Icons.height)),
              Tab(text: "Baş Çev.", icon: Icon(Icons.face_retouching_natural)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildReportTab(weightData, "Kilo"),
            _buildReportTab(heightData, "Boy"),
            _buildReportTab(headData, "Baş Çevresi"),
          ],
        ),
      ),
    );
  }

  Widget _buildReportTab(Map<String, dynamic>? data, String type) {
    if (data == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
              ),
              child: Icon(Icons.query_stats, size: 50, color: Colors.grey.shade300),
            ),
            const SizedBox(height: 20),
            Text("Henüz $type verisi girilmemiş.", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: _SingleReportContent(
        value: data['value'],
        who: data['who'],
        month: data['month'],
        reportType: type,
      ),
    );
  }
}

class _SingleReportContent extends StatelessWidget {
  final double value;
  final ZScoreData who;
  final int month;
  final String reportType;

  const _SingleReportContent({
    required this.value,
    required this.who,
    required this.month,
    required this.reportType,
  });

  @override
  Widget build(BuildContext context) {
    String unit = reportType == "Kilo" ? "kg" : "cm";

    // Durum Analizi
    bool isLow = value < who.sd2neg;
    bool isHigh = value > who.sd2;
    bool isNormal = !isLow && !isHigh;

    // Renk Teması
    Color themeColor;
    IconData statusIcon;

    if (reportType == "Kilo") {
      if (isLow) { themeColor = Colors.orange; statusIcon = Icons.arrow_downward_rounded; }
      else if (isHigh) { themeColor = Colors.redAccent; statusIcon = Icons.arrow_upward_rounded; }
      else { themeColor = Colors.green; statusIcon = Icons.check_circle_rounded; }
    } else if (reportType == "Boy") {
      if (isLow) { themeColor = Colors.orange; statusIcon = Icons.arrow_downward_rounded; }
      else if (isHigh) { themeColor = Colors.blue.shade800; statusIcon = Icons.arrow_upward_rounded; }
      else { themeColor = Colors.blue; statusIcon = Icons.check_circle_rounded; }
    } else {
      if (isLow) { themeColor = Colors.orange; statusIcon = Icons.arrow_downward_rounded; }
      else if (isHigh) { themeColor = Colors.deepPurple; statusIcon = Icons.arrow_upward_rounded; }
      else { themeColor = Colors.purple; statusIcon = Icons.check_circle_rounded; }
    }

    return Column(
      children: [
        // --- 1. ANA KART ---
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white, // Kart rengi BEYAZ kalsın ki pembe zeminde patlasın
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(color: const Color(0xFFFF8A9E).withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: Column(
            children: [
              Text("$month. Ay $reportType Durumu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey.shade700)),
              const SizedBox(height: 25),

              // Büyük İkon
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: themeColor, size: 45),
              ),

              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text("$value", style: TextStyle(fontSize: 42, fontWeight: FontWeight.w800, color: themeColor)),
                  const SizedBox(width: 4),
                  Text(unit, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: themeColor.withOpacity(0.7))),
                ],
              ),

              const SizedBox(height: 25),

              // Gauge (Çubuk)
              _buildGauge(reportType, who),

              const SizedBox(height: 25),

              // Mesaj
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: _buildFeedbackText(isLow, isHigh, isNormal, themeColor),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // --- 2. İSTATİSTİK GRID (Alt Kutu) ---
        _buildStatGrid(unit, who, themeColor),

        const SizedBox(height: 20),
        Text(
          "* Referans: Dünya Sağlık Örgütü (WHO) Standartları",
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
        )
      ],
    );
  }

  Widget _buildGauge(String type, ZScoreData who) {
    List<Color> colors;
    if (type == "Kilo") colors = [Colors.orange, Colors.green, Colors.green, Colors.redAccent];
    else if (type == "Boy") colors = [Colors.orange, Colors.blue, Colors.blue, Colors.blue.shade900];
    else colors = [Colors.orange, Colors.purple, Colors.purple, Colors.deepPurple];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${who.sd2neg}", style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
              Text("İdeal: ${who.sd0}", style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
              Text("${who.sd2}", style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(colors: colors),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackText(bool isLow, bool isHigh, bool isNormal, Color color) {
    String text = "";
    if (reportType == "Kilo") {
      if(isNormal) text = "Mükemmel! Bebeğinizin kilosu tam olması gereken ideal aralıkta.";
      else if(isLow) text = "Kilo değeri biraz düşük görünüyor. Doktorunuzla beslenme planını konuşabilirsiniz.";
      else text = "Kilo değeri standartların biraz üzerinde. Hareketliliğini artırmak iyi gelebilir.";
    }
    else if (reportType == "Boy") {
      if(isNormal) text = "Süper! Boy uzaması dünya standartlarıyla uyumlu gidiyor.";
      else if(isLow) text = "Boy uzaması biraz yavaşlamış olabilir. D vitamini takibi önemli.";
      else text = "Maşallah! Bebeğiniz yaşıtlarına göre daha uzun boylu. Gelişimi harika.";
    }
    else {
      if(isNormal) text = "Baş çevresi gelişimi sağlıklı. Nörolojik gelişim ile uyumlu.";
      else if(isLow) text = "Baş çevresi ölçümü biraz küçük. Düzenli takip etmekte fayda var.";
      else text = "Baş çevresi ortalamadan biraz geniş. Genetik faktörler de etkili olabilir.";
    }

    return Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: color.withOpacity(0.9), height: 1.4, fontSize: 14, fontWeight: FontWeight.w600)
    );
  }

  Widget _buildStatGrid(String unit, ZScoreData who, Color themeColor) {
    return Row(
      children: [
        _infoBox("Alt Sınır", "${who.sd2neg} $unit"),
        const SizedBox(width: 12),
        _infoBox("İdeal", "${who.sd0} $unit", isPrimary: true, themeColor: themeColor),
        const SizedBox(width: 12),
        _infoBox("Üst Sınır", "${who.sd2} $unit"),
      ],
    );
  }

  Widget _infoBox(String label, String val, {bool isPrimary = false, Color? themeColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isPrimary ? Border.all(color: themeColor!.withOpacity(0.3), width: 1.5) : null,
          boxShadow: [
            BoxShadow(color: const Color(0xFFFF8A9E).withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(val, style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isPrimary ? themeColor : Colors.black87)
            ),
          ],
        ),
      ),
    );
  }
}