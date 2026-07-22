class AkademikTakvim {
  final int id;
  final DateTime tarih;
  final String olay;
  final String tip;

  const AkademikTakvim({
    required this.id,
    required this.tarih,
    required this.olay,
    required this.tip,
  });

  factory AkademikTakvim.fromJson(Map<String, dynamic> json) {
    return AkademikTakvim(
      id: json['id'] as int,
      tarih: DateTime.parse(json['tarih'] as String),
      olay: json['olay'] as String,
      tip: json['tip'] as String,
    );
  }
}
