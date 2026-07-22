class Ders {
  final int? id;
  final String kod;
  final String ad;
  final int kredi;
  final double vize;
  final double finalNotu;
  final double ortalama;
  final String harfNotu;
  final double katsayi;
  final bool gectiMi;

  const Ders({
    this.id,
    required this.kod,
    required this.ad,
    required this.kredi,
    required this.vize,
    required this.finalNotu,
    required this.ortalama,
    required this.harfNotu,
    required this.katsayi,
    required this.gectiMi,
  });

  factory Ders.fromJson(Map<String, dynamic> json) {
    return Ders(
      id: (json['id'] as num?)?.toInt(),
      kod: json['kod'] as String? ?? '',
      ad: json['ad'] as String? ?? '',
      kredi: (json['kredi'] as num?)?.toInt() ?? 0,
      vize: (json['vize'] as num?)?.toDouble() ?? 0,
      finalNotu: (json['finalNotu'] as num?)?.toDouble() ?? 0,
      ortalama: (json['ortalama'] as num?)?.toDouble() ?? 0,
      harfNotu: json['harfNotu'] as String? ?? '-',
      katsayi: (json['katsayi'] as num?)?.toDouble() ?? 0,
      gectiMi: json['gectiMi'] as bool? ?? false,
    );
  }
}
