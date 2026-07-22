class GirisCevabi {
  final bool basarili;
  final String mesaj;
  final int? ogrenciId;
  final String? ogrenciNo;
  final String? adSoyad;

  const GirisCevabi({
    required this.basarili,
    required this.mesaj,
    this.ogrenciId,
    this.ogrenciNo,
    this.adSoyad,
  });

  factory GirisCevabi.fromJson(Map<String, dynamic> json) {
    final idDegeri = json['ogrenciId'];

    return GirisCevabi(
      basarili: json['basarili'] == true,
      mesaj: json['mesaj']?.toString() ?? 'Sunucudan mesaj alınamadı.',
      ogrenciId: idDegeri is int
          ? idDegeri
          : int.tryParse(idDegeri?.toString() ?? ''),
      ogrenciNo: json['ogrenciNo']?.toString(),
      adSoyad: json['adSoyad']?.toString(),
    );
  }

  factory GirisCevabi.basarisiz(String mesaj) {
    return GirisCevabi(basarili: false, mesaj: mesaj);
  }
}
