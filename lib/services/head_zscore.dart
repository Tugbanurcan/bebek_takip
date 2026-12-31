import 'dart:convert';
import 'package:flutter/services.dart';

// Şablon (Model)
class ZScoreData {
  final int month;
  final double sd2neg;
  final double sd0;
  final double sd2;

  ZScoreData({required this.month, required this.sd2neg, required this.sd0, required this.sd2});

  factory ZScoreData.fromJson(Map<String, dynamic> json) {
    return ZScoreData(
      month: json['month'],
      sd2neg: json['sd2neg'].toDouble(),
      sd0: json['sd0'].toDouble(),
      sd2: json['sd2'].toDouble(),
    );
  }
}

// Okuyucu (Fonksiyon)
Future<List<ZScoreData>> loadZScoreData(String gender) async {
  String fileName;
  String g = gender.toLowerCase();

  // Dosya isimlerini klasördekiyle birebir eşliyoruz
  if (g == 'kız' || g == 'girl') {
    fileName = 'girls_weight_zscores.json';
  } else {
    fileName = 'boys_weight_zscores.json';
  }

  try {
    // Klasör yoluna 'weight_for_age' eklendi
    final String jsonString = await rootBundle.loadString('assets/who/Head_for_age/$fileName');
    final List<dynamic> jsonResponse = json.decode(jsonString);
    return jsonResponse.map((data) => ZScoreData.fromJson(data)).toList();
  } catch (e) {
    throw Exception("Dosya bulunamadı! Aranan yol: assets/who/weight_for_age/$fileName\nHata: $e");
  }
}
