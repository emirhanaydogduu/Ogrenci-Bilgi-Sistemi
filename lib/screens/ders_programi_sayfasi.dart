import 'package:flutter/material.dart';

import '../models/ders_programi.dart';

class DersProgramiSayfasi extends StatelessWidget {
  final List<DersProgrami> dersler;

  const DersProgramiSayfasi({super.key, required this.dersler});

  @override
  Widget build(BuildContext context) {
    if (dersler.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_month_outlined, size: 64),
            SizedBox(height: 12),
            Text('Ders programı bulunamadı.', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    final Map<String, List<DersProgrami>> gunlereGoreDersler = {};

    for (final ders in dersler) {
      gunlereGoreDersler.putIfAbsent(ders.gun, () => []);
      gunlereGoreDersler[ders.gun]!.add(ders);
    }

    final gunler = gunlereGoreDersler.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gunler.length,
      itemBuilder: (context, gunIndeksi) {
        final gun = gunler[gunIndeksi].key;
        final gununDersleri = gunler[gunIndeksi].value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 8, bottom: 8),
              child: Text(
                gun,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            ...gununDersleri.map(
              (ders) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 68,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              ders.baslangicSaati,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 3),
                              child: Text('-'),
                            ),
                            Text(ders.bitisSaati),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${ders.dersKodu} - ${ders.dersAdi}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (ders.derslik.isNotEmpty)
                              _BilgiSatiri(
                                ikon: Icons.location_on_outlined,
                                metin: ders.derslik,
                              ),
                            if (ders.ogretimElemani.isNotEmpty)
                              _BilgiSatiri(
                                ikon: Icons.person_outline,
                                metin: ders.ogretimElemani,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

class _BilgiSatiri extends StatelessWidget {
  final IconData ikon;
  final String metin;

  const _BilgiSatiri({required this.ikon, required this.metin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(ikon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(child: Text(metin)),
        ],
      ),
    );
  }
}
