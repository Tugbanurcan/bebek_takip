import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Firestore'a veri yazan kayıt fonksiyonu
  Future<void> _kayitOl() async {
    if (_formKey.currentState!.validate()) {
      try {
        // 1. Adım: Firebase Authentication'a kayıt (image_1bcee4'teki liste)
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // 2. Adım: Firestore'a veri yazma (image_1bd1c9'daki boşluğu doldurur)
        // users -> {userId} -> veriler
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid) // Authentication'daki ID ile aynı olmalı
            .set({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(), // Kayıt tarihi
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Kayıt başarılı!")),
        );

        // Başarılıysa geri dön
        Navigator.pop(context);

      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hata: ${e.message}"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFC1CC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 100),
            // Resim yerine sade logo/ikon
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              child: Icon(Icons.person_add, size: 50, color: Color(0xFFFF8A9E)),
            ),
            const SizedBox(height: 50),
            Container(
              padding: const EdgeInsets.all(30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text("Yeni Hesap Oluştur 💙",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 30),
                    _buildField("Ad Soyad", Icons.person_outline, _nameController),
                    const SizedBox(height: 20),
                    _buildField("E-mail", Icons.email_outlined, _emailController),
                    const SizedBox(height: 20),
                    _buildField("Şifre", Icons.lock_outline, _passwordController, isPass: true),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: _kayitOl,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8A9E),
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: const Text("Kayıt Ol", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, IconData icon, TextEditingController controller, {bool isPass = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isPass,
      validator: (v) => v!.isEmpty ? "Boş bırakılamaz" : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}