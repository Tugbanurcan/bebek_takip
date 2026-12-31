import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'data/milestone_data.dart'; // Yukarıdaki data dosyasını import et

class MilestoneScreen extends StatefulWidget {
  final String babyId;
  final int currentAgeMonths; // Bebeğin şu anki yaşı (Örn: 5)

  const MilestoneScreen({
    super.key,
    required this.babyId,
    required this.currentAgeMonths,
  });

  @override
  State<MilestoneScreen> createState() => _MilestoneScreenState();
}

class _MilestoneScreenState extends State<MilestoneScreen> {
  late int targetMonth;
  late List<String> questions;

  @override
  void initState() {
    super.initState();
    // Bebeğin yaşına uygun hedef ayı buluyoruz
    targetMonth = MilestoneData.getTargetMonth(widget.currentAgeMonths);
    questions = MilestoneData.masterList[targetMonth] ?? [];
  }

  // İşaretleme yapıldığında Firebase'i güncelleyen fonksiyon
  Future<void> _toggleMilestone(int index, bool currentValue, List<dynamic> currentList) async {
    final docRef = FirebaseFirestore.instance
        .collection('babies')
        .doc(widget.babyId)
        .collection('milestones')
        .doc('month_$targetMonth'); // Örn: month_6

    List<int> updatedList = List<int>.from(currentList);

    if (currentValue) {
      // Eğer zaten işaretliyse kaldır
      updatedList.remove(index);
    } else {
      // İşaretli değilse ekle
      updatedList.add(index);
    }

    // Veritabanına yaz
    await docRef.set({
      'completedIndices': updatedList,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0), // Tasarımdaki açık krem/turuncu arka plan
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.black87),
        title: const Text(
          "Bebek Dönüm Noktaları",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings, color: Colors.black87))
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('babies')
            .doc(widget.babyId)
            .collection('milestones')
            .doc('month_$targetMonth')
            .snapshots(),
        builder: (context, snapshot) {
          // Firebase'den tamamlananların listesini alıyoruz
          List<dynamic> completedList = [];
          if (snapshot.hasData && snapshot.data!.exists) {
            completedList = snapshot.data!.get('completedIndices') ?? [];
          }

          int completedCount = completedList.length;
          int totalCount = questions.length;
          double progress = totalCount == 0 ? 0 : completedCount / totalCount;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // --- ÜST KART (İlerleme Durumu) ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(color: Colors.orange.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                    ],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 10,
                              backgroundColor: Colors.grey.shade100,
                              color: Colors.orange, // Tasarımdaki turuncu renk
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                "$targetMonth.",
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                              ),
                              const Text("AY", style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          // Küçük yıldız ikonu (dekoratif)
                          Positioned(
                            bottom: 0,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.star, color: Colors.white, size: 20),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "$targetMonth. Ay İlerlemesi",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "$completedCount/$totalCount Tamamlandı",
                          style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // --- BAŞLIK ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Kontrol Listesi",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                        onPressed: () {},
                        child: const Text("Tümünü Gör", style: TextStyle(color: Colors.orange))
                    )
                  ],
                ),

                const SizedBox(height: 10),

                // --- LİSTE ELEMANLARI ---
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    bool isCompleted = completedList.contains(index);
                    return _buildMilestoneItem(
                      text: questions[index],
                      isCompleted: isCompleted,
                      onTap: () => _toggleMilestone(index, isCompleted, completedList),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // --- ALT BİLGİ KARTI ---
                if (progress > 0)
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Colors.orange, Colors.deepOrangeAccent]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.emoji_events, color: Colors.white),
                        ),
                        const SizedBox(width: 15),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Harika Gidiyorsun!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              Text("Bebeğin her geçen gün yeni şeyler öğreniyor.", style: TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMilestoneItem({required String text, required bool isCompleted, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isCompleted ? Border.all(color: Colors.green.withOpacity(0.3)) : null,
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? Colors.green.shade100 : Colors.grey.shade100,
                border: Border.all(
                    color: isCompleted ? Colors.green : Colors.grey.shade300,
                    width: 2
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 18, color: Colors.green)
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isCompleted ? Colors.black54 : Colors.black87,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (isCompleted)
                    const Text("Tamamlandı", style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold))
                  else
                    const Text("Henüz yapılmadı", style: TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}