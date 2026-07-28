class YemekhaneMenusu {
  final int id;
  final DateTime tarih;
  final String baslangicYemegi;
  final String anaYemek;
  final String yardimciYemek;
  final String tatliVeyaMeyve;
  final String? vejetaryenYemek;
  final int kalori;
  final bool aktifMi;
  final DateTime? olusturmaTarihi;
  final DateTime? guncellemeTarihi;

  const YemekhaneMenusu({
    required this.id,
    required this.tarih,
    required this.baslangicYemegi,
    required this.anaYemek,
    required this.yardimciYemek,
    required this.tatliVeyaMeyve,
    required this.vejetaryenYemek,
    required this.kalori,
    required this.aktifMi,
    this.olusturmaTarihi,
    this.guncellemeTarihi,
  });

  factory YemekhaneMenusu.fromJson(Map<String, dynamic> json) {
    return YemekhaneMenusu(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tarih:
          DateTime.tryParse(json['tarih']?.toString() ?? '') ?? DateTime.now(),
      baslangicYemegi: json['baslangicYemegi']?.toString() ?? '',
      anaYemek: json['anaYemek']?.toString() ?? '',
      yardimciYemek: json['yardimciYemek']?.toString() ?? '',
      tatliVeyaMeyve: json['tatliVeyaMeyve']?.toString() ?? '',
      vejetaryenYemek: json['vejetaryenYemek']?.toString(),
      kalori: (json['kalori'] as num?)?.toInt() ?? 0,
      aktifMi: json['aktifMi'] as bool? ?? false,
      olusturmaTarihi: _tarihDonustur(json['olusturmaTarihi']),
      guncellemeTarihi: _tarihDonustur(json['guncellemeTarihi']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tarih': _apiTarihFormati(tarih),
      'baslangicYemegi': baslangicYemegi,
      'anaYemek': anaYemek,
      'yardimciYemek': yardimciYemek,
      'tatliVeyaMeyve': tatliVeyaMeyve,
      'vejetaryenYemek': vejetaryenYemek,
      'kalori': kalori,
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

  static String _apiTarihFormati(DateTime tarih) {
    final yil = tarih.year.toString();
    final ay = tarih.month.toString().padLeft(2, '0');
    final gun = tarih.day.toString().padLeft(2, '0');

    return '$yil-$ay-$gun';
  }

  String get tarihMetni {
    final gun = tarih.day.toString().padLeft(2, '0');
    final ay = tarih.month.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year}';
  }

  String get kaloriMetni {
    return '$kalori kcal';
  }

  bool get vejetaryenSecenekVarMi {
    return vejetaryenYemek != null && vejetaryenYemek!.trim().isNotEmpty;
  }
}
