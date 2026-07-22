import 'package:flutter/material.dart';

import '../models/sinav.dart';

class SinavTakvimiSayfasi extends StatelessWidget {
  final List<Sinav> sinavlar;

  const SinavTakvimiSayfasi({super.key, required this.sinavlar});

  @override
  Widget build(BuildContext context) {
    if (sinavlar.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy_outlined, size: 64),
            SizedBox(height: 12),
            Text('Sınav bilgisi bulunamadı.', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sinavlar.length,
      itemBuilder: (context, index) {
        final sinav = sinavlar[index];

        return _SinavKarti(sinav: sinav);
      },
    );
  }
}

class _SinavKarti extends StatelessWidget {
  final Sinav sinav;

  const _SinavKarti({required this.sinav});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final tarih = _tarihFormatla(sinav.tarih);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 68,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                color: tema.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    sinav.tarih.day.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _ayAdi(sinav.tarih.month),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        sinav.dersAdi,
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text(sinav.sinavTuru),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sinav.dersKodu,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _BilgiSatiri(
                    ikon: Icons.calendar_today_outlined,
                    metin: tarih,
                  ),
                  _BilgiSatiri(
                    ikon: Icons.access_time_outlined,
                    metin: _saatMetni(sinav),
                  ),
                  if (sinav.derslik.isNotEmpty)
                    _BilgiSatiri(
                      ikon: Icons.location_on_outlined,
                      metin: sinav.derslik,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _saatMetni(Sinav sinav) {
    if (sinav.bitisSaati.isEmpty) {
      return sinav.baslangicSaati;
    }

    return '${sinav.baslangicSaati} - ${sinav.bitisSaati}';
  }

  String _tarihFormatla(DateTime tarih) {
    final gun = tarih.day.toString().padLeft(2, '0');
    final ay = tarih.month.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year}';
  }

  String _ayAdi(int ay) {
    const aylar = [
      '',
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];

    return aylar[ay];
  }
}

class _BilgiSatiri extends StatelessWidget {
  final IconData ikon;
  final String metin;

  const _BilgiSatiri({required this.ikon, required this.metin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(ikon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 7),
          Expanded(child: Text(metin)),
        ],
      ),
    );
  }
}
