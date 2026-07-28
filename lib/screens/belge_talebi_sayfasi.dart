import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/belge_talebi.dart';
import '../providers/obs_saglayici.dart';

class BelgeTalebiSayfasi extends StatelessWidget {
  const BelgeTalebiSayfasi({super.key});

  static const Map<String, String> _belgeTurleri = {
    'OGRENCI_BELGESI': 'Öğrenci Belgesi',
    'TRANSKRIPT': 'Transkript',
    'DISIPLIN_BELGESI': 'Disiplin Belgesi',
    'ASKERLIK_BELGESI': 'Askerlik Durum Belgesi',
  };

  Future<void> _yeniTalepPenceresiAc({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) async {
    final ScaffoldMessengerState scaffoldMessenger = ScaffoldMessenger.of(
      context,
    );

    String? secilenBelgeTuru;
    bool gonderiliyorMu = false;
    String? modalHataMesaji;

    final TextEditingController aciklamaController = TextEditingController();

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (BuildContext altSayfaContext) {
          return StatefulBuilder(
            builder: (BuildContext modalContext, StateSetter setModalState) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Yeni Belge Talebi',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: gonderiliyorMu
                                ? null
                                : () {
                                    Navigator.of(altSayfaContext).pop();
                                  },
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Talep etmek istediğiniz belgeyi seçin.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      DropdownButtonFormField<String>(
                        value: secilenBelgeTuru,
                        decoration: InputDecoration(
                          labelText: 'Belge Türü',
                          prefixIcon: const Icon(Icons.description_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _belgeTurleri.entries
                            .map(
                              (MapEntry<String, String> belge) =>
                                  DropdownMenuItem<String>(
                                    value: belge.key,
                                    child: Text(belge.value),
                                  ),
                            )
                            .toList(),
                        onChanged: gonderiliyorMu
                            ? null
                            : (String? deger) {
                                setModalState(() {
                                  secilenBelgeTuru = deger;
                                  modalHataMesaji = null;
                                });
                              },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: aciklamaController,
                        enabled: !gonderiliyorMu,
                        maxLines: 4,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Açıklama (İsteğe bağlı)',
                          hintText:
                              'Belgeyi hangi amaçla istediğinizi yazabilirsiniz.',
                          alignLabelWithHint: true,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 70),
                            child: Icon(Icons.notes),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      if (modalHataMesaji != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            modalHataMesaji!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: secilenBelgeTuru == null || gonderiliyorMu
                              ? null
                              : () async {
                                  final String belgeTuru = secilenBelgeTuru!;

                                  if (saglayici.bekleyenBelgeTalebiVarMi(
                                    belgeTuru,
                                  )) {
                                    setModalState(() {
                                      modalHataMesaji =
                                          'Bu belge türü için zaten bekleyen bir talebiniz var.';
                                    });
                                    return;
                                  }

                                  setModalState(() {
                                    gonderiliyorMu = true;
                                    modalHataMesaji = null;
                                  });

                                  try {
                                    await saglayici.belgeTalebiOlustur(
                                      belgeTuru: belgeTuru,
                                      aciklama: aciklamaController.text,
                                    );

                                    if (!altSayfaContext.mounted) {
                                      return;
                                    }

                                    Navigator.of(altSayfaContext).pop();

                                    scaffoldMessenger
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Belge talebiniz başarıyla oluşturuldu.',
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                  } catch (hata) {
                                    if (!altSayfaContext.mounted) {
                                      return;
                                    }

                                    setModalState(() {
                                      gonderiliyorMu = false;
                                      modalHataMesaji = _hataMesajiniTemizle(
                                        hata,
                                      );
                                    });
                                  }
                                },
                          icon: gonderiliyorMu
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
                            gonderiliyorMu
                                ? 'TALEP OLUŞTURULUYOR'
                                : 'TALEP OLUŞTUR',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      aciklamaController.dispose();
    }
  }

  Future<void> _talebiIptalEt({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required BelgeTalebi talep,
  }) async {
    final ScaffoldMessengerState scaffoldMessenger = ScaffoldMessenger.of(
      context,
    );

    final bool? onaylandiMi = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Talebi İptal Et'),
          content: Text(
            '${talep.belgeTuruMetni} talebinizi '
            'iptal etmek istediğinizden emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'İptal Et',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (onaylandiMi != true) {
      return;
    }

    try {
      await saglayici.belgeTalebiniIptalEt(talep.id);

      scaffoldMessenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Belge talebi iptal edildi.')),
        );
    } catch (hata) {
      scaffoldMessenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(_hataMesajiniTemizle(hata)),
            backgroundColor: Colors.redAccent,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (BuildContext context, ObsSaglayici saglayici, Widget? child) {
        return Scaffold(
          body: _sayfaGovdesi(context: context, saglayici: saglayici),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: saglayici.belgeTalebiIslemdeMi
                ? null
                : () {
                    _yeniTalepPenceresiAc(
                      context: context,
                      saglayici: saglayici,
                    );
                  },
            icon: const Icon(Icons.add),
            label: const Text('Yeni Talep'),
          ),
        );
      },
    );
  }

  Widget _sayfaGovdesi({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    if (saglayici.belgeTalepleriYukleniyor &&
        saglayici.belgeTalepleri.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (saglayici.belgeTalepleriHatasi != null &&
        saglayici.belgeTalepleri.isEmpty) {
      return _hataGorunumu(saglayici: saglayici);
    }

    if (saglayici.belgeTalepleri.isEmpty) {
      return _bosListeGorunumu(saglayici: saglayici);
    }

    return RefreshIndicator(
      onRefresh: saglayici.belgeTalepleriniYukle,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: saglayici.belgeTalepleri.length,
        itemBuilder: (BuildContext context, int index) {
          final BelgeTalebi talep = saglayici.belgeTalepleri[index];

          return _talepKarti(
            context: context,
            saglayici: saglayici,
            talep: talep,
          );
        },
      ),
    );
  }

  Widget _talepKarti({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required BelgeTalebi talep,
  }) {
    final Color durumRengi = _durumRengi(talep);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: durumRengi.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: durumRengi.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_durumIkonu(talep), color: durumRengi),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        talep.belgeTuruMetni,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Talep tarihi: ${_tarihMetni(talep.talepTarihi)}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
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
                    talep.durumMetni,
                    style: TextStyle(
                      color: durumRengi,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (talep.aciklama != null &&
                talep.aciklama!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  talep.aciklama!,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
            if (talep.hazirlanmaTarihi != null) ...[
              const SizedBox(height: 10),
              Text(
                'Hazırlanma tarihi: '
                '${_tarihMetni(talep.hazirlanmaTarihi)}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
            if (talep.bekliyorMu) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: saglayici.belgeTalebiIslemdeMi
                      ? null
                      : () {
                          _talebiIptalEt(
                            context: context,
                            saglayici: saglayici,
                            talep: talep,
                          );
                        },
                  icon: const Icon(
                    Icons.cancel_outlined,
                    color: Colors.redAccent,
                  ),
                  label: const Text(
                    'Talebi İptal Et',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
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
              'Belge talepleri alınamadı.',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              saglayici.belgeTalepleriHatasi ?? 'Bilinmeyen bir hata oluştu.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: saglayici.belgeTalepleriniYukle,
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
      onRefresh: saglayici.belgeTalepleriniYukle,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 140),
          Icon(Icons.description_outlined, size: 72, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Henüz belge talebiniz yok.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Yeni Talep butonuna basarak belge talebi oluşturabilirsiniz.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Color _durumRengi(BelgeTalebi talep) {
    if (talep.hazirMi) {
      return Colors.green;
    }

    if (talep.reddedildiMi) {
      return Colors.redAccent;
    }

    if (talep.iptalEdildiMi) {
      return Colors.grey;
    }

    return Colors.orange;
  }

  IconData _durumIkonu(BelgeTalebi talep) {
    if (talep.hazirMi) {
      return Icons.check_circle_outline;
    }

    if (talep.reddedildiMi) {
      return Icons.highlight_off;
    }

    if (talep.iptalEdildiMi) {
      return Icons.cancel_outlined;
    }

    return Icons.schedule;
  }

  String _tarihMetni(DateTime? tarih) {
    if (tarih == null) {
      return '-';
    }

    final DateTime yerelTarih = tarih.toLocal();

    String ikiBasamak(int deger) {
      return deger.toString().padLeft(2, '0');
    }

    return '${ikiBasamak(yerelTarih.day)}.'
        '${ikiBasamak(yerelTarih.month)}.'
        '${yerelTarih.year} '
        '${ikiBasamak(yerelTarih.hour)}:'
        '${ikiBasamak(yerelTarih.minute)}';
  }

  static String _hataMesajiniTemizle(Object hata) {
    return hata.toString().replaceFirst('Exception: ', '');
  }
}
