class BelgeTalebi {
  final int id;
  final String ogrenciNo;
  final String belgeTuru;
  final String durum;
  final DateTime? talepTarihi;
  final DateTime? hazirlanmaTarihi;
  final String? aciklama;

  const BelgeTalebi({
    required this.id,
    required this.ogrenciNo,
    required this.belgeTuru,
    required this.durum,
    required this.talepTarihi,
    required this.hazirlanmaTarihi,
    required this.aciklama,
  });

  bool get bekliyorMu => durum == 'BEKLIYOR';

  bool get hazirMi => durum == 'HAZIR';

  bool get reddedildiMi => durum == 'REDDEDILDI';

  bool get iptalEdildiMi => durum == 'IPTAL_EDILDI';

  String get belgeTuruMetni {
    switch (belgeTuru) {
      case 'OGRENCI_BELGESI':
        return 'Öğrenci Belgesi';

      case 'TRANSKRIPT':
        return 'Transkript';

      case 'DISIPLIN_BELGESI':
        return 'Disiplin Belgesi';

      case 'ASKERLIK_BELGESI':
        return 'Askerlik Durum Belgesi';

      default:
        return belgeTuru;
    }
  }

  String get durumMetni {
    switch (durum) {
      case 'BEKLIYOR':
        return 'Bekliyor';

      case 'HAZIR':
        return 'Hazır';

      case 'REDDEDILDI':
        return 'Reddedildi';

      case 'IPTAL_EDILDI':
        return 'İptal Edildi';

      default:
        return durum;
    }
  }

  factory BelgeTalebi.fromJson(Map<String, dynamic> json) {
    return BelgeTalebi(
      id: (json['id'] as num).toInt(),
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      belgeTuru: json['belgeTuru']?.toString() ?? '',
      durum: json['durum']?.toString() ?? 'BEKLIYOR',
      talepTarihi: _tarihDonustur(json['talepTarihi']),
      hazirlanmaTarihi: _tarihDonustur(json['hazirlanmaTarihi']),
      aciklama: json['aciklama']?.toString(),
    );
  }

  static DateTime? _tarihDonustur(dynamic deger) {
    if (deger == null) {
      return null;
    }

    return DateTime.tryParse(deger.toString());
  }
}
