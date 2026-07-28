class KampusKarti {
  final int id;
  final String ogrenciNo;
  final double bakiye;
  final bool aktifMi;
  final DateTime? olusturmaTarihi;
  final DateTime? guncellemeTarihi;

  const KampusKarti({
    required this.id,
    required this.ogrenciNo,
    required this.bakiye,
    required this.aktifMi,
    this.olusturmaTarihi,
    this.guncellemeTarihi,
  });

  factory KampusKarti.fromJson(Map<String, dynamic> json) {
    return KampusKarti(
      id: (json['id'] as num?)?.toInt() ?? 0,
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      bakiye: (json['bakiye'] as num?)?.toDouble() ?? 0.0,
      aktifMi: json['aktifMi'] as bool? ?? false,
      olusturmaTarihi: _tarihDonustur(json['olusturmaTarihi']),
      guncellemeTarihi: _tarihDonustur(json['guncellemeTarihi']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ogrenciNo': ogrenciNo,
      'bakiye': bakiye,
      'aktifMi': aktifMi,
      'olusturmaTarihi': olusturmaTarihi?.toIso8601String(),
      'guncellemeTarihi': guncellemeTarihi?.toIso8601String(),
    };
  }

  static DateTime? _tarihDonustur(dynamic deger) {
    if (deger == null) {
      return null;
    }

    return DateTime.tryParse(deger.toString());
  }

  String get bakiyeMetni {
    return '${bakiye.toStringAsFixed(2)} TL';
  }

  String get durumMetni {
    return aktifMi ? 'Aktif' : 'Pasif';
  }
}
