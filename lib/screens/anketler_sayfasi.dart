import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anket.dart';
import '../providers/obs_saglayici.dart';

class AnketlerSayfasi extends StatelessWidget {
  const AnketlerSayfasi({super.key});

  Future<void> _anketDoldurmaPenceresiAc({
    required BuildContext context,
    required Anket anket,
    required ObsSaglayici saglayici,
  }) async {
    int dersPuani = 0;
    int hocaPuani = 0;
    bool gonderiliyorMu = false;

    final gorusController = TextEditingController();

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (altSayfaContext) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              final bool gonderilebilirMi =
                  dersPuani > 0 && hocaPuani > 0 && !gonderiliyorMu;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 24,
                  right: 24,
                  top: 24,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${anket.dersKodu} '
                              'Değerlendirmesi',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: gonderiliyorMu
                                ? null
                                : () {
                                    Navigator.pop(altSayfaContext);
                                  },
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        anket.dersAdi,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Öğretim Elemanı: '
                        '${anket.hocaAdi}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      if (anket.donem.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Dönem: ${anket.donem}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                      const Divider(height: 32),
                      const Text(
                        '1. Dersin işlenişi ve '
                        'materyal kalitesi nasıldı?',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _yildizSecici(
                        secilenPuan: dersPuani,
                        aktifMi: !gonderiliyorMu,
                        puanSecildi: (puan) {
                          setModalState(() {
                            dersPuani = puan;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          dersPuani == 0 ? 'Puan seçilmedi' : '$dersPuani / 5',
                          style: TextStyle(
                            color: dersPuani == 0
                                ? Colors.grey
                                : Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        '2. Öğretim elemanının '
                        'derse ilgisi ve hâkimiyeti '
                        'nasıldı?',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _yildizSecici(
                        secilenPuan: hocaPuani,
                        aktifMi: !gonderiliyorMu,
                        puanSecildi: (puan) {
                          setModalState(() {
                            hocaPuani = puan;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          hocaPuani == 0 ? 'Puan seçilmedi' : '$hocaPuani / 5',
                          style: TextStyle(
                            color: hocaPuani == 0
                                ? Colors.grey
                                : Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: gorusController,
                        enabled: !gonderiliyorMu,
                        maxLines: 4,
                        maxLength: 1000,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText:
                              'Görüş ve Önerileriniz '
                              '(İsteğe Bağlı)',
                          hintText:
                              'Ders veya öğretim '
                              'elemanı hakkındaki '
                              'görüşlerinizi yazabilirsiniz.',
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gonderilebilirMi
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: gonderilebilirMi
                              ? () async {
                                  setModalState(() {
                                    gonderiliyorMu = true;
                                  });

                                  try {
                                    await saglayici.anketTamamla(
                                      anketId: anket.id,
                                      dersPuani: dersPuani,
                                      hocaPuani: hocaPuani,
                                      gorus: gorusController.text,
                                    );

                                    if (!context.mounted) {
                                      return;
                                    }

                                    Navigator.pop(altSayfaContext);

                                    if (!context.mounted) {
                                      return;
                                    }

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Değerlendirmeniz '
                                          'başarıyla '
                                          'kaydedildi. '
                                          'Teşekkürler!',
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  } catch (hata) {
                                    if (altSayfaContext.mounted) {
                                      setModalState(() {
                                        gonderiliyorMu = false;
                                      });
                                    }

                                    if (!context.mounted) {
                                      return;
                                    }

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          hata.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                }
                              : null,
                          child: gonderiliyorMu
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'GÖNDERİLİYOR',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                )
                              : const Text(
                                  'ANKETİ GÖNDER',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      gorusController.dispose();
    }
  }

  Widget _yildizSecici({
    required int secilenPuan,
    required bool aktifMi,
    required ValueChanged<int> puanSecildi,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final int puan = index + 1;

        return IconButton(
          tooltip: '$puan puan',
          onPressed: aktifMi
              ? () {
                  puanSecildi(puan);
                }
              : null,
          icon: Icon(
            puan <= secilenPuan ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 36,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        if (saglayici.anketlerYukleniyor && saglayici.anketler.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (saglayici.anketlerHatasi != null && saglayici.anketler.isEmpty) {
          return _hataGorunumu(context: context, saglayici: saglayici);
        }

        if (saglayici.anketler.isEmpty) {
          return _bosListeGorunumu(context: context, saglayici: saglayici);
        }

        return RefreshIndicator(
          onRefresh: saglayici.anketleriYukle,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: saglayici.anketler.length,
            itemBuilder: (context, index) {
              final anket = saglayici.anketler[index];

              return _anketKarti(
                context: context,
                saglayici: saglayici,
                anket: anket,
              );
            },
          ),
        );
      },
    );
  }

  Widget _anketKarti({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required Anket anket,
  }) {
    final bool karanlikModMu = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: anket.tamamlandiMi
              ? Colors.transparent
              : Theme.of(context).colorScheme.primary,
          width: 1,
        ),
      ),
      color: anket.tamamlandiMi
          ? karanlikModMu
                ? const Color(0xFF0F172A).withValues(alpha: 0.5)
                : Colors.grey[200]
          : Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              anket.tamamlandiMi ? Icons.check_circle : Icons.pending_actions,
              color: anket.tamamlandiMi ? Colors.green : Colors.orange,
              size: 36,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${anket.dersKodu} - '
                    '${anket.dersAdi}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Öğretim elemanı: '
                    '${anket.hocaAdi}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  if (anket.donem.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Dönem: ${anket.donem}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (anket.tamamlandiMi)
              const Text(
                'Tamamlandı',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              )
            else
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                onPressed: saglayici.anketGonderiliyorMu
                    ? null
                    : () {
                        _anketDoldurmaPenceresiAc(
                          context: context,
                          anket: anket,
                          saglayici: saglayici,
                        );
                      },
                child: const Text(
                  'Doldur',
                  style: TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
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
              'Anketler alınamadı.',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              saglayici.anketlerHatasi ?? 'Bilinmeyen bir hata oluştu.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: saglayici.anketlerYukleniyor
                  ? null
                  : () {
                      saglayici.anketleriYukle();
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
            const Icon(Icons.assignment_turned_in_outlined, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Aktif anket bulunmuyor.',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Yeni anketler açıldığında '
              'bu sayfada görüntülenecek.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                saglayici.anketleriYukle();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Yenile'),
            ),
          ],
        ),
      ),
    );
  }
}
