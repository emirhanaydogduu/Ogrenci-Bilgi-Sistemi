import 'package:flutter/material.dart';
import '../models/donem.dart';

class TranskriptSenaryosuSayfasi extends StatefulWidget {
  final Donem aktifDonem;
  final double mevcutGno;
  final int tamamlananKredi;

  const TranskriptSenaryosuSayfasi({
    super.key,
    required this.aktifDonem,
    required this.mevcutGno,
    required this.tamamlananKredi,
  });
  @override
  State<TranskriptSenaryosuSayfasi> createState() =>
      _TranskriptSenaryosuSayfasiDurumu();
}

class _TranskriptSenaryosuSayfasiDurumu
    extends State<TranskriptSenaryosuSayfasi> {
  Map<String, String> beklenenNotlar = {};

  @override
  void initState() {
    super.initState();
    for (var ders in widget.aktifDonem.dersler) {
      beklenenNotlar[ders.kod] = ders.harfNotu == '-' ? 'CC' : ders.harfNotu;
    }
  }

  double get yeniGNOHesapla {
    double toplamPuan = widget.mevcutGno * widget.tamamlananKredi;
    int toplamYeniKredi = widget.tamamlananKredi;
    for (var ders in widget.aktifDonem.dersler) {
      double katsayi = _katsayiGetir(beklenenNotlar[ders.kod]!);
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
    double fark = yeniGNO - widget.mevcutGno;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          color: Theme.of(context).cardColor,
          child: Column(
            children: [
              const Text(
                "AGNO Senaryo Hesaplayıcısı (Aktif Dönem)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                "Mevcut AGNO: ${widget.mevcutGno.toStringAsFixed(2)} • "
                "Tamamlanan kredi: ${widget.tamamlananKredi}",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                "Tahmini AGNO: ${yeniGNO.toStringAsFixed(2)} "
                "(${fark >= 0 ? '+' : ''}${fark.toStringAsFixed(2)})",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: fark >= 0 ? Colors.green : Colors.redAccent,
                ),
              ),
            ],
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
                    value: beklenenNotlar[ders.kod],
                    dropdownColor: Theme.of(context).cardColor,
                    items:
                        ['AA', 'BA', 'BB', 'CB', 'CC', 'DC', 'DD', 'FD', 'FF']
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                    onChanged: (deger) {
                      if (deger != null) {
                        setState(() => beklenenNotlar[ders.kod] = deger);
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
