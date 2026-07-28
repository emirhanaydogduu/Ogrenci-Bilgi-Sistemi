class MezuniyetDurumu {
  final String ogrenciNo;
  final int toplamAkts;
  final int tamamlananAkts;
  final int kalanAkts;
  final int zorunluToplamAkts;
  final int zorunluTamamlananAkts;
  final int secmeliToplamAkts;
  final int secmeliTamamlananAkts;
  final double mevcutGno;
  final double minimumGno;
  final bool zorunluStajTamamlandiMi;
  final int tahminiKalanYariyil;
  final double ilerlemeOrani;
  final bool mezuniyeteUygunMu;
  final DateTime? guncellemeTarihi;

  const MezuniyetDurumu({
    required this.ogrenciNo,
    required this.toplamAkts,
    required this.tamamlananAkts,
    required this.kalanAkts,
    required this.zorunluToplamAkts,
    required this.zorunluTamamlananAkts,
    required this.secmeliToplamAkts,
    required this.secmeliTamamlananAkts,
    required this.mevcutGno,
    required this.minimumGno,
    required this.zorunluStajTamamlandiMi,
    required this.tahminiKalanYariyil,
    required this.ilerlemeOrani,
    required this.mezuniyeteUygunMu,
    this.guncellemeTarihi,
  });

  factory MezuniyetDurumu.fromJson(Map<String, dynamic> json) {
    final int toplamAkts = (json['toplamAkts'] as num?)?.toInt() ?? 0;
    final int tamamlananAkts =
        (json['tamamlananAkts'] as num?)?.toInt() ?? 0;

    return MezuniyetDurumu(
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      toplamAkts: toplamAkts,
      tamamlananAkts: tamamlananAkts,
      kalanAkts:
          (json['kalanAkts'] as num?)?.toInt() ??
          (toplamAkts - tamamlananAkts).clamp(0, toplamAkts).toInt(),
      zorunluToplamAkts:
          (json['zorunluToplamAkts'] as num?)?.toInt() ?? 0,
      zorunluTamamlananAkts:
          (json['zorunluTamamlananAkts'] as num?)?.toInt() ?? 0,
      secmeliToplamAkts:
          (json['secmeliToplamAkts'] as num?)?.toInt() ?? 0,
      secmeliTamamlananAkts:
          (json['secmeliTamamlananAkts'] as num?)?.toInt() ?? 0,
      mevcutGno: (json['mevcutGno'] as num?)?.toDouble() ?? 0.0,
      minimumGno: (json['minimumGno'] as num?)?.toDouble() ?? 2.0,
      zorunluStajTamamlandiMi:
          json['zorunluStajTamamlandiMi'] as bool? ?? false,
      tahminiKalanYariyil:
          (json['tahminiKalanYariyil'] as num?)?.toInt() ?? 0,
      ilerlemeOrani:
          (json['ilerlemeOrani'] as num?)?.toDouble() ??
          _ilerlemeOraniniHesapla(tamamlananAkts, toplamAkts),
      mezuniyeteUygunMu:
          json['mezuniyeteUygunMu'] as bool? ?? false,
      guncellemeTarihi: _tarihDonustur(json['guncellemeTarihi']),
    );
  }

  static DateTime? _tarihDonustur(dynamic deger) {
    if (deger == null) {
      return null;
    }

    return DateTime.tryParse(deger.toString());
  }

  static double _ilerlemeOraniniHesapla(int tamamlanan, int toplam) {
    if (toplam <= 0) {
      return 0.0;
    }

    return (tamamlanan / toplam).clamp(0.0, 1.0);
  }

  double get ilerlemeYuzdesi => ilerlemeOrani * 100;

  double get zorunluIlerlemeOrani {
    if (zorunluToplamAkts <= 0) {
      return 0.0;
    }

    return (zorunluTamamlananAkts / zorunluToplamAkts)
        .clamp(0.0, 1.0);
  }

  double get secmeliIlerlemeOrani {
    if (secmeliToplamAkts <= 0) {
      return 0.0;
    }

    return (secmeliTamamlananAkts / secmeliToplamAkts)
        .clamp(0.0, 1.0);
  }

  bool get gnoYeterliMi => mevcutGno >= minimumGno;

  bool get aktsTamamlandiMi => tamamlananAkts >= toplamAkts;

  String get gnoMetni => mevcutGno.toStringAsFixed(2);

  String get minimumGnoMetni => minimumGno.toStringAsFixed(2);

  String get ilerlemeYuzdesiMetni {
    return '${ilerlemeYuzdesi.toStringAsFixed(0)}%';
  }

  String get kalanSureMetni {
    if (tahminiKalanYariyil <= 0) {
      return 'AKTS şartı tamamlandı';
    }

    return '$tahminiKalanYariyil yarıyıl';
  }

  String get stajDurumuMetni {
    return zorunluStajTamamlandiMi ? 'Tamamlandı' : 'Tamamlanmadı';
  }

  String get mezuniyetDurumuMetni {
    return mezuniyeteUygunMu
        ? 'Mezuniyete Uygun'
        : 'Şartlar Tamamlanmadı';
  }
}
