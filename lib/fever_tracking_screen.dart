import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'baby_dashboard_screen.dart';
import 'appointments_screen.dart';
import 'profile_screen.dart';

class FeverTrackingScreen extends StatefulWidget {
  final String babyId;
  final String babyName;
  final String birthDate;
  final String photoUrl;

  const FeverTrackingScreen({
    super.key,
    required this.babyId,
    required this.babyName,
    required this.birthDate,
    required this.photoUrl,
  });

  @override
  State<FeverTrackingScreen> createState() => _FeverTrackingScreenState();
}

class _FeverTrackingScreenState extends State<FeverTrackingScreen> {
  int _selectedIndex = 2;

  Map<String, dynamic> getStatusInfo(double? degree) {
    if (degree == null) return {"label": "Bilinmiyor", "color": Colors.grey};
    if (degree < 37.3) return {"label": "Normal", "color": const Color(0xFF00D18B)};
    if (degree < 38.5) return {"label": "Hafif Ateş", "color": Colors.orange};
    return {"label": "Kritik", "color": Colors.redAccent};
  }

  String getTimeAgo(String dateTimeStr) {
    DateTime dt = DateTime.parse(dateTimeStr);
    Duration diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return "${diff.inMinutes} dk önce";
    if (diff.inHours < 24) return "${diff.inHours} saat önce";
    return DateFormat('dd MMM').format(dt);
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    if (index == 0) {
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
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AppointmentsScreen(babyId: widget.babyId,babyName:widget.babyName,birthDate:widget.birthDate,photoUrl:widget.photoUrl)),
      );
    } else if (index == 3){
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ProfileScreen(babyId: widget.babyId,babyName:widget.babyName,birthDate:widget.birthDate,photoUrl:widget.photoUrl)),
      );

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Ateş Takibi", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Navigator.pop(context)
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('babies')
            .doc(widget.babyId)
            .collection('fever_records')
            .orderBy('dateTime', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final allDocs = snapshot.data!.docs;
          Map<String, dynamic>? lastData = allDocs.isNotEmpty ? allDocs.first.data() as Map<String, dynamic> : null;

          // --- GRAFİK İÇİN SADECE SON 24 SAAT FİLTRESİ ---
          DateTime dayAgo = DateTime.now().subtract(const Duration(hours: 24));
          List<DocumentSnapshot> last24HoursDocs = allDocs.where((doc) {
            DateTime dt = DateTime.parse(doc['dateTime']);
            return dt.isAfter(dayAgo);
          }).toList().reversed.toList();

          double avg = 0;
          if (last24HoursDocs.isNotEmpty) {
            double total = last24HoursDocs.fold(0, (sum, doc) => sum + (double.tryParse(doc['degree'].toString()) ?? 0));
            avg = total / last24HoursDocs.length;
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildMeasurementCircle(lastData),
                const SizedBox(height: 30),
                // Grafik sadece son 24 saati kullanır
                _build24HourChartCard(last24HoursDocs, avg),
                const SizedBox(height: 30),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22),
                  child: Align(alignment: Alignment.centerLeft, child: Text("Geçmiş Ölçümler", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                ),
                // Liste tüm verileri (allDocs) gösterir
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  itemCount: allDocs.length,
                  itemBuilder: (context, index) {
                    final data = allDocs[index].data() as Map<String, dynamic>;
                    return _buildMeasurementCard(data, allDocs[index].id);
                  },
                ),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        backgroundColor: const Color(0xFF00D18B),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFFF8A9E),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Ana Sayfa"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Randevular"),
          BottomNavigationBarItem(icon: Icon(Icons.local_fire_department), label: "Ateş"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }

  Widget _buildMeasurementCircle(Map<String, dynamic>? lastData) {
    double deg = double.tryParse(lastData?['degree']?.toString() ?? "0") ?? 0.0;
    final status = getStatusInfo(deg);
    return Center(
      child: Container(
        width: 180, height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle, color: Colors.white,
          boxShadow: [BoxShadow(color: status['color'].withOpacity(0.15), blurRadius: 30, spreadRadius: 5)],
          border: Border.all(color: status['color'].withOpacity(0.1), width: 10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Son Ölçüm", style: TextStyle(color: Colors.grey, fontSize: 14)),
            Text(lastData != null ? "$deg°C" : "--", style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: status['color'])),
            if(lastData != null) Text(getTimeAgo(lastData['dateTime']), style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _build24HourChartCard(List<DocumentSnapshot> docs, double avg) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Son 24 Saat Analizi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              if(avg > 0) Text("Ort: ${avg.toStringAsFixed(1)}°C", style: const TextStyle(color: Color(0xFF00D18B), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(height: 120, width: double.infinity, child: docs.length < 2 ? const Center(child: Text("Son 24 saatte yeterli veri yok")) : CustomPaint(painter: SmoothFeverChartPainter(docs))),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("24 sa önce", style: TextStyle(fontSize: 10, color: Colors.grey)),
              const Text("Şimdi", style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMeasurementCard(Map<String, dynamic> data, String id) {
    DateTime dt = DateTime.parse(data['dateTime']);
    double deg = double.tryParse(data['degree']?.toString() ?? "0") ?? 0.0;
    final status = getStatusInfo(deg);
    String? note = data['note'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFF5F5F5))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: status['color'].withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
            child: Text("$deg°", style: TextStyle(color: status['color'], fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(DateFormat('HH:mm').format(dt), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(width: 8),
                    _smallStatusBadge(status),
                  ],
                ),
                Text(DateFormat('dd MMMM yyyy').format(dt), style: const TextStyle(color: Colors.grey, fontSize: 11)),
                if (note != null && note.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(note, style: TextStyle(color: Colors.grey[700], fontSize: 13, fontStyle: FontStyle.italic)),
                ],
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => _deleteRecord(id)),
        ],
      ),
    );
  }

  Widget _smallStatusBadge(Map<String, dynamic> status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: status['color'].withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
      child: Text(status['label'].toUpperCase(), style: TextStyle(color: status['color'], fontSize: 7, fontWeight: FontWeight.bold)),
    );
  }

  void _deleteRecord(String id) {
    FirebaseFirestore.instance.collection('babies').doc(widget.babyId).collection('fever_records').doc(id).delete();
  }

  /*void _showAddDialog() {
    final TextEditingController degC = TextEditingController();
    final TextEditingController noteC = TextEditingController();
    DateTime sDate = DateTime.now();
    TimeOfDay sTime = TimeOfDay.now();
    showDialog(context: context, builder: (context) => StatefulBuilder(builder: (context, setDS) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Ölçüm Kaydet"),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: degC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Derece", prefixIcon: Icon(Icons.thermostat))),
          const SizedBox(height: 10),
          ListTile(leading: const Icon(Icons.calendar_today), title: Text(DateFormat('dd.MM.yyyy').format(sDate)), onTap: () async { DateTime? p = await showDatePicker(context: context, initialDate: sDate, firstDate: DateTime(2022), lastDate: DateTime.now()); if (p != null) setDS(() => sDate = p); }),
          ListTile(leading: const Icon(Icons.access_time), title: Text(sTime.format(context)), onTap: () async { TimeOfDay? t = await showTimePicker(context: context, initialTime: sTime); if (t != null) setDS(() => sTime = t); }),
          TextField(controller: noteC, decoration: const InputDecoration(labelText: "Not (Opsiyonel)", prefixIcon: Icon(Icons.note_add))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(onPressed: () { if (degC.text.isNotEmpty) { DateTime finalDT = DateTime(sDate.year, sDate.month, sDate.day, sTime.hour, sTime.minute); FirebaseFirestore.instance.collection('babies').doc(widget.babyId).collection('fever_records').add({ 'degree': degC.text, 'note': noteC.text, 'dateTime': finalDT.toIso8601String(), 'createdAt': FieldValue.serverTimestamp() }); Navigator.pop(context); } }, child: const Text("Kaydet"))
        ],
      );
    }));
  }*/
  void _showAddDialog() {
    final TextEditingController degC = TextEditingController();
    final TextEditingController noteC = TextEditingController();
    DateTime sDate = DateTime.now();
    TimeOfDay sTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDS) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text("Ölçüm Kaydet"),
      
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: degC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Derece",
                      prefixIcon: Icon(Icons.thermostat),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(DateFormat('dd.MM.yyyy').format(sDate)),
                    onTap: () async {
                      DateTime? p = await showDatePicker(
                        context: context,
                        initialDate: sDate,
                        firstDate: DateTime(2022),
                        lastDate: DateTime.now(),
                      );
                      if (p != null) setDS(() => sDate = p);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text(sTime.format(context)),
                    onTap: () async {
                      TimeOfDay? t = await showTimePicker(
                        context: context,
                        initialTime: sTime,
                      );
                      if (t != null) setDS(() => sTime = t);
                    },
                  ),
                  TextField(
                    controller: noteC,
                    decoration: const InputDecoration(
                      labelText: "Not (Opsiyonel)",
                      prefixIcon: Icon(Icons.note_add),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("İptal"),
              ),
              ElevatedButton(
                onPressed: () {
                  if (degC.text.isNotEmpty) {
                    DateTime finalDT = DateTime(
                        sDate.year, sDate.month, sDate.day,
                        sTime.hour, sTime.minute
                    );
                    FirebaseFirestore.instance
                        .collection('babies')
                        .doc(widget.babyId)
                        .collection('fever_records')
                        .add({
                      'degree': degC.text,
                      'note': noteC.text,
                      'dateTime': finalDT.toIso8601String(),
                      'createdAt': FieldValue.serverTimestamp()
                    });
                    Navigator.pop(context);
                  }
                },
                child: const Text("Kaydet"),
              )
            ],
          );
        },
      ),
    );
  }
}

