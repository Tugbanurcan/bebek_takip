import 'dart:convert';
import 'package:flutter/services.dart';

class WhoRecord {
  final int month;
  final double sd2neg; // Alt sınır
  final double sd0;    // İdeal
  final double sd2;    // Üst sınır

  WhoRecord({required this.month, required this.sd2neg, required this.sd0, required this.sd2});

  factory WhoRecord.fromJson(Map<String, dynamic> json) {
    return WhoRecord(
      month: json['month'],
      sd2neg: (json['sd2neg'] as num).toDouble(),
      sd0: (json['sd0'] as num).toDouble(),
      sd2: (json['sd2'] as num).toDouble(),
    );
  }
}

class WhoService {
  static final WhoService _instance = WhoService._internal();
  factory WhoService() => _instance;
  WhoService._internal();

  final Map<String, List<WhoRecord>> _cache = {};

  Future<WhoRecord?> getRecord({
    required String gender, // "Erkek" veya "Kız"
    required int month,
  }) async {
    // Firebase'den gelen cinsiyeti dosya ismine uygun hale getiriyoruz
    String genderKey = gender == "Erkek" ? "boy" : "girl";
    String fileName = "${genderKey}_weight_zscores.json";

    if (!_cache.containsKey(fileName)) {
      try {
        final String response = await rootBundle.loadString('assets/who/$fileName');
        final List<dynamic> data = json.decode(response);
        _cache[fileName] = data.map((e) => WhoRecord.fromJson(e)).toList();
      } catch (e) {
        return null;
      }
    }

    try {
      return _cache[fileName]!.firstWhere((e) => e.month == month);
    } catch (e) {
      // Eğer o ay bulunamazsa 0. ayı (doğum) döndür
      return _cache[fileName]?.first;
    }
  }
}