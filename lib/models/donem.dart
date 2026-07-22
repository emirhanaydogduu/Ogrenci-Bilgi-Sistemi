import 'ders.dart';

class Donem {
  final String ad;
  final bool aktifMi;
  final List<Ders> dersler;
  final double donemOrtalamasi;
  final int toplamKredi;

  const Donem({
    required this.ad,
    required this.aktifMi,
    required this.dersler,
    required this.donemOrtalamasi,
    required this.toplamKredi,
  });

  factory Donem.fromJson(Map<String, dynamic> json) {
    final dersVerileri = json['dersler'] as List<dynamic>? ?? const [];
    return Donem(
      ad: json['ad'] as String? ?? '',
      aktifMi: json['aktifMi'] as bool? ?? false,
      dersler: dersVerileri
          .map((veri) => Ders.fromJson(veri as Map<String, dynamic>))
          .toList(),
      donemOrtalamasi:
          (json['donemOrtalamasi'] as num?)?.toDouble() ?? 0,
      toplamKredi: (json['toplamKredi'] as num?)?.toInt() ?? 0,
    );
  }
}
