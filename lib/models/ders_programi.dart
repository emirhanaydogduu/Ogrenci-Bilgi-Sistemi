class DersProgrami {
  final int id;
  final String dersKodu;
  final String dersAdi;
  final String gun;
  final String baslangicSaati;
  final String bitisSaati;
  final String derslik;
  final String ogretimElemani;

  const DersProgrami({
    required this.id,
    required this.dersKodu,
    required this.dersAdi,
    required this.gun,
    required this.baslangicSaati,
    required this.bitisSaati,
    required this.derslik,
    required this.ogretimElemani,
  });

  factory DersProgrami.fromJson(Map<String, dynamic> json) {
    return DersProgrami(
      id: json['id'] as int? ?? 0,
      dersKodu: json['dersKodu'] as String? ?? '',
      dersAdi: json['dersAdi'] as String? ?? '',
      gun: json['gun'] as String? ?? '',
      baslangicSaati: json['baslangicSaati'] as String? ?? '',
      bitisSaati: json['bitisSaati'] as String? ?? '',
      derslik: json['derslik'] as String? ?? '',
      ogretimElemani: json['ogretimElemani'] as String? ?? '',
    );
  }
}
