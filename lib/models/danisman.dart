class Danisman {
  final int id;
  final String ad;
  final String soyad;
  final String adSoyad;
  final String unvan;
  final String email;
  final String telefon;
  final String ofis;
  final String gorusmeSaatleri;
  final String? fotografUrl;
  const Danisman({required this.id, required this.ad, required this.soyad, required this.adSoyad, required this.unvan, required this.email, required this.telefon, required this.ofis, required this.gorusmeSaatleri, this.fotografUrl});
  factory Danisman.fromJson(Map<String, dynamic> json) => Danisman(
    id: (json['id'] as num?)?.toInt() ?? 0,
    ad: json['ad'] as String? ?? '',
    soyad: json['soyad'] as String? ?? '',
    adSoyad: json['adSoyad'] as String? ?? '',
    unvan: json['unvan'] as String? ?? '',
    email: json['email'] as String? ?? '',
    telefon: json['telefon'] as String? ?? '',
    ofis: json['ofis'] as String? ?? '',
    gorusmeSaatleri: json['gorusmeSaatleri'] as String? ?? '',
    fotografUrl: json['fotografUrl'] as String?,
  );
}
