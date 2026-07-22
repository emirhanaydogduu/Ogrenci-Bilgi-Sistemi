class OgrenciProfil {
  final int id;
  final String ogrenciNo;
  final String ad;
  final String soyad;
  final String adSoyad;
  final String fakulte;
  final String bolum;
  final int sinif;
  final String email;
  final String telefon;
  final String tcKimlikNo;
  final DateTime? dogumTarihi;
  final String program;
  final int? kayitYili;
  final String ogrenimDurumu;
  final String? fotografUrl;

  const OgrenciProfil({
    required this.id,
    required this.ogrenciNo,
    required this.ad,
    required this.soyad,
    required this.adSoyad,
    required this.fakulte,
    required this.bolum,
    required this.sinif,
    required this.email,
    required this.telefon,
    required this.tcKimlikNo,
    required this.dogumTarihi,
    required this.program,
    required this.kayitYili,
    required this.ogrenimDurumu,
    required this.fotografUrl,
  });

  factory OgrenciProfil.fromJson(Map<String, dynamic> json) {
    return OgrenciProfil(
      id: (json['id'] as num).toInt(),
      ogrenciNo: json['ogrenciNo']?.toString() ?? '',
      ad: json['ad']?.toString() ?? '',
      soyad: json['soyad']?.toString() ?? '',
      adSoyad: json['adSoyad']?.toString() ?? '',
      fakulte: json['fakulte']?.toString() ?? 'Belirtilmedi',
      bolum: json['bolum']?.toString() ?? 'Belirtilmedi',
      sinif: (json['sinif'] as num?)?.toInt() ?? 0,
      email: json['email']?.toString() ?? 'Belirtilmedi',
      telefon: json['telefon']?.toString() ?? 'Belirtilmedi',
      tcKimlikNo: json['tcKimlikNo']?.toString() ?? 'Belirtilmedi',
      dogumTarihi: json['dogumTarihi'] == null
          ? null
          : DateTime.tryParse(json['dogumTarihi'].toString()),
      program: json['program']?.toString() ?? 'Belirtilmedi',
      kayitYili: (json['kayitYili'] as num?)?.toInt(),
      ogrenimDurumu: json['ogrenimDurumu']?.toString() ?? 'Belirtilmedi',
      fotografUrl: json['fotografUrl']?.toString(),
    );
  }
}
