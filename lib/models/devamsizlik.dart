class Devamsizlik {
  final int id;
  final String dersKodu;
  final String dersAdi;
  final int toplamDersSaati;
  final int katildigiDersSaati;
  final int devamsizDersSaati;
  final int devamsizlikSiniri;
  final int kalanDevamsizlikHakki;
  final double devamYuzdesi;
  final String durum;

  const Devamsizlik({
    required this.id,
    required this.dersKodu,
    required this.dersAdi,
    required this.toplamDersSaati,
    required this.katildigiDersSaati,
    required this.devamsizDersSaati,
    required this.devamsizlikSiniri,
    required this.kalanDevamsizlikHakki,
    required this.devamYuzdesi,
    required this.durum,
  });

  factory Devamsizlik.fromJson(Map<String, dynamic> json) {
    return Devamsizlik(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dersKodu: json['dersKodu']?.toString() ?? '',
      dersAdi: json['dersAdi']?.toString() ?? '',
      toplamDersSaati: (json['toplamDersSaati'] as num?)?.toInt() ?? 0,
      katildigiDersSaati: (json['katildigiDersSaati'] as num?)?.toInt() ?? 0,
      devamsizDersSaati: (json['devamsizDersSaati'] as num?)?.toInt() ?? 0,
      devamsizlikSiniri: (json['devamsizlikSiniri'] as num?)?.toInt() ?? 0,
      kalanDevamsizlikHakki:
          (json['kalanDevamsizlikHakki'] as num?)?.toInt() ?? 0,
      devamYuzdesi: (json['devamYuzdesi'] as num?)?.toDouble() ?? 0.0,
      durum: json['durum']?.toString() ?? '',
    );
  }

  bool get kaldiMi => durum == 'KALDI';

  bool get sinirdaMi => durum == 'SINIRDA';

  bool get uygunMu => durum == 'UYGUN';
}
