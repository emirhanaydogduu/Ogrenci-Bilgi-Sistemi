import 'package:flutter/material.dart';
import '../models/donem.dart';

class TranskriptSenaryosuSayfasi extends StatefulWidget {
  final Donem aktifDonem;
  const TranskriptSenaryosuSayfasi({super.key, required this.aktifDonem});
  @override
  State<TranskriptSenaryosuSayfasi> createState() =>
      _TranskriptSenaryosuSayfasiDurumu();
}

class _TranskriptSenaryosuSayfasiDurumu
    extends State<TranskriptSenaryosuSayfasi> {
  Map<String, String> beklenenNotlar = {};
  final double mevcutGNO = 2.85;
  final int tamamlananKredi = 60;
  @override
  void initState() {
    super.initState();
    for (var ders in widget.aktifDonem.dersler) {
      beklenenNotlar[ders.ad] = ders.harfNotu == '-' ? 'CC' : ders.harfNotu;
    }
  }

  double get yeniGNOHesapla {
    double toplamPuan = mevcutGNO * tamamlananKredi;
    int toplamYeniKredi = tamamlananKredi;
    for (var ders in widget.aktifDonem.dersler) {
      double katsayi = _katsayiGetir(beklenenNotlar[ders.ad]!);
      toplamPuan += katsayi * ders.kredi;
      toplamYeniKredi += ders.kredi;
    }
    return toplamYeniKredi == 0 ? 0.0 : toplamPuan / toplamYeniKredi;
  }

  double _katsayiGetir(String harf) {
    switch (harf) {
      case 'AA':
        return 4.0;
      case 'BA':
        return 3.5;
      case 'BB':
        return 3.0;
      case 'CB':
        return 2.5;
      case 'CC':
        return 2.0;
      case 'DC':
        return 1.5;
      case 'DD':
        return 1.0;
      case 'FD':
        return 0.5;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    double yeniGNO = yeniGNOHesapla;
    double fark = yeniGNO - mevcutGNO;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          color: Theme.of(context).cardColor,
          child: const Text(
            "AGNO Senaryo Hesaplayıcısı (Aktif Dönem)",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.aktifDonem.dersler.length,
            itemBuilder: (context, index) {
              final ders = widget.aktifDonem.dersler[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    ders.ad,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: DropdownButton<String>(
                    value: beklenenNotlar[ders.ad],
                    dropdownColor: Theme.of(context).cardColor,
                    items:
                        ['AA', 'BA', 'BB', 'CB', 'CC', 'DC', 'DD', 'FD', 'FF']
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                    onChanged: (deger) {
                      if (deger != null) {
                        setState(() => beklenenNotlar[ders.ad] = deger);
                      }
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
