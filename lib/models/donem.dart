import 'ders.dart';

class Donem {
  String ad;
  bool aktifMi;
  List<Ders> dersler;
  Donem({required this.ad, required this.aktifMi, required this.dersler});

  factory Donem.fromJson(Map<String, dynamic> json) {
    var dersListesi = json['dersler'] as List;
    return Donem(
      ad: json['ad'],
      aktifMi: json['aktifMi'],
      dersler: dersListesi.map((i) => Ders.fromJson(i)).toList(),
    );
  }

  double get donemOrtalamasi {
    if (dersler.isEmpty) return 0.0;
    double toplamPuan = 0;
    int toplamKredi = 0;
    for (var ders in dersler) {
      if (ders.harfNotu != '-') {
        toplamPuan += ders.katsayi * ders.kredi;
        toplamKredi += ders.kredi;
      }
    }
    return toplamKredi == 0 ? 0.0 : toplamPuan / toplamKredi;
  }
}
