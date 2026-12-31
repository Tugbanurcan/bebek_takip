import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:bebek_takip/data/vaccine_data.dart';
import 'package:bebek_takip/data/milestone_data.dart';

class BabyHealthChat extends StatefulWidget {
  final String babyId;
  final String babyName;
  final String birthDate;

  const BabyHealthChat({
    Key? key,
    required this.babyId,
    required this.babyName,
    required this.birthDate,
  }) : super(key: key);

  @override
  State<BabyHealthChat> createState() => _BabyHealthChatState();
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class _BabyHealthChatState extends State<BabyHealthChat> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Gemini gemini = Gemini.instance;
  bool _isLoading = false;

  // RAG için veri cache
  Map<String, dynamic>? _babyData;
  String? _cachedContext;

  @override
  void initState() {
    super.initState();
    _loadBabyData();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    setState(() {
      _messages.add(ChatMessage(
        text: "Merhaba! 👋 Ben ${widget.babyName}'in kişisel sağlık asistanıyım. "
            "Aşı takviminiz, gelişim hedefleriniz ve sağlık geçmişiniz hakkında "
            "size bilgiler verebilirim. Nasıl yardımcı olabilirim?",
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
  }

  // Firebase'den Bebek Verilerini Çek
  Future<void> _loadBabyData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('babies')
          .doc(widget.babyId)
          .get();

      if (doc.exists) {
        _babyData = doc.data();

        // Alt koleksiyonları da çek
        final appointments = await FirebaseFirestore.instance
            .collection('babies')
            .doc(widget.babyId)
            .collection('appointments')
            .get();

        final feverRecords = await FirebaseFirestore.instance
            .collection('babies')
            .doc(widget.babyId)
            .collection('fever_records')
            .orderBy('dateTime', descending: true)
            .limit(5)
            .get();

        final healthRecords = await FirebaseFirestore.instance
            .collection('babies')
            .doc(widget.babyId)
            .collection('healthRecords')
            .orderBy('date', descending: true)
            .limit(5)
            .get();

        // Veriyi birleştir
        _babyData!['appointments'] = appointments.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList();
        _babyData!['fever_records'] = feverRecords.docs
            .map((d) => d.data())
            .toList();
        _babyData!['health_records'] = healthRecords.docs
            .map((d) => d.data())
            .toList();

        // Context'i oluştur
        _cachedContext = _buildRAGContext();
      }
    } catch (e) {
      print('Veri yükleme hatası: $e');
      // Veri yoksa bile devam et
      _babyData = {};
    }
  }

  // Context Oluştur
  String _buildRAGContext() {
    String babyAge = _calculateBabyAge();
    int ageMonths = _calculateAgeInMonths();

    // Son sağlık kayıtları
    String healthSummary = "";
    if (_babyData != null && _babyData!['health_records'] != null) {
      final records = _babyData!['health_records'] as List;
      if (records.isNotEmpty) {
        final latest = records.first;
        healthSummary = """
SON SAĞLIK KAYDI:
- Tarih: ${latest['date'] ?? 'Bilinmiyor'}
- Kilo: ${latest['weight'] ?? '---'} kg
- Boy: ${latest['height'] ?? '---'} cm
- Baş Çevresi: ${latest['headCircumference'] ?? '---'} cm
""";
      }
    }

    // Ateş kayıtları
    String feverSummary = "";
    if (_babyData != null && _babyData!['fever_records'] != null) {
      final records = _babyData!['fever_records'] as List;
      if (records.isNotEmpty) {
        feverSummary = "\n\nSON ATEŞ KAYITLARI:\n";
        for (var record in records.take(3)) {
          feverSummary += "- ${record['degree']}°C (${record['dateTime']})\n";
        }
      }
    }

    // Randevular
    String appointmentSummary = "";
    if (_babyData != null && _babyData!['appointments'] != null) {
      final appointments = _babyData!['appointments'] as List;
      if (appointments.isNotEmpty) {
        appointmentSummary = "\n\nPLANLANAN RANDEVULAR:\n";
        for (var app in appointments) {
          appointmentSummary += "- ${app['title']} (${app['status']})\n";
        }
      }
    }

    // Aşı bilgisi (vaccine_data.dart'dan)
    String vaccineInfo = _getVaccineInfoForAge(ageMonths);

    // Gelişim hedefleri (milestone_data.dart'dan)
    String milestoneInfo = _getMilestoneInfoForAge(ageMonths);

    return """
=== ${widget.babyName}'NIN KİŞİSEL SAĞLIK PROFİLİ ===

TEMEL BİLGİLER:
- İsim: ${widget.babyName}
- Yaş: $babyAge ($ageMonths ay)
- Doğum Tarihi: ${widget.birthDate}

$healthSummary
$feverSummary
$appointmentSummary

=== AŞI TAKVİMİ BİLGİSİ ===
$vaccineInfo

=== GELİŞİM HEDEFLERİ ===
$milestoneInfo

NOT: Bu bilgiler bebeğin yaşına göre hazırlanmıştır.
""";
  }

  // vaccine_data.dart'dan aşı bilgilerini al
  String _getVaccineInfoForAge(int ageMonths) {
    StringBuffer result = StringBuffer();

    // Geçmiş aşılar
    List<AsiDonemi> pastVaccines = [];
    AsiDonemi? currentVaccine;
    AsiDonemi? nextVaccine;

    for (var vaccine in AsiTakvimiData.liste) {
      if (vaccine.ay < ageMonths) {
        pastVaccines.add(vaccine);
      } else if (vaccine.ay == ageMonths) {
        currentVaccine = vaccine;
      } else if (nextVaccine == null) {
        nextVaccine = vaccine;
      }
    }

    // Şu anki aşı
    if (currentVaccine != null) {
      result.writeln("🔔 ŞİMDİ (${currentVaccine.donemAdi}):");
      for (var asi in currentVaccine.asilar) {
        result.writeln("  • $asi");
      }
      result.writeln();
    }

    // Bir sonraki aşı
    if (nextVaccine != null) {
      result.writeln("📅 GELECEK (${nextVaccine.donemAdi}):");
      for (var asi in nextVaccine.asilar) {
        result.writeln("  • $asi");
      }
      result.writeln();
    }

    // Son 2 tamamlanan aşı
    if (pastVaccines.isNotEmpty) {
      result.writeln("✅ Tamamlanan Son Aşılar:");
      for (var vaccine in pastVaccines.reversed.take(2)) {
        result.writeln("  • ${vaccine.donemAdi}");
      }
    }

    if (result.isEmpty) {
      return "Aşı takvimi tamamlandı. 🎉";
    }

    return result.toString();
  }

  // milestone_data.dart'dan gelişim hedeflerini al
  String _getMilestoneInfoForAge(int ageMonths) {
    int targetMonth = MilestoneData.getTargetMonth(ageMonths);
    List<String>? milestones = MilestoneData.masterList[targetMonth];

    if (milestones == null || milestones.isEmpty) {
      return "Bu yaş için gelişim hedefi bulunamadı.";
    }

    StringBuffer result = StringBuffer();
    result.writeln("🎯 $targetMonth. Ay Beklenen Gelişimler:");

    for (var milestone in milestones.take(5)) {
      result.writeln("  • $milestone");
    }

    // Bir sonraki hedefleri de göster
    List<int> sortedKeys = MilestoneData.masterList.keys.toList()..sort();
    int currentIndex = sortedKeys.indexOf(targetMonth);

    if (currentIndex >= 0 && currentIndex < sortedKeys.length - 1) {
      int nextMonth = sortedKeys[currentIndex + 1];
      List<String>? nextMilestones = MilestoneData.masterList[nextMonth];

      if (nextMilestones != null && nextMilestones.isNotEmpty) {
        result.writeln("\n📍 $nextMonth. Ay Hedefleri:");
        for (var milestone in nextMilestones.take(2)) {
          result.writeln("  • $milestone");
        }
      }
    }

    return result.toString();
  }

  // Yaşı ay cinsinden hesapla
  int _calculateAgeInMonths() {
    try {
      var parts = widget.birthDate.split('.');
      var birthDate = DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
      var now = DateTime.now();

      int years = now.year - birthDate.year;
      int months = now.month - birthDate.month;
      int days = now.day - birthDate.day;

      if (days < 0) {
        months -= 1;
      }
      if (months < 0) {
        years -= 1;
        months += 12;
      }

      return (years * 12) + months;
    } catch (e) {
      return 0;
    }
  }

  // Yaşı string olarak hesapla
  String _calculateBabyAge() {
    int totalMonths = _calculateAgeInMonths();

    if (totalMonths == 0) {
      try {
        var parts = widget.birthDate.split('.');
        var birthDate = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
        var now = DateTime.now();
        var diffDays = now.difference(birthDate).inDays;
        return "$diffDays günlük";
      } catch (e) {
        return "yeni doğan";
      }
    } else if (totalMonths < 12) {
      return "$totalMonths aylık";
    } else {
      int years = totalMonths ~/ 12;
      int remainingMonths = totalMonths % 12;
      if (remainingMonths == 0) {
        return "$years yaşında";
      } else {
        return "$years yaş $remainingMonths ay";
      }
    }
  }

  // Mesaj Gönder
  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      // Sistem promptu
      String systemPrompt = """
Sen uzman bir bebek sağlığı asistanısın. ${widget.babyName} adlı bebeğin sağlık danışmanısın.

KRİTİK KURALLAR:
1. Aşağıdaki bebek bilgilerine ve yaşına göre cevap ver
2. Genel bebek sağlığı bilginle bebeğin özel durumunu birleştir
3. Acil durumlarda (yüksek ateş, nefes darlığı, inatçı kusma) MUTLAKA doktora yönlendir
4. Kesinlikle tanı koyma, sadece bilgilendirme yap
5. Kısa, net ve öz cevaplar ver (maksimum 4-5 cümle)
6. Emoji kullan (👶 🍼 💉 🩺 ⚠️ ✅)
7. Eğer kayıtlarda bilgi varsa kayıtlardan bahset, yoksa genel bilgi ver

ÖNEMLİ: Kullanıcı "aşılarım", "gelişimim" gibi sorular sorarsa hem genel bilgiyi hem de 
bebeğin yaşına özel bilgiyi ver. Kayıtlarda veri varsa onu da ekle.
""";

      // Context'i ekle
      String ragContext = _cachedContext ?? _buildRAGContext();

      // Tam prompt
      String fullPrompt = """
$systemPrompt

$ragContext

--- KULLANICI SORUSU ---
Kullanıcı: $text

Asistan (Kısa ve öz cevap ver):
""";

      // Gemini'ye gönder
      final response = await gemini.text(fullPrompt);

      String assistantMessage = response?.output ?? "Üzgünüm, bir hata oluştu. 😔";

      setState(() {
        _messages.add(ChatMessage(
          text: assistantMessage,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: "⚠️ Bağlantı hatası: Lütfen internet bağlantınızı kontrol edin.",
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3142)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Colors.purpleAccent,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI Sağlık Asistanı',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  Text(
                    '${widget.babyName} - ${_calculateBabyAge()}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.grey),
            onPressed: _loadBabyData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Mesaj Listesi
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isLoading) {
                  return _buildLoadingIndicator();
                }

                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),

          // Input Alanı
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
        message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Colors.purpleAccent,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!message.isUser)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 4, left: 4),
                    child: Text(
                      'AI Asistan',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: message.isUser
                        ? const Color(0xFFFF8A9E)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : const Color(0xFF2D3142),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                  child: Text(
                    _formatTime(message.timestamp),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFFF8A9E).withOpacity(0.2),
              child: const Icon(
                Icons.person,
                color: Color(0xFFFF8A9E),
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.purpleAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy,
              color: Colors.purpleAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.purpleAccent.withOpacity(0.5),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Düşünüyorum...',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F7),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Örn: Aşılarım ne zaman? 💉',
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    border: InputBorder.none,
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: _sendMessage,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purpleAccent, Colors.purple],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purpleAccent.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                onPressed: () => _sendMessage(_controller.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}