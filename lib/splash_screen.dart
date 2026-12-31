import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // 3 saniye bekleyip Login ekranına geçiş yapar
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7), // Çok açık pembe arka plan
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Alanı
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.05),
                    blurRadius: 20,
                    spreadRadius: 10,
                  )
                ],
              ),
              child: const Icon(Icons.face_retouching_natural, size: 60, color: Color(0xFFFF8A9E)),
            ),
            const SizedBox(height: 25),
            const Text(
              "BabyHealth Tracker",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A)),
            ),
            const SizedBox(height: 5),
            const Text(
              "AKILLI BEBEK TAKİBİ",
              style: TextStyle(fontSize: 12, letterSpacing: 2, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}