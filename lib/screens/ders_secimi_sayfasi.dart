import 'package:flutter/material.dart';

import '../models/secilebilir_ders.dart';

class DersSecimiSayfasi extends StatefulWidget {
  final List<SecilebilirDers> acilanDersler;
  final bool yukleniyor;
  final String? hata;
  final Future<void> Function() tekrarDene;

  const DersSecimiSayfasi({
    super.key,
    required this.acilanDersler,
    required this.yukleniyor,
    required this.hata,
    required this.tekrarDene,
  });

  @override
  State<DersSecimiSayfasi> createState() => _DersSecimiSayfasiDurumu();
}

class _DersSecimiSayfasiDurumu extends State<DersSecimiSayfasi> {
  final int maksimumAkts = 30;

  bool onayaGonderildiMi = false;
  String danismanDurumu = 'Secim Bekleniyor';

  int get secilenAkts {
    return widget.acilanDersler
        .where((ders) => ders.secildiMi)
        .fold(0, (toplam, ders) => toplam + ders.akts);
  }

  void _danismanaGonder() {
    if (secilenAkts == 0 || secilenAkts > maksimumAkts) {
      return;
    }

    setState(() {
      onayaGonderildiMi = true;
      danismanDurumu = 'Danisman Onayinda';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ders seciminiz danisman onayina gonderildi.'),
      ),
    );
  }

  void _dersSeciminiDegistir(SecilebilirDers ders, bool? yeniDeger) {
    if (onayaGonderildiMi) {
      return;
    }

    final secilecekMi = yeniDeger ?? false;

    if (secilecekMi && !ders.secildiMi) {
      final yeniToplamAkts = secilenAkts + ders.akts;

      if (yeniToplamAkts > maksimumAkts) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Bu dersi secerseniz '
              '$maksimumAkts AKTS sinirini asarsiniz.',
            ),
          ),
        );

        return;
      }
    }

    setState(() {
      ders.secildiMi = secilecekMi;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.yukleniyor) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.hata != null) {
      return _hataGorunumu();
    }

    if (widget.acilanDersler.isEmpty) {
      return _bosListeGorunumu();
    }

    final int akts = secilenAkts;
    final bool limitAsildi = akts > maksimumAkts;

    final bool karanlikModMu = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        _ustBilgiAlani(
          context: context,
          akts: akts,
          limitAsildi: limitAsildi,
          karanlikModMu: karanlikModMu,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.tekrarDene,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: widget.acilanDersler.length,
              itemBuilder: (context, index) {
                final ders = widget.acilanDersler[index];

                return _dersKarti(
                  context: context,
                  ders: ders,
                  karanlikModMu: karanlikModMu,
                );
              },
            ),
          ),
        ),
        if (!onayaGonderildiMi)
          _onayaGonderButonu(
            context: context,
            akts: akts,
            limitAsildi: limitAsildi,
          ),
      ],
    );
  }

  Widget _hataGorunumu() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Acilan dersler alinamadi.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.hata ?? 'Bilinmeyen bir hata olustu.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                widget.tekrarDene();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bosListeGorunumu() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_outlined, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Bu donem icin acilan ders bulunamadi.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                widget.tekrarDene();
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
    required bool karanlikModMu,
  }) {
    final bool onaylandiMi = danismanDurumu.contains('Onaylandi');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: onaylandiMi
            ? const Color(0xFF065F46)
            : onayaGonderildiMi
            ? Colors.orange.withValues(alpha: 0.2)
            : karanlikModMu
            ? const Color(0xFF0F172A)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: onaylandiMi
              ? const Color(0xFF34D399)
              : onayaGonderildiMi
              ? Colors.orangeAccent
              : Theme.of(context).colorScheme.primary,
        ),
      ),
      child: Text(
        danismanDurumu,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: onaylandiMi
              ? Colors.white
              : onayaGonderildiMi
              ? Colors.orangeAccent
              : Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _dersKarti({
    required BuildContext context,
    required SecilebilirDers ders,
    required bool karanlikModMu,
  }) {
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
        enabled: !onayaGonderildiMi,
        value: ders.secildiMi,
        onChanged: (deger) {
          _dersSeciminiDegistir(ders, deger);
        },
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
                ders.zorunluMu ? 'Zorunlu' : 'Secmeli',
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
                'Ogretim elemani: '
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
    required int akts,
    required bool limitAsildi,
  }) {
    final bool butonPasif = limitAsildi || akts == 0;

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
            onPressed: butonPasif ? null : _danismanaGonder,
            icon: const Icon(Icons.send, color: Colors.white),
            label: const Text(
              'DANISMAN ONAYINA GONDER',
              style: TextStyle(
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
}
