class MufredatDurumu {
  final String ogrenciNo;
  final String bolum;
  final int mufredatYili;
  final int toplamAkts;
  final int tamamlananAkts;
  final int zorunluToplamAkts;
  final int zorunluTamamlananAkts;
  final int secmeliToplamAkts;
  final int secmeliTamamlananAkts;
  final int basariliDersSayisi;
  final int basarisizDersSayisi;
  final int alinanDersSayisi;
  final int alinmayanDersSayisi;
  final List<MufredatDersiDurumu> dersler;

  const MufredatDurumu({
    required this.ogrenciNo,
    required this.bolum,
    required this.mufredatYili,
    required this.toplamAkts,
    required this.tamamlananAkts,
    required this.zorunluToplamAkts,
    required this.zorunluTamamlananAkts,
    required this.secmeliToplamAkts,
    required this.secmeliTamamlananAkts,
    required this.basariliDersSayisi,
    required this.basarisizDersSayisi,
    required this.alinanDersSayisi,
    required this.alinmayanDersSayisi,
    required this.dersler,
  });

  factory MufredatDurumu.fromJson(
    Map<String, dynamic> json,
  ) {
    final List<dynamic> dersListesi =
        json['dersler'] as List<dynamic>? ?? <dynamic>[];

    return MufredatDurumu(
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      bolum: json['bolum']?.toString() ?? '',
      mufredatYili: (json['mufredatYili'] as num?)?.toInt() ?? 0,
      toplamAkts: (json['toplamAkts'] as num?)?.toInt() ?? 0,
      tamamlananAkts:
          (json['tamamlananAkts'] as num?)?.toInt() ?? 0,
      zorunluToplamAkts:
          (json['zorunluToplamAkts'] as num?)?.toInt() ?? 0,
      zorunluTamamlananAkts:
          (json['zorunluTamamlananAkts'] as num?)?.toInt() ?? 0,
      secmeliToplamAkts:
          (json['secmeliToplamAkts'] as num?)?.toInt() ?? 0,
      secmeliTamamlananAkts:
          (json['secmeliTamamlananAkts'] as num?)?.toInt() ?? 0,
      basariliDersSayisi:
          (json['basariliDersSayisi'] as num?)?.toInt() ?? 0,
      basarisizDersSayisi:
          (json['basarisizDersSayisi'] as num?)?.toInt() ?? 0,
      alinanDersSayisi:
          (json['alinanDersSayisi'] as num?)?.toInt() ?? 0,
      alinmayanDersSayisi:
          (json['alinmayanDersSayisi'] as num?)?.toInt() ?? 0,
      dersler: dersListesi
          .whereType<Map<String, dynamic>>()
          .map(MufredatDersiDurumu.fromJson)
          .toList(),
    );
  }

  double get ilerlemeOrani {
    if (toplamAkts <= 0) {
      return 0;
    }

    return (tamamlananAkts / toplamAkts)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  String get ilerlemeYuzdesiMetni {
    return '%${(ilerlemeOrani * 100).round()}';
  }

  Map<int, List<MufredatDersiDurumu>> get yariyillaraGoreDersler {
    final Map<int, List<MufredatDersiDurumu>> sonuc =
        <int, List<MufredatDersiDurumu>>{};

    for (final MufredatDersiDurumu ders in dersler) {
      sonuc.putIfAbsent(
        ders.yariyil,
        () => <MufredatDersiDurumu>[],
      ).add(ders);
    }

    return sonuc;
  }
}

class MufredatDersiDurumu {
  final int id;
  final int yariyil;
  final String dersKodu;
  final String dersAdi;
  final int kredi;
  final int akts;
  final bool zorunluMu;
  final String? secmeliGrup;
  final String durum;
  final String harfNotu;
  final String? donemAdi;
  final double? vize;
  final double? finalNotu;
  final double? ortalama;

  const MufredatDersiDurumu({
    required this.id,
    required this.yariyil,
    required this.dersKodu,
    required this.dersAdi,
    required this.kredi,
    required this.akts,
    required this.zorunluMu,
    required this.secmeliGrup,
    required this.durum,
    required this.harfNotu,
    required this.donemAdi,
    required this.vize,
    required this.finalNotu,
    required this.ortalama,
  });

  factory MufredatDersiDurumu.fromJson(
    Map<String, dynamic> json,
  ) {
    return MufredatDersiDurumu(
      id: (json['id'] as num?)?.toInt() ?? 0,
      yariyil: (json['yariyil'] as num?)?.toInt() ?? 0,
      dersKodu: json['dersKodu']?.toString() ?? '',
      dersAdi: json['dersAdi']?.toString() ?? '',
      kredi: (json['kredi'] as num?)?.toInt() ?? 0,
      akts: (json['akts'] as num?)?.toInt() ?? 0,
      zorunluMu: json['zorunluMu'] == true,
      secmeliGrup: json['secmeliGrup']?.toString(),
      durum: json['durum']?.toString() ?? 'ALINMADI',
      harfNotu: json['harfNotu']?.toString() ?? '-',
      donemAdi: json['donemAdi']?.toString(),
      vize: (json['vize'] as num?)?.toDouble(),
      finalNotu: (json['finalNotu'] as num?)?.toDouble(),
      ortalama: (json['ortalama'] as num?)?.toDouble(),
    );
  }

  bool get basariliMi => durum == 'BASARILI';
  bool get basarisizMi => durum == 'BASARISIZ';
  bool get aliniyorMu => durum == 'ALINIYOR';
  bool get alinmadiMi => durum == 'ALINMADI';

  String get dersTuruMetni {
    return zorunluMu
        ? 'Zorunlu'
        : (secmeliGrup?.trim().isNotEmpty == true
            ? secmeliGrup!
            : 'Seçmeli');
  }

  String get durumMetni {
    switch (durum) {
      case 'BASARILI':
        return harfNotu == '-' ? 'Başarılı' : 'Başarılı ($harfNotu)';
      case 'BASARISIZ':
        return harfNotu == '-' ? 'Başarısız' : 'Başarısız ($harfNotu)';
      case 'ALINIYOR':
        return 'Alınıyor';
      case 'ALINMADI':
      default:
        return 'Alınmadı';
    }
  }
}
