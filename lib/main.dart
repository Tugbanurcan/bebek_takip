import 'package:flutter/material.dart';
import 'splash_screen.dart'; // Splash dosyasını içe aktarıyoruz
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. Bunu ekle
import 'firebase_options.dart'; // 2. Yeni oluşan dosyayı ekle
import 'package:flutter_gemini/flutter_gemini.dart';


void main() async {

  // Gemini'yi başlat
  Gemini.init(apiKey: const String.fromEnvironment('GEMINI_API_KEY'));
  // 1. Flutter'ın başlangıç ayarlarını garantiye al
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Firebase'i yapılandırma dosyasıyla başlat
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Uygulamayı çalıştır
  runApp(const BabyHealthApp());
}

class BabyHealthApp extends StatelessWidget {
  const BabyHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BabyHealth Tracker',

      // --- HATA ÇÖZÜMÜ İÇİN KRİTİK AYARLAR ---
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('tr', 'TR'), // Uygulamayı Türkçe yapar
        Locale('en', 'US'),
      ],
      theme: ThemeData(
        // Uygulamanın ana renk paleti (Görseldeki pembe tonu)
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8A9E)),
        useMaterial3: true,
        fontFamily: 'sans-serif', // Varsa özel fontunuzu buraya yazın
      ),
      home: const SplashScreen(), // Uygulama Splash ile başlar
    );
  }
}