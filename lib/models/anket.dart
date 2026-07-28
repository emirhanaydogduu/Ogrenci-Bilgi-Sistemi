class Anket {
  final int id;
  final String dersKodu;
  final String dersAdi;
  final String hocaAdi;
  final String donem;
  bool tamamlandiMi;

  Anket({
    required this.id,
    required this.dersKodu,
    required this.dersAdi,
    required this.hocaAdi,
    required this.donem,
    required this.tamamlandiMi,
  });

  factory Anket.fromJson(Map<String, dynamic> json) {
    return Anket(
      id: (json['id'] as num).toInt(),
      dersKodu: json['dersKodu']?.toString() ?? '',
      dersAdi: json['dersAdi']?.toString() ?? '',
      hocaAdi: json['hocaAdi']?.toString() ?? '',
      donem: json['donem']?.toString() ?? '',
      tamamlandiMi: json['tamamlandiMi'] == true,
    );
  }
}
