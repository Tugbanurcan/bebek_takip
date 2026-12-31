import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddVaccineModal extends StatefulWidget {
  final String babyId;

  const AddVaccineModal({Key? key, required this.babyId}) : super(key: key);

  @override
  State<AddVaccineModal> createState() => _AddVaccineModalState();
}

class _AddVaccineModalState extends State<AddVaccineModal> {
  final TextEditingController _nameController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  // Tarih seçici fonksiyonu
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('tr', 'TR'), // Türkçe takvim
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Kaydetme Fonksiyonu
  Future<void> _saveVaccine() async {
    if (_nameController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);

    try {
      String vaccineName = _nameController.text.trim();

      // Firebase'e kaydet
      await FirebaseFirestore.instance
          .collection('babies')
          .doc(widget.babyId)
          .collection('vaccinations')
          .doc(vaccineName) // Aşının adını ID yapıyoruz
          .set({
        'vaccineName': vaccineName,
        'completedDate': Timestamp.fromDate(_selectedDate),
        'isCompleted': true,
        'isCustom': true, // Bunun sonradan eklenen özel bir aşı olduğunu belirtelim
      });

      // İşlem bitince pencereyi kapat
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Aşı başarıyla eklendi! ✅")),
        );
      }
    } catch (e) {
      print("Hata: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Klavye açılınca ekranı yukarı itmesi için Padding
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // İçerik kadar yer kapla
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık ve Kapatma Çizgisi
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 20),
          const Text("Özel Aşı Ekle", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
          const SizedBox(height: 5),
          const Text("Listede olmayan bir aşıyı buradan ekleyebilirsiniz.", style: TextStyle(fontSize: 12, color: Colors.grey)),

          const SizedBox(height: 20),

          // Aşı Adı Girişi
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: "Aşı Adı",
              hintText: "Örn: Menenjit (Bexsero)",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: Color(0xFF80E0A7), width: 2),
              ),
              prefixIcon: const Icon(Icons.vaccines, color: Color(0xFF80E0A7)),
            ),
          ),

          const SizedBox(height: 15),

          // Tarih Seçimi
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.grey),
                  const SizedBox(width: 10),
                  Text(
                    "Yapılan Tarih: ${DateFormat('dd.MM.yyyy').format(_selectedDate)}",
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          // Kaydet Butonu
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveVaccine,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF80E0A7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("KAYDET", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}