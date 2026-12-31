class MilestoneData {
  static final Map<int, List<String>> masterList = {
    2: [
      "Konuşulduğunda veya kucağa alındığında sakinleşir",
      "Yüzünüze bakar",
      "Sizi görünce mutlu olur",
      "Siz konuşunca veya gülümseyince o da gülümser",
      "Ağlama dışında sesler çıkarır (cıvıldar)",
      "Yüksek seslere tepki verir",
      "Hareket ettiğinizde sizi izler",
      "Bir oyuncağa birkaç saniye bakar",
      "Karnının üzerindeyken başını yukarı kaldırabilir",
      "Kollarını ve bacaklarını hareket ettirir",
      "Ellerini kısa süreliğine açar"
    ],
    4: [
      "Dikkatinizi çekmek için kendi kendine gülümser",
      "Onu güldürmeye çalıştığınızda kıkırdar",
      "Dikkatinizi çekmek için hareket eder veya ses çıkarır",
      "Ooo, aah gibi sesler çıkarır",
      "Siz konuşunca o da seslerle karşılık verir",
      "Başını sesin geldiği yöne çevirir",
      "Acıktığında meme veya biberonu görünce ağzını açar",
      "Ellerine ilgiyle bakar",
      "Kucaktayken başını desteksiz sabit tutabilir",
      "Eline oyuncak tutuşturulursa tutar",
      "Ellerini ağzına götürür",
      "Karnının üzerindeyken dirseklerinden destek alıp kalkar"
    ],
    6: [
      "Tanıdık insanları ayırt eder",
      "Aynada kendine bakmayı sever",
      "Güler",
      "Sizinle sırayla ses çıkarma oyunu yapar",
      "Dilini çıkarıp üfleyerek sesler çıkarır",
      "Sevinç çığlıkları atar",
      "Nesneleri keşfetmek için ağzına götürür",
      "İstediği bir oyuncağa uzanır",
      "Daha fazla yemek istemediğinde dudaklarını kapatır",
      "Sırtüstünden yüzüstüne yuvarlanır",
      "Karnının üzerindeyken kollarını düzleştirerek kalkar",
      "Otururken ellerinden destek alır"
    ],
    9: [
      "Yabancıların yanında çekingen olabilir",
      "Mutlu, üzgün, kızgın yüz ifadeleri yapar",
      "Adı söylendiğinde bakar",
      "Siz yanından ayrılırken tepki verir",
      "Ce-e (Peek-a-boo) oynandığında güler",
      "Mamamama, babababa gibi heceleri tekrar eder",
      "Kucağa alınmak için kollarını kaldırır",
      "Gözünün önünde düşen bir nesneyi arar",
      "İki nesneyi birbirine vurur",
      "Desteksiz oturabilir",
      "Nesneleri bir elinden diğerine geçirir",
      "Parmaklarını kullanarak yemeği kendine çeker"
    ],
    12: [
      "Sizinle el çırpma gibi oyunlar oynar",
      "El sallar (Bay-bay yapar)",
      "Bilinçli olarak 'Anne' veya 'Baba' der",
      "'Hayır' denildiğinde anlar ve duraksar",
      "Nesneleri bir kutuya koyup geri çıkarabilir",
      "Sakladığınız bir oyuncağı arayıp bulur",
      "Tutunarak ayağa kalkar",
      "Mobilyalara tutunarak yürür (Sıralar)",
      "Bardaktan (kapaksız) su içebilir",
      "Başparmak ve işaret parmağıyla küçük yiyecekleri tutabilir"
    ],
  };

  // Bebeğin mevcut ayına göre hangi hedefin gösterileceğini bulur
  // Örn: Bebek 3 aylıksa, 4. ay hedeflerini gösterir.
  static int getTargetMonth(int currentAgeMonths) {
    List<int> sortedKeys = masterList.keys.toList()..sort();

    for (int key in sortedKeys) {
      if (key >= currentAgeMonths) {
        return key;
      }
    }
    return sortedKeys.last; // Eğer yaşı hepsinden büyükse en sonuncuyu göster
  }
}