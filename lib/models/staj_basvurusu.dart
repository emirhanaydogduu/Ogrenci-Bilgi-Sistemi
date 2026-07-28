class StajBasvurusu {
  final int id;
  final String ogrenciNo;
  final String stajTuru;
  final String kurumAdi;
  final DateTime? baslangicTarihi;
  final DateTime? bitisTarihi;
  final int isGunu;
  final String durum;
  final DateTime? basvuruTarihi;
  final String? aciklama;

  const StajBasvurusu({
    required this.id,
    required this.ogrenciNo,
    required this.stajTuru,
    required this.kurumAdi,
    required this.baslangicTarihi,
    required this.bitisTarihi,
    required this.isGunu,
    required this.durum,
    required this.basvuruTarihi,
    required this.aciklama,
  });

  bool get bekliyorMu {
    return durum == 'BEKLIYOR';
  }

  bool get onaylandiMi {
    return durum == 'ONAYLANDI';
  }

  bool get reddedildiMi {
    return durum == 'REDDEDILDI';
  }

  bool get tamamlandiMi {
    return durum == 'TAMAMLANDI';
  }

  bool get iptalEdildiMi {
    return durum == 'IPTAL_EDILDI';
  }

  String get stajTuruMetni {
    switch (stajTuru) {
      case 'YAZ_STAJI_1':
        return 'Yaz Stajı I';

      case 'YAZ_STAJI_2':
        return 'Yaz Stajı II';

      case 'ISYERI_EGITIMI':
        return 'İş Yeri Eğitimi';

      default:
        return stajTuru;
    }
  }

  String get durumMetni {
    switch (durum) {
      case 'BEKLIYOR':
        return 'Bekliyor';

      case 'ONAYLANDI':
        return 'Onaylandı';

      case 'REDDEDILDI':
        return 'Reddedildi';

      case 'TAMAMLANDI':
        return 'Tamamlandı';

      case 'IPTAL_EDILDI':
        return 'İptal Edildi';

      default:
        return durum;
    }
  }

  factory StajBasvurusu.fromJson(Map<String, dynamic> json) {
    return StajBasvurusu(
      id: _intDonustur(json['id']),
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      stajTuru: json['stajTuru']?.toString() ?? '',
      kurumAdi: json['kurumAdi']?.toString() ?? '',
      baslangicTarihi: _tarihDonustur(json['baslangicTarihi']),
      bitisTarihi: _tarihDonustur(json['bitisTarihi']),
      isGunu: _intDonustur(json['isGunu']),
      durum: json['durum']?.toString() ?? 'BEKLIYOR',
      basvuruTarihi: _tarihDonustur(json['basvuruTarihi']),
      aciklama: json['aciklama']?.toString(),
    );
  }

  static int _intDonustur(dynamic deger) {
    if (deger is int) {
      return deger;
    }

    if (deger is num) {
      return deger.toInt();
    }

    return int.tryParse(deger?.toString() ?? '') ?? 0;
  }

  static DateTime? _tarihDonustur(dynamic deger) {
    if (deger == null) {
      return null;
    }

    return DateTime.tryParse(deger.toString());
  }
}
