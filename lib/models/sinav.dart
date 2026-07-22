class Sinav {
  final int id;
  final String dersKodu;
  final String dersAdi;
  final String sinavTuru;
  final DateTime tarih;
  final String baslangicSaati;
  final String bitisSaati;
  final String derslik;

  const Sinav({
    required this.id,
    required this.dersKodu,
    required this.dersAdi,
    required this.sinavTuru,
    required this.tarih,
    required this.baslangicSaati,
    required this.bitisSaati,
    required this.derslik,
  });

  factory Sinav.fromJson(Map<String, dynamic> json) {
    final tarihMetni = json['tarih']?.toString() ?? '';

    return Sinav(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dersKodu: json['dersKodu']?.toString() ?? '',
      dersAdi: json['dersAdi']?.toString() ?? '',
      sinavTuru: json['sinavTuru']?.toString() ?? '',
      tarih: DateTime.tryParse(tarihMetni) ?? DateTime(2000),
      baslangicSaati: json['baslangicSaati']?.toString() ?? '',
      bitisSaati: json['bitisSaati']?.toString() ?? '',
      derslik: json['derslik']?.toString() ?? '',
    );
  }
}
