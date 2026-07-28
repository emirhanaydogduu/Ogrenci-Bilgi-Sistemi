import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/harc_bilgisi.dart';
import '../providers/obs_saglayici.dart';

class HarcBilgileriSayfasi extends StatelessWidget {
  const HarcBilgileriSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (BuildContext context, ObsSaglayici saglayici, Widget? child) {
        if (saglayici.harcBilgileriYukleniyor &&
            saglayici.harcBilgileri.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (saglayici.harcBilgileriHatasi != null &&
            saglayici.harcBilgileri.isEmpty) {
          return _hataGorunumu(saglayici: saglayici);
        }

        if (saglayici.harcBilgileri.isEmpty) {
          return _bosListeGorunumu(saglayici: saglayici);
        }

        return RefreshIndicator(
          onRefresh: saglayici.harcBilgileriniYukle,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: saglayici.harcBilgileri.length,
            itemBuilder: (BuildContext context, int index) {
              final HarcBilgisi harcBilgisi = saglayici.harcBilgileri[index];

              return _harcKarti(context: context, harcBilgisi: harcBilgisi);
            },
          ),
        );
      },
    );
  }

  Widget _harcKarti({
    required BuildContext context,
    required HarcBilgisi harcBilgisi,
  }) {
    final Color durumRengi = _durumRengi(harcBilgisi);

    final double odemeOrani = harcBilgisi.toplamBorc <= 0
        ? 1
        : (harcBilgisi.odenenTutar / harcBilgisi.toplamBorc).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: durumRengi.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: durumRengi.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _durumIkonu(harcBilgisi),
                    color: durumRengi,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        harcBilgisi.donem,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Dönem Harç Bilgisi',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: durumRengi.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    harcBilgisi.durumMetni,
                    style: TextStyle(
                      color: durumRengi,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _tutarSatiri(
              baslik: 'Toplam Borç',
              tutar: harcBilgisi.toplamBorc,
              kalinMi: true,
            ),
            const SizedBox(height: 10),
            _tutarSatiri(
              baslik: 'Ödenen Tutar',
              tutar: harcBilgisi.odenenTutar,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),
            _tutarSatiri(
              baslik: 'Kalan Borç',
              tutar: harcBilgisi.kalanBorc,
              kalinMi: true,
              renk: harcBilgisi.kalanBorc > 0 ? Colors.redAccent : Colors.green,
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: odemeOrani,
                minHeight: 9,
                backgroundColor: Colors.grey.withValues(alpha: 0.25),
                color: durumRengi,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '%${(odemeOrani * 100).round()} ödendi',
                style: TextStyle(
                  color: durumRengi,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.event_outlined, size: 19, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Son ödeme tarihi: '
                    '${_tarihMetni(harcBilgisi.sonOdemeTarihi)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tutarSatiri({
    required String baslik,
    required double tutar,
    bool kalinMi = false,
    Color? renk,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            baslik,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
              fontWeight: kalinMi ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          _paraMetni(tutar),
          style: TextStyle(
            fontSize: kalinMi ? 18 : 15,
            fontWeight: kalinMi ? FontWeight.bold : FontWeight.w500,
            color: renk,
          ),
        ),
      ],
    );
  }

  Widget _hataGorunumu({required ObsSaglayici saglayici}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              'Harç bilgileri alınamadı.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              saglayici.harcBilgileriHatasi ?? 'Bilinmeyen bir hata oluştu.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: saglayici.harcBilgileriniYukle,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bosListeGorunumu({required ObsSaglayici saglayici}) {
    return RefreshIndicator(
      onRefresh: saglayici.harcBilgileriniYukle,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 160),
          Icon(Icons.payments_outlined, size: 72, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Harç kaydı bulunamadı.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Bu öğrenciye ait harç bilgisi '
            'henüz oluşturulmamış.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Color _durumRengi(HarcBilgisi harcBilgisi) {
    if (harcBilgisi.odendiMi) {
      return Colors.green;
    }

    if (harcBilgisi.kismenOdendiMi) {
      return Colors.orange;
    }

    return Colors.redAccent;
  }

  IconData _durumIkonu(HarcBilgisi harcBilgisi) {
    if (harcBilgisi.odendiMi) {
      return Icons.check_circle_outline;
    }

    if (harcBilgisi.kismenOdendiMi) {
      return Icons.timelapse;
    }

    return Icons.warning_amber_rounded;
  }

  String _paraMetni(double tutar) {
    final String sabit = tutar.toStringAsFixed(2);

    final List<String> parcalar = sabit.split('.');

    final String tamKisim = parcalar.first;

    final String ondalikKisim = parcalar.length > 1 ? parcalar[1] : '00';

    final StringBuffer sonuc = StringBuffer();

    for (int i = 0; i < tamKisim.length; i++) {
      final int kalan = tamKisim.length - i;

      sonuc.write(tamKisim[i]);

      if (kalan > 1 && kalan % 3 == 1) {
        sonuc.write('.');
      }
    }

    return '${sonuc.toString()},$ondalikKisim TL';
  }

  String _tarihMetni(DateTime? tarih) {
    if (tarih == null) {
      return '-';
    }

    final String gun = tarih.day.toString().padLeft(2, '0');

    final String ay = tarih.month.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year}';
  }
}
