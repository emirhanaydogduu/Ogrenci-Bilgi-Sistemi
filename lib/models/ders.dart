class Ders {
  String kod;
  String ad;
  int kredi;
  double vize;
  double finalNotu;
  String? harfKesen;
  Ders({
    required this.kod,
    required this.ad,
    required this.kredi,
    required this.vize,
    required this.finalNotu,
    this.harfKesen,
  });

  factory Ders.fromJson(Map<String, dynamic> json) {
    return Ders(
      kod: json['kod'],
      ad: json['ad'],
      kredi: json['kredi'],
      vize: (json['vize'] as num).toDouble(),
      finalNotu: (json['finalNotu'] as num).toDouble(),
      harfKesen: json['harfKesen'],
    );
  }

  double get ortalama => (vize * 0.4) + (finalNotu * 0.6);
  String get harfNotu {
    if (harfKesen != null) return harfKesen!;
    if (vize == 0 && finalNotu == 0) return '-';
    double ort = ortalama;
    if (ort >= 90) return 'AA';
    if (ort >= 85) return 'BA';
    if (ort >= 80) return 'BB';
    if (ort >= 75) return 'CB';
    if (ort >= 65) return 'CC';
    if (ort >= 58) return 'DC';
    if (ort >= 50) return 'DD';
    if (ort >= 40) return 'FD';
    return 'FF';
  }

  double get katsayi {
    switch (harfNotu) {
      case 'AA':
        return 4.0;
      case 'BA':
        return 3.5;
      case 'BB':
        return 3.0;
      case 'CB':
        return 2.5;
      case 'CC':
        return 2.0;
      case 'DC':
        return 1.5;
      case 'DD':
        return 1.0;
      case 'FD':
        return 0.5;
      default:
        return 0.0;
    }
  }

  bool get gectiMi => harfNotu != 'FF' && harfNotu != 'FD' && harfNotu != '-';
}
