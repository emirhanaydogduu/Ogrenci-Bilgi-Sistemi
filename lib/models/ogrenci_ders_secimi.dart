class OgrenciDersSecimi {
  final int id;
  final String ogrenciNo;
  final int dersId;
  final String durum;

  const OgrenciDersSecimi({
    required this.id,
    required this.ogrenciNo,
    required this.dersId,
    required this.durum,
  });

  bool get taslakMi => durum == 'TASLAK';

  bool get danismanOnayindaMi => durum == 'DANISMAN_ONAYINDA';

  bool get onaylandiMi => durum == 'ONAYLANDI';

  bool get reddedildiMi => durum == 'REDDEDILDI';

  factory OgrenciDersSecimi.fromJson(Map<String, dynamic> json) {
    return OgrenciDersSecimi(
      id: (json['id'] as num).toInt(),
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      dersId: (json['dersId'] as num).toInt(),
      durum: json['durum']?.toString() ?? 'TASLAK',
    );
  }
}