class SmoothFeverChartPainter extends CustomPainter {
  final List<DocumentSnapshot> docs;
  SmoothFeverChartPainter(this.docs);

  @override
  void paint(Canvas canvas, Size size) {
    if (docs.length < 2) return;

    final paint = Paint()
      ..color = const Color(0xFF00D18B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF00D18B).withOpacity(0.4), Colors.transparent],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

    final path = Path();
    final fillPath = Path();
    double stepX = size.width / (docs.length - 1);

    List<Offset> points = [];
    for (int i = 0; i < docs.length; i++) {
      var data = docs[i].data() as Map<String, dynamic>;
      double deg = double.tryParse(data['degree'].toString()) ?? 36.5;
      double y = size.height - ((deg - 35) / (41 - 35) * size.height);
      points.add(Offset(i * stepX, y.clamp(0, size.height)));
    }

    path.moveTo(points[0].dx, points[0].dy);
    fillPath.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      var p1 = points[i];
      var p2 = points[i + 1];
      var controlPoint1 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p1.dy);
      var controlPoint2 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p2.dy);

      path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p2.dx, p2.dy);
      fillPath.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p2.dx, p2.dy);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    for (var p in points) {
      canvas.drawCircle(p, 4, Paint()..color = Colors.white);
      canvas.drawCircle(p, 3, Paint()..color = const Color(0xFF00D18B));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}