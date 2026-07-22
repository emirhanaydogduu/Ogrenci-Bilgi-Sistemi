class SecilebilirDers {
  final int id;
  final String donem;
  final String kod;
  final String ad;
  final int akts;
  final bool zorunluMu;
  final String ogretimElemani;
  final int kontenjan;

  bool secildiMi;

  SecilebilirDers({
    required this.id,
    required this.donem,
    required this.kod,
    required this.ad,
    required this.akts,
    required this.zorunluMu,
    required this.ogretimElemani,
    required this.kontenjan,
    this.secildiMi = false,
  });

  factory SecilebilirDers.fromJson(Map<String, dynamic> json) {
    return SecilebilirDers(
      id: json['id'] as int,
      donem: json['donem'] as String,
      kod: json['dersKodu'] as String,
      ad: json['dersAdi'] as String,
      akts: json['akts'] as int,
      zorunluMu: json['zorunluMu'] as bool,
      ogretimElemani: json['ogretimElemani'] as String,
      kontenjan: json['kontenjan'] as int,
      secildiMi: false,
    );
  }
}
