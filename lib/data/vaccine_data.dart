// Model yapısı (Verinin şablonu)
class AsiDonemi {
  final int ay; // Hangi ayda yapılacağı (Sıralama ve kontrol için)
  final String donemAdi; // Ekranda görünecek başlık
  final List<String> asilar; // O dönemin aşıları

  const AsiDonemi({
    required this.ay,
    required this.donemAdi,
    required this.asilar,
  });
}

// Sabit Veri Listesi
class AsiTakvimiData {
  static const List<AsiDonemi> liste = [

    AsiDonemi(
      ay: 1,
      donemAdi: "1. Ayın Sonu",
      asilar: ["Hep-B (Hepatit B - 2. Doz)"],
    ),
    AsiDonemi(
      ay: 2,
      donemAdi: "2. Ayın Sonu",
      asilar: [
        "BCG (Verem)",
        "KPA (Zatürre - 1. Doz)",
        "DaBT-İPA-Hib-HepB (5'li Karma - 1. Doz)"
      ],
    ),
    AsiDonemi(
      ay: 4,
      donemAdi: "4. Ayın Sonu",
      asilar: [
        "KPA (Zatürre - 2. Doz)",
        "DaBT-İPA-Hib-HepB (5'li Karma - 2. Doz)"
      ],
    ),
    AsiDonemi(
      ay: 6,
      donemAdi: "6. Ayın Sonu",
      asilar: [
        "DaBT-İPA-Hib-HepB (5'li Karma - 3. Doz)",
        "OPA (Çocuk Felci)"
      ],
    ),
    AsiDonemi(
      ay: 12,
      donemAdi: "12. Ayın Sonu",
      asilar: [
        "KPA (Zatürre - Pekiştirme)",
        "KKK (Kızamık-Kızamıkçık-Kabakulak)",
        "Suçiçeği"
      ],
    ),
    AsiDonemi(
      ay: 18,
      donemAdi: "18. Ayın Sonu",
      asilar: [
        "DaBT-İPA-Hib-HepB (5'li Karma - Pekiştirme)",
        "OPA (Çocuk Felci - 2. Doz)",
        "Hep-A (Hepatit A - 1. Doz)"
      ],
    ),
    AsiDonemi(
      ay: 24,
      donemAdi: "24. Ayın Sonu",
      asilar: ["Hep-A (Hepatit A - 2. Doz)"],
    ),
    AsiDonemi(
      ay: 48,
      donemAdi: "48. Ay (4 Yaş)",
      asilar: [
        "KKK (Pekiştirme)",
        "DaBT-İPA (4'lü Karma - Pekiştirme)"
      ],
    ),

  ];
}