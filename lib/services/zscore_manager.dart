import 'dart:convert';
import 'package:flutter/services.dart';

enum MeasurementType { weight, height, head }

// Şablon (Model) - (JSON yapılarının aynı olduğunu varsayıyoruz)
class ZScoreData {
  final int month;
  final double sd2neg; // Alt sınır (-2 SD)
  final double sd0;    // İdeal (Medyan)
  final double sd2;    // Üst sınır (+2 SD)

  ZScoreData({required this.month, required this.sd2neg, required this.sd0, required this.sd2});

  factory ZScoreData.fromJson(Map<String, dynamic> json) {
    // JSON dosyasındaki key isimlerinin (sd2neg, sd0 vs.)
    // tüm dosyalarda (boy, kilo, baş) aynı olduğundan emin olmalısın.
    return ZScoreData(
      month: json['month'],
      sd2neg: json['sd2neg'].toDouble(),
      sd0: json['sd0'].toDouble(),
      sd2: json['sd2'].toDouble(),
    );
  }
}

// Okuyucu (Fonksiyon)
// Artık 'type' parametresi de alıyor
Future<List<ZScoreData>> loadZScoreData(String gender, MeasurementType type) async {
  String fileName;
  String folderName;
  String g = gender.toLowerCase();
  bool isGirl = (g == 'kız' || g == 'girl');

  // 1. Klasör ve Dosya Seçimi
  switch (type) {
    case MeasurementType.weight:
      folderName = 'weight_for_age';
      fileName = isGirl ? 'girls_weight_zscores.json' : 'boys_weight_zscores.json';
      break;

    case MeasurementType.height:
      folderName = 'Length_for_age'; // Klasör adı (senin projendekiyle eşleşmeli)
      fileName = isGirl ? 'girls_length_zscores.json' : 'boys_length_zscores.json';
      break;

    case MeasurementType.head:
      folderName = 'Head_for_age'; // Klasör adı
      fileName = isGirl ? 'girls_head_zscores.json' : 'boys_head_zscores.json';
      break;
  }

  try {
    // Dinamik yol oluşturma
    final String path = 'assets/who/$folderName/$fileName';
    final String jsonString = await rootBundle.loadString(path);
    final List<dynamic> jsonResponse = json.decode(jsonString);

    return jsonResponse.map((data) => ZScoreData.fromJson(data)).toList();
  } catch (e) {
    // Hata durumunda konsola detaylı bilgi basar
    throw Exception("Dosya okunamadı! Yol: assets/who/$folderName/$fileName \nHata: $e");
  }
}