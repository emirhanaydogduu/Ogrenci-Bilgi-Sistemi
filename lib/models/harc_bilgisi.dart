class HarcBilgisi {
  final int id;
  final String ogrenciNo;
  final String donem;

  final double toplamBorc;
  final double odenenTutar;
  final double kalanBorc;

  final DateTime? sonOdemeTarihi;
  final String durum;

  const HarcBilgisi({
    required this.id,
    required this.ogrenciNo,
    required this.donem,
    required this.toplamBorc,
    required this.odenenTutar,
    required this.kalanBorc,
    required this.sonOdemeTarihi,
    required this.durum,
  });

  bool get odendiMi {
    return durum == 'ODENDI';
  }

  bool get kismenOdendiMi {
    return durum == 'KISMEN_ODENDI';
  }

  bool get odenmediMi {
    return durum == 'ODENMEDI';
  }

  String get durumMetni {
    switch (durum) {
      case 'ODENDI':
        return 'Ödendi';

      case 'KISMEN_ODENDI':
        return 'Kısmen Ödendi';

      case 'ODENMEDI':
        return 'Ödenmedi';

      default:
        return durum;
    }
  }

  factory HarcBilgisi.fromJson(Map<String, dynamic> json) {
    return HarcBilgisi(
      id: _intDonustur(json['id']),
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      donem: json['donem']?.toString() ?? '',
      toplamBorc: _doubleDonustur(json['toplamBorc']),
      odenenTutar: _doubleDonustur(json['odenenTutar']),
      kalanBorc: _doubleDonustur(json['kalanBorc']),
      sonOdemeTarihi: _tarihDonustur(json['sonOdemeTarihi']),
      durum: json['durum']?.toString() ?? 'ODENMEDI',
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

  static double _doubleDonustur(dynamic deger) {
    if (deger is num) {
      return deger.toDouble();
    }

    return double.tryParse(deger?.toString() ?? '') ?? 0.0;
  }

  static DateTime? _tarihDonustur(dynamic deger) {
    if (deger == null) {
      return null;
    }

    return DateTime.tryParse(deger.toString());
  }
}
