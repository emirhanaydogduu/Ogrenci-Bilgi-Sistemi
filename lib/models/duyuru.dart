class Duyuru {
  final int id;
  final String baslik;
  final String gonderen;
  final DateTime tarih;
  final String icerik;
  bool okunduMu;

  Duyuru({
    required this.id,
    required this.baslik,
    required this.gonderen,
    required this.tarih,
    required this.icerik,
    this.okunduMu = false,
  });

  factory Duyuru.fromJson(Map<String, dynamic> json) {
    return Duyuru(
      id: (json['id'] as num).toInt(),
      baslik: json['baslik'] as String? ?? '',
      gonderen: json['gonderen'] as String? ?? '',
      tarih: DateTime.parse(json['tarih'] as String),
      icerik: json['icerik'] as String? ?? '',
      okunduMu: json['okunduMu'] as bool? ?? false,
    );
  }
}
