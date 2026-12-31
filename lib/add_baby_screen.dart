import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class AddBabyScreen extends StatefulWidget {
  const AddBabyScreen({super.key});

  @override
  State<AddBabyScreen> createState() => _AddBabyScreenState();
}

class _AddBabyScreenState extends State<AddBabyScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  String _selectedGender = "";
  bool _isLoading = false;

  // Varsayılan Profil Resimleri
  final String _defaultBoyPath = "https://cdn-icons-png.flaticon.com/512/1151/1151608.png";
  final String _defaultGirlPath = "https://cdn-icons-png.flaticon.com/512/1151/1151614.png";

  Future<void> _bebekKaydet() async {
    if (_formKey.currentState!.validate() && _selectedGender.isNotEmpty) {
      setState(() => _isLoading = true);
      try {
        final String uid = FirebaseAuth.instance.currentUser!.uid;

        // Kullanıcı resim yüklemediyse cinsiyete göre default resmi ata
        String finalPhotoUrl = _selectedGender == "Erkek" ? _defaultBoyPath : _defaultGirlPath;

        await FirebaseFirestore.instance.collection('babies').add({
          'userId': uid,
          'name': _nameController.text.trim(),
          'birthDate': _dateController.text.trim(),
          'gender': _selectedGender,
          'photoUrl': finalPhotoUrl, // Varsayılan resim burada atanıyor
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Bebeğiniz başarıyla kaydedildi!")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hata oluştu: $e")),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    } else if (_selectedGender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen cinsiyet seçiniz!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Bebek Ekle", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF8A9E)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // --- Fotoğraf Seçim Alanı ---
              _buildPhotoPreview(),
              const SizedBox(height: 30),

              // --- Ad Soyad Girişi ---
              _buildLabel("Ad Soyad"),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration("Bebeğin adını girin", null),
                validator: (v) => v!.isEmpty ? "İsim boş olamaz" : null,
              ),
              const SizedBox(height: 25),

              // --- Doğum Tarihi ---
              _buildLabel("Doğum Tarihi"),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: _inputDecoration("GG/AA/YYYY", Icons.calendar_month),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    _dateController.text = DateFormat('dd.MM.yyyy').format(picked);
                  }
                },
              ),
              const SizedBox(height: 25),

              // --- Cinsiyet Seçimi ---
              _buildLabel("Cinsiyet"),
              Row(
                children: [
                  Expanded(child: _buildGenderCard("Erkek", Icons.male, "Erkek")),
                  const SizedBox(width: 15),
                  Expanded(child: _buildGenderCard("Kız", Icons.female, "Kız")),
                ],
              ),
              const SizedBox(height: 60),

              // --- Kaydet Butonu ---
              ElevatedButton(
                onPressed: _bebekKaydet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8A9E),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: const Text("Kaydet", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fotoğraf Önizleme Widget
  Widget _buildPhotoPreview() {
    String previewUrl = _selectedGender == "Erkek" ? _defaultBoyPath : _defaultGirlPath;
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 55,
              backgroundColor: const Color(0xFFF2F2F2),
              backgroundImage: NetworkImage(_selectedGender.isEmpty ? _defaultBoyPath : previewUrl),
              child: _selectedGender.isEmpty ? const Icon(Icons.person, size: 50, color: Colors.grey) : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFFF8A9E), shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text("Fotoğraf Ekle", style: TextStyle(color: Color(0xFFFF8A9E), fontWeight: FontWeight.bold)),
      ],
    );
  }

  // Cinsiyet Kartı Widget
  Widget _buildGenderCard(String label, IconData icon, String value) {
    bool isSelected = _selectedGender == value;
    Color color = value == "Erkek" ? Colors.blue : Colors.pink;

    return GestureDetector(
      onTap: () => setState(() => _selectedGender = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : Colors.grey.shade100, width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey.shade400, size: 30),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? color : Colors.grey)),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData? icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      filled: true,
      fillColor: const Color(0xFFF8F9FA),
      suffixIcon: icon != null ? Icon(icon, color: const Color(0xFFFF8A9E)) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 5),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ),
    );
  }
}