import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddDataScreen extends StatefulWidget {
  final String babyId;

  const AddDataScreen({super.key, required this.babyId});

  @override
  State<AddDataScreen> createState() => _AddDataScreenState();
}

class _AddDataScreenState extends State<AddDataScreen> {
  // Kontrolcüler
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _headController = TextEditingController();
  final TextEditingController _feverController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  // Tarih Değişkenleri
  late TextEditingController _dateController;
  DateTime _selectedDateTime = DateTime.now(); // Varsayılan: Bugün

  // Kaydı yapan kişi
  String _selectedUser = "Anne";
  final List<String> _users = ["Anne", "Baba", "Doktor", "Bakıcı"];

  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında tarih kutusu bugünün tarihiyle dolu gelir
    _dateController = TextEditingController(
      text: DateFormat('dd.MM.yyyy').format(_selectedDateTime),
    );
  }

  Future<void> _recordKaydet() async {
    // Boş kayıt kontrolü (Tarih dışında en az bir alan dolu olmalı)
    bool isAllEmpty = _weightController.text.trim().isEmpty &&
        _heightController.text.trim().isEmpty &&
        _headController.text.trim().isEmpty &&
        _feverController.text.trim().isEmpty &&
        _noteController.text.trim().isEmpty;

    if (isAllEmpty) {
      _showSnackBar("Lütfen en az bir ölçüm veya not giriniz.", isError: true);
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('babies')
          .doc(widget.babyId)
          .collection('healthRecords')
          .add({
        // SIRALAMA İÇİN KRİTİK: Timestamp formatında tarih
        'date': Timestamp.fromDate(_selectedDateTime),
        'dateDisplay': _dateController.text, // Gösterim için string hali

        'weight': _weightController.text.isNotEmpty ? _weightController.text : "---",
        'height': _heightController.text.isNotEmpty ? _heightController.text : "---",
        'head': _headController.text.isNotEmpty ? _headController.text : "---",
        'fever': _feverController.text.isNotEmpty ? _feverController.text : "---",
        'note': _noteController.text.trim(),
        'recordedBy': _selectedUser,
        'createdAt': FieldValue.serverTimestamp(), // Sistemsel kayıt zamanı
      });

      if (mounted) {
        Navigator.pop(context);
        _showSnackBar("Veriler başarıyla kaydedildi.");
      }
    } catch (e) {
      _showSnackBar("Hata oluştu: $e", isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text("Sağlık Verisi Ekle",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Kaydı Yapan Kişi"),
            _buildUserDropdown(),
            const SizedBox(height: 25),

            _buildLabel("Ölçüm Tarihi"),
            _buildDatePicker(),
            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(child: _buildTextField("Kilo (kg)", _weightController, Icons.monitor_weight, "0.0")),
                const SizedBox(width: 15),
                Expanded(child: _buildTextField("Boy (cm)", _heightController, Icons.straighten, "0")),
              ],
            ),
            const SizedBox(height: 20),

            _buildTextField("Baş Çevresi (cm)", _headController, Icons.face, "0.0"),
            const SizedBox(height: 20),

            _buildTextField("Ateş (°C)", _feverController, Icons.thermostat, "36.5"),
            const SizedBox(height: 20),

            _buildLabel("Notlar"),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: _inputStyle("Not ekleyin...", Icons.edit_note),
            ),
            const SizedBox(height: 35),

            ElevatedButton(
              onPressed: _recordKaydet,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8A9E),
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text("Kaydet",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET BİLEŞENLERİ ---

  Widget _buildDatePicker() {
    return TextField(
      controller: _dateController,
      readOnly: true,
      decoration: _inputStyle("Tarih Seçin", Icons.calendar_month),
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDateTime,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() {
            _selectedDateTime = picked;
            _dateController.text = DateFormat('dd.MM.yyyy').format(picked);
          });
        }
      },
    );
  }

  Widget _buildUserDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedUser,
          isExpanded: true,
          items: _users.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
          onChanged: (val) => setState(() => _selectedUser = val!),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: _inputStyle(hint, icon),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  InputDecoration _inputStyle(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFFFF8A9E), size: 20),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
    );
  }
}