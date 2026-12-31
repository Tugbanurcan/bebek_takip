import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Firebase giriş işlemleri için
import 'baby_list_screen.dart';
import 'register_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Kullanıcının yazdığı metinleri kontrol etmek için
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false; // Giriş yapılırken bekleme efekti için

  // GİRİŞ KONTROL FONKSİYONU
  Future<void> _login() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    // 1. Boş Alan Kontrolü
    if (email.isEmpty || password.isEmpty) {
      _showErrorSnackBar("Lütfen e-posta ve şifre alanlarını doldurun!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Firebase ile Karşılaştırma (Email ve Şifre doğru mu?)
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 3. Giriş başarılıysa yönlendir
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BabyListScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      // 4. Hata Yönetimi (Yanlış şifre, kullanıcı yok vb.)
      String errorMsg = "Giriş başarısız.";
      if (e.code == 'user-not-found') {
        errorMsg = "Bu e-posta ile kayıtlı bir hesap bulunamadı.";
      } else if (e.code == 'wrong-password') {
        errorMsg = "Şifreniz hatalı, lütfen tekrar deneyin.";
      } else if (e.code == 'invalid-email') {
        errorMsg = "Geçersiz bir e-posta formatı girdiniz.";
      }
      _showErrorSnackBar(errorMsg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFC1CC),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),
            // Üstteki ikon kutusu
            Container(
              width: 280,
              height: 250,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFF6B8E8E),
              ),
              child: const Icon(Icons.child_friendly, size: 80, color: Colors.white70),
            ),
            const SizedBox(height: 30),
            // Beyaz Giriş Alanı
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(30, 40, 30, 50),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  const Text("Hoş Geldiniz", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Text("Bebeğinizin gelişimini sevgiyle takip edin", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 35),

                  // E-posta Girişi
                  _buildInput("E-posta Adresi", "anne@ornek.com", Icons.email_outlined, controller: _emailController),
                  const SizedBox(height: 20),

                  // Şifre Girişi
                  _buildInput("Şifre", "********", Icons.lock_outline, isPassword: true, controller: _passwordController),



                  // GİRİŞ BUTONU
                  ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8A9E),
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Giriş Yap", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),


                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Hesabınız yok mu? "),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterPage()));
                        },
                        child: const Text("Kayıt Ol", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String label, String hint, IconData icon, {bool isPassword = false, required TextEditingController controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller, // Kontrolcüyü bağladık
          obscureText: isPassword,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.grey),
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF8F9FA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialBtn(String title, IconData icon) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, color: Colors.black),
      label: Text(title, style: const TextStyle(color: Colors.black)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        side: const BorderSide(color: Color(0xFFEEEEEE)),
      ),
    );
  }
}