import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/secilebilir_ders.dart';
import '../providers/obs_saglayici.dart';

class DersSecimiSayfasi extends StatelessWidget {
  const DersSecimiSayfasi({super.key});

  static const int maksimumAkts = 30;

  int _secilenAkts(List<SecilebilirDers> acilanDersler) {
    return acilanDersler
        .where((ders) => ders.secildiMi)
        .fold(0, (toplam, ders) => toplam + ders.akts);
  }

  Future<void> _dersSeciminiDegistir({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required SecilebilirDers ders,
    required bool? yeniDeger,
  }) async {
    if (yeniDeger == null ||
        saglayici.dersSecimiIslemdeMi ||
        saglayici.dersSecimiKilitliMi) {
      return;
    }

    final bool secilecekMi = yeniDeger;

    if (secilecekMi && !ders.secildiMi) {
      final int mevcutAkts = _secilenAkts(saglayici.acilanDersler);

      final int yeniToplamAkts = mevcutAkts + ders.akts;

      if (yeniToplamAkts > maksimumAkts) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Bu dersi seçerseniz '
              '$maksimumAkts AKTS sınırını aşarsınız.',
            ),
          ),
        );

        return;
      }
    }

    try {
      await saglayici.dersSeciminiDegistir(
        ders: ders,
        secilecekMi: secilecekMi,
      );
    } catch (hata) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hata.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _danismanaGonder({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) async {
    final int secilenAkts = _secilenAkts(saglayici.acilanDersler);

    if (secilenAkts == 0 ||
        secilenAkts > maksimumAkts ||
        saglayici.dersSecimiIslemdeMi ||
        saglayici.dersSecimiKilitliMi) {
      return;
    }

    final bool? onaylandiMi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Danışmana gönder'),
          content: Text(
            'Seçtiğiniz dersler danışman '
            'onayına gönderilecek.\n\n'
            'Toplam: $secilenAkts AKTS\n\n'
            'Gönderildikten sonra ders '
            'seçimleri değiştirilemeyecek.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Gönder'),
            ),
          ],
        );
      },
    );

    if (onaylandiMi != true || !context.mounted) {
      return;
    }

    try {
      await saglayici.dersSecimleriniDanismanaGonder();

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ders seçimleriniz danışman '
            'onayına gönderildi.',
          ),
        ),
      );
    } catch (hata) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hata.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        if (saglayici.acilanDerslerYukleniyor &&
            saglayici.acilanDersler.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (saglayici.acilanDerslerHatasi != null &&
            saglayici.acilanDersler.isEmpty) {
          return _hataGorunumu(context: context, saglayici: saglayici);
        }

        if (saglayici.acilanDersler.isEmpty) {
          return _bosListeGorunumu(context: context, saglayici: saglayici);
        }

        final int akts = _secilenAkts(saglayici.acilanDersler);

        final bool limitAsildi = akts > maksimumAkts;

        final bool karanlikModMu =
            Theme.of(context).brightness == Brightness.dark;

        return Column(
          children: [
            if (saglayici.dersSecimiIslemdeMi)
              const LinearProgressIndicator(minHeight: 3),
            _ustBilgiAlani(
              context: context,
              saglayici: saglayici,
              akts: akts,
              limitAsildi: limitAsildi,
              karanlikModMu: karanlikModMu,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: saglayici.acilanDersleriYukle,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: saglayici.acilanDersler.length,
                  itemBuilder: (context, index) {
                    final ders = saglayici.acilanDersler[index];

                    return _dersKarti(
                      context: context,
                      saglayici: saglayici,
                      ders: ders,
                      karanlikModMu: karanlikModMu,
                    );
                  },
                ),
              ),
            ),
            if (saglayici.dersSecimiKilitliMi)
              _kilitBilgisi(context: context, saglayici: saglayici)
            else
              _onayaGonderButonu(
                context: context,
                saglayici: saglayici,
                akts: akts,
                limitAsildi: limitAsildi,
              ),
          ],
        );
      },
    );
  }

  Widget _hataGorunumu({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              'Açılan dersler alınamadı.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              saglayici.acilanDerslerHatasi ?? 'Bilinmeyen bir hata oluştu.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: saglayici.acilanDerslerYukleniyor
                  ? null
                  : () {
                      saglayici.acilanDersleriYukle();
                    },
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bosListeGorunumu({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_outlined, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Bu dönem için açılan '
              'ders bulunamadı.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                saglayici.acilanDersleriYukle();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Yenile'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ustBilgiAlani({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required int akts,
    required bool limitAsildi,
    required bool karanlikModMu,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '5. YARIYIL DERS KAYDI',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$akts',
                          style: TextStyle(
                            color: limitAsildi
                                ? Colors.redAccent
                                : karanlikModMu
                                ? Colors.white
                                : Colors.black87,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          ' / $maksimumAkts AKTS',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _danismanDurumuKutusu(
                context: context,
                durum: saglayici.dersSecimiDurumu,
                karanlikModMu: karanlikModMu,
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (akts / maksimumAkts).clamp(0.0, 1.0),
            color: limitAsildi
                ? Colors.redAccent
                : Theme.of(context).colorScheme.primary,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _danismanDurumuKutusu({
    required BuildContext context,
    required String durum,
    required bool karanlikModMu,
  }) {
    final bool onaylandiMi = durum == 'Onaylandi';

    final bool reddedildiMi = durum == 'Reddedildi';

    final bool onayBekliyorMu = durum == 'Danisman Onayinda';

    Color arkaPlanRengi;
    Color kenarlikRengi;
    Color yaziRengi;

    if (onaylandiMi) {
      arkaPlanRengi = const Color(0xFF065F46);
      kenarlikRengi = const Color(0xFF34D399);
      yaziRengi = Colors.white;
    } else if (reddedildiMi) {
      arkaPlanRengi = Colors.red.withValues(alpha: 0.2);
      kenarlikRengi = Colors.redAccent;
      yaziRengi = Colors.redAccent;
    } else if (onayBekliyorMu) {
      arkaPlanRengi = Colors.orange.withValues(alpha: 0.2);
      kenarlikRengi = Colors.orangeAccent;
      yaziRengi = Colors.orangeAccent;
    } else {
      arkaPlanRengi = karanlikModMu
          ? const Color(0xFF0F172A)
          : Colors.grey[100]!;

      kenarlikRengi = Theme.of(context).colorScheme.primary;

      yaziRengi = Theme.of(context).colorScheme.primary;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 145),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: arkaPlanRengi,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kenarlikRengi),
      ),
      child: Text(
        _durumMetniniDuzenle(durum),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: yaziRengi,
        ),
      ),
    );
  }

  String _durumMetniniDuzenle(String durum) {
    switch (durum) {
      case 'Danisman Onayinda':
        return 'Danışman Onayında';

      case 'Onaylandi':
        return 'Onaylandı';

      case 'Reddedildi':
        return 'Reddedildi';

      case 'Taslak':
        return 'Taslak';

      default:
        return 'Seçim Bekleniyor';
    }
  }

  Widget _dersKarti({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required SecilebilirDers ders,
    required bool karanlikModMu,
  }) {
    final bool etkilesimAcik =
        !saglayici.dersSecimiKilitliMi && !saglayici.dersSecimiIslemdeMi;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: ders.secildiMi
            ? BorderSide(
                color: ders.zorunluMu
                    ? Colors.orangeAccent
                    : Theme.of(context).colorScheme.primary,
                width: 1.5,
              )
            : BorderSide.none,
      ),
      color: ders.secildiMi
          ? Theme.of(context).cardColor
          : karanlikModMu
          ? const Color(0xFF0F172A).withValues(alpha: 0.6)
          : Colors.grey[200],
      child: CheckboxListTile(
        activeColor: ders.zorunluMu
            ? Colors.orangeAccent
            : Theme.of(context).colorScheme.primary,
        checkColor: karanlikModMu ? const Color(0xFF0F172A) : Colors.white,
        enabled: etkilesimAcik,
        value: ders.secildiMi,
        onChanged: etkilesimAcik
            ? (deger) {
                _dersSeciminiDegistir(
                  context: context,
                  saglayici: saglayici,
                  ders: ders,
                  yeniDeger: deger,
                );
              }
            : null,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '${ders.kod} - ${ders.ad}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: ders.zorunluMu
                    ? Colors.orange.withValues(alpha: 0.2)
                    : Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                ders.zorunluMu ? 'Zorunlu' : 'Seçmeli',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: ders.zorunluMu
                      ? Colors.orange
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Öğretim elemanı: '
                '${ders.ogretimElemani}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                '${ders.akts} AKTS'
                '  •  Kontenjan: '
                '${ders.kontenjan}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  Widget _onayaGonderButonu({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required int akts,
    required bool limitAsildi,
  }) {
    final bool butonPasif =
        limitAsildi || akts == 0 || saglayici.dersSecimiIslemdeMi;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardColor),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: butonPasif
                  ? Colors.grey
                  : Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: butonPasif
                ? null
                : () {
                    _danismanaGonder(context: context, saglayici: saglayici);
                  },
            icon: saglayici.dersSecimiIslemdeMi
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send, color: Colors.white),
            label: Text(
              saglayici.dersSecimiIslemdeMi
                  ? 'İŞLEM YAPILIYOR'
                  : 'DANIŞMAN ONAYINA GÖNDER',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kilitBilgisi({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).cardColor,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            const Icon(Icons.lock_outline, color: Colors.orangeAccent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                saglayici.dersSecimiDurumu == 'Reddedildi'
                    ? 'Ders seçimleriniz '
                          'danışman tarafından reddedildi.'
                    : 'Ders seçimleriniz danışman '
                          'onayına gönderildi ve kilitlendi.',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
