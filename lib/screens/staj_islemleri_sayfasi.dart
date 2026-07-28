import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/staj_basvurusu.dart';
import '../providers/obs_saglayici.dart';

class StajIslemleriSayfasi extends StatelessWidget {
  const StajIslemleriSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (
        BuildContext context,
        ObsSaglayici saglayici,
        Widget? child,
      ) {
        return Scaffold(
          body: _sayfaGovdesi(
            context: context,
            saglayici: saglayici,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: saglayici.stajBasvurusuIslemdeMi
                ? null
                : () => _basvuruFormunuAc(context),
            icon: saglayici.stajBasvurusuIslemdeMi
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.add),
            label: Text(
              saglayici.stajBasvurusuIslemdeMi
                  ? 'İşleniyor'
                  : 'Yeni Staj Başvurusu',
            ),
          ),
        );
      },
    );
  }

  Widget _sayfaGovdesi({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    if (saglayici.stajBasvurulariYukleniyor &&
        saglayici.stajBasvurulari.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (saglayici.stajBasvurulariHatasi != null &&
        saglayici.stajBasvurulari.isEmpty) {
      return _hataGorunumu(
        saglayici: saglayici,
      );
    }

    if (saglayici.stajBasvurulari.isEmpty) {
      return _bosListeGorunumu(
        saglayici: saglayici,
      );
    }

    return RefreshIndicator(
      onRefresh: saglayici.stajBasvurulariniYukle,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          100,
        ),
        itemCount: saglayici.stajBasvurulari.length + 1,
        itemBuilder: (
          BuildContext context,
          int index,
        ) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(
                bottom: 12,
              ),
              child: Text(
                'Staj Başvurularım',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          final StajBasvurusu basvuru =
              saglayici.stajBasvurulari[index - 1];

          return _stajKarti(
            context: context,
            saglayici: saglayici,
            basvuru: basvuru,
          );
        },
      ),
    );
  }

  Widget _stajKarti({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required StajBasvurusu basvuru,
  }) {
    final Color durumRengi = _durumRengi(
      basvuru.durum,
    );

    return Card(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: durumRengi.withValues(
            alpha: 0.35,
          ),
        ),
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
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: durumRengi.withValues(
                      alpha: 0.14,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _durumIkonu(basvuru.durum),
                    color: durumRengi,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        basvuru.stajTuruMetni,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        basvuru.kurumAdi,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: durumRengi.withValues(
                      alpha: 0.14,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    basvuru.durumMetni,
                    style: TextStyle(
                      color: durumRengi,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _bilgiSatiri(
              ikon: Icons.date_range_outlined,
              baslik: 'Staj tarihleri',
              deger:
                  '${_tarihMetni(basvuru.baslangicTarihi)}'
                  ' - '
                  '${_tarihMetni(basvuru.bitisTarihi)}',
            ),
            const SizedBox(height: 10),
            _bilgiSatiri(
              ikon: Icons.work_history_outlined,
              baslik: 'Süre',
              deger: '${basvuru.isGunu} iş günü',
            ),
            const SizedBox(height: 10),
            _bilgiSatiri(
              ikon: Icons.send_outlined,
              baslik: 'Başvuru tarihi',
              deger: _tarihSaatMetni(
                basvuru.basvuruTarihi,
              ),
            ),
            if (basvuru.aciklama != null &&
                basvuru.aciklama!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  basvuru.aciklama!,
                  style: const TextStyle(
                    fontSize: 13,
                  ),
                ),
              ),
            ],
            if (basvuru.bekliyorMu) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: saglayici.stajBasvurusuIslemdeMi
                      ? null
                      : () => _iptalOnayiGoster(
                            context: context,
                            saglayici: saglayici,
                            basvuru: basvuru,
                          ),
                  icon: const Icon(
                    Icons.cancel_outlined,
                  ),
                  label: const Text(
                    'Başvuruyu İptal Et',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bilgiSatiri({
    required IconData ikon,
    required String baslik,
    required String deger,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ikon,
          size: 19,
          color: Colors.grey,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
              children: [
                TextSpan(
                  text: '$baslik: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: deger,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _hataGorunumu({
    required ObsSaglayici saglayici,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            const Text(
              'Staj başvuruları alınamadı.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              saglayici.stajBasvurulariHatasi ??
                  'Bilinmeyen bir hata oluştu.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed:
                  saglayici.stajBasvurulariniYukle,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bosListeGorunumu({
    required ObsSaglayici saglayici,
  }) {
    return RefreshIndicator(
      onRefresh: saglayici.stajBasvurulariniYukle,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          24,
          24,
          24,
          110,
        ),
        children: const [
          SizedBox(height: 130),
          Icon(
            Icons.business_center_outlined,
            size: 72,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Staj başvurusu bulunamadı.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Yeni Staj Başvurusu düğmesini '
            'kullanarak başvuru oluşturabilirsin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _basvuruFormunuAc(
    BuildContext context,
  ) async {
    final ScaffoldMessengerState messenger =
        ScaffoldMessenger.of(context);

    final bool? basarili =
        await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext modalContext) {
        return const _YeniStajBasvurusuFormu();
      },
    );

    if (basarili == true) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Staj başvurusu başarıyla oluşturuldu.',
            ),
          ),
        );
    }
  }

  Future<void> _iptalOnayiGoster({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required StajBasvurusu basvuru,
  }) async {
    final ScaffoldMessengerState messenger =
        ScaffoldMessenger.of(context);

    final bool? onaylandi = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Başvuruyu iptal et',
          ),
          content: Text(
            '${basvuru.stajTuruMetni} başvurusunu '
            'iptal etmek istediğine emin misin?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('İptal Et'),
            ),
          ],
        );
      },
    );

    if (onaylandi != true) {
      return;
    }

    try {
      await saglayici.stajBasvurusunuIptalEt(
        basvuru.id,
      );

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Staj başvurusu iptal edildi.',
            ),
          ),
        );
    } catch (hata) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _hataMetni(hata),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
    }
  }

  Color _durumRengi(String durum) {
    switch (durum) {
      case 'ONAYLANDI':
        return Colors.blue;
      case 'REDDEDILDI':
        return Colors.redAccent;
      case 'TAMAMLANDI':
        return Colors.green;
      case 'IPTAL_EDILDI':
        return Colors.grey;
      case 'BEKLIYOR':
      default:
        return Colors.orange;
    }
  }

  IconData _durumIkonu(String durum) {
    switch (durum) {
      case 'ONAYLANDI':
        return Icons.verified_outlined;
      case 'REDDEDILDI':
        return Icons.highlight_off;
      case 'TAMAMLANDI':
        return Icons.check_circle_outline;
      case 'IPTAL_EDILDI':
        return Icons.cancel_outlined;
      case 'BEKLIYOR':
      default:
        return Icons.hourglass_top;
    }
  }

  String _tarihMetni(DateTime? tarih) {
    if (tarih == null) {
      return '-';
    }

    final String gun =
        tarih.day.toString().padLeft(2, '0');
    final String ay =
        tarih.month.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year}';
  }

  String _tarihSaatMetni(DateTime? tarih) {
    if (tarih == null) {
      return '-';
    }

    final String saat =
        tarih.hour.toString().padLeft(2, '0');
    final String dakika =
        tarih.minute.toString().padLeft(2, '0');

    return '${_tarihMetni(tarih)} $saat:$dakika';
  }

  String _hataMetni(Object hata) {
    return hata
        .toString()
        .replaceFirst('Exception: ', '');
  }
}

class _YeniStajBasvurusuFormu
    extends StatefulWidget {
  const _YeniStajBasvurusuFormu();

  @override
  State<_YeniStajBasvurusuFormu> createState() =>
      _YeniStajBasvurusuFormuState();
}

class _YeniStajBasvurusuFormuState
    extends State<_YeniStajBasvurusuFormu> {
  final GlobalKey<FormState> _formAnahtari =
      GlobalKey<FormState>();

  final TextEditingController _kurumController =
      TextEditingController();

  final TextEditingController _isGunuController =
      TextEditingController(text: '20');

  final TextEditingController _aciklamaController =
      TextEditingController();

  String _stajTuru = 'YAZ_STAJI_1';
  DateTime? _baslangicTarihi;
  DateTime? _bitisTarihi;
  bool _gonderiliyor = false;
  String? _hataMesaji;

  @override
  void dispose() {
    _kurumController.dispose();
    _isGunuController.dispose();
    _aciklamaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double klavyeYuksekligi =
        MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        klavyeYuksekligi + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formAnahtari,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Text(
                'Yeni Staj Başvurusu',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _stajTuru,
                decoration: const InputDecoration(
                  labelText: 'Staj türü',
                  border: OutlineInputBorder(),
                  prefixIcon:
                      Icon(Icons.category_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'YAZ_STAJI_1',
                    child: Text('Yaz Stajı I'),
                  ),
                  DropdownMenuItem(
                    value: 'YAZ_STAJI_2',
                    child: Text('Yaz Stajı II'),
                  ),
                  DropdownMenuItem(
                    value: 'ISYERI_EGITIMI',
                    child: Text(
                      'İş Yeri Eğitimi',
                    ),
                  ),
                ],
                onChanged: _gonderiliyor
                    ? null
                    : (String? deger) {
                        if (deger == null) {
                          return;
                        }

                        setState(() {
                          _stajTuru = deger;
                          _hataMesaji = null;
                        });
                      },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _kurumController,
                enabled: !_gonderiliyor,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Kurum adı',
                  hintText: 'Örnek: Metro İstanbul',
                  border: OutlineInputBorder(),
                  prefixIcon:
                      Icon(Icons.business_outlined),
                ),
                validator: (String? deger) {
                  if (deger == null ||
                      deger.trim().isEmpty) {
                    return 'Kurum adı boş olamaz.';
                  }

                  if (deger.trim().length > 255) {
                    return 'Kurum adı en fazla '
                        '255 karakter olabilir.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _tarihAlani(
                      baslik: 'Başlangıç tarihi',
                      tarih: _baslangicTarihi,
                      onTap: _gonderiliyor
                          ? null
                          : () => _tarihSec(
                                baslangicMi: true,
                              ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _tarihAlani(
                      baslik: 'Bitiş tarihi',
                      tarih: _bitisTarihi,
                      onTap: _gonderiliyor
                          ? null
                          : () => _tarihSec(
                                baslangicMi: false,
                              ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _isGunuController,
                enabled: !_gonderiliyor,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'İş günü sayısı',
                  border: OutlineInputBorder(),
                  prefixIcon:
                      Icon(Icons.timelapse_outlined),
                ),
                validator: (String? deger) {
                  final int? isGunu = int.tryParse(
                    deger?.trim() ?? '',
                  );

                  if (isGunu == null) {
                    return 'Geçerli bir sayı gir.';
                  }

                  if (isGunu <= 0 ||
                      isGunu > 120) {
                    return '1 ile 120 arasında olmalı.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _aciklamaController,
                enabled: !_gonderiliyor,
                minLines: 3,
                maxLines: 5,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Açıklama (isteğe bağlı)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                  prefixIcon:
                      Icon(Icons.notes_outlined),
                ),
              ),
              if (_hataMesaji != null) ...[
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(
                      alpha: 0.12,
                    ),
                    borderRadius:
                        BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.redAccent.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                  child: Text(
                    _hataMesaji!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      _gonderiliyor ? null : _gonder,
                  icon: _gonderiliyor
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _gonderiliyor
                        ? 'Gönderiliyor'
                        : 'Başvuruyu Gönder',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarihAlani({
    required String baslik,
    required DateTime? tarih,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: baslik,
          border: const OutlineInputBorder(),
          prefixIcon:
              const Icon(Icons.event_outlined),
        ),
        child: Text(
          tarih == null
              ? 'Tarih seç'
              : _tarihMetni(tarih),
          style: TextStyle(
            color: tarih == null
                ? Colors.grey
                : null,
          ),
        ),
      ),
    );
  }

  Future<void> _tarihSec({
    required bool baslangicMi,
  }) async {
    final DateTime bugun = DateTime.now();

    final DateTime ilkTarih = baslangicMi
        ? (_baslangicTarihi ?? bugun)
        : (_bitisTarihi ??
            _baslangicTarihi ??
            bugun);

    final DateTime? secilenTarih =
        await showDatePicker(
      context: context,
      initialDate: ilkTarih,
      firstDate: DateTime(
        bugun.year - 1,
      ),
      lastDate: DateTime(
        bugun.year + 5,
        12,
        31,
      ),
    );

    if (secilenTarih == null ||
        !mounted) {
      return;
    }

    setState(() {
      _hataMesaji = null;

      if (baslangicMi) {
        _baslangicTarihi = secilenTarih;

        if (_bitisTarihi != null &&
            _bitisTarihi!.isBefore(
              secilenTarih,
            )) {
          _bitisTarihi = null;
        }
      } else {
        _bitisTarihi = secilenTarih;
      }
    });
  }

  Future<void> _gonder() async {
    FocusScope.of(context).unfocus();

    final bool formGecerli =
        _formAnahtari.currentState
                ?.validate() ??
            false;

    if (!formGecerli) {
      return;
    }

    if (_baslangicTarihi == null ||
        _bitisTarihi == null) {
      setState(() {
        _hataMesaji =
            'Başlangıç ve bitiş tarihlerini seç.';
      });
      return;
    }

    if (_bitisTarihi!.isBefore(
      _baslangicTarihi!,
    )) {
      setState(() {
        _hataMesaji =
            'Bitiş tarihi başlangıç '
            'tarihinden önce olamaz.';
      });
      return;
    }

    final ObsSaglayici saglayici =
        context.read<ObsSaglayici>();

    if (saglayici.bekleyenStajBasvurusuVarMi(
      _stajTuru,
    )) {
      setState(() {
        _hataMesaji =
            'Bu staj türü için zaten '
            'bekleyen bir başvurun var.';
      });
      return;
    }

    setState(() {
      _gonderiliyor = true;
      _hataMesaji = null;
    });

    try {
      await saglayici.stajBasvurusuOlustur(
        stajTuru: _stajTuru,
        kurumAdi: _kurumController.text,
        baslangicTarihi: _baslangicTarihi!,
        bitisTarihi: _bitisTarihi!,
        isGunu: int.parse(
          _isGunuController.text.trim(),
        ),
        aciklama: _aciklamaController.text,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (hata) {
      if (!mounted) {
        return;
      }

      setState(() {
        _hataMesaji = hata
            .toString()
            .replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _gonderiliyor = false;
        });
      }
    }
  }

  String _tarihMetni(DateTime tarih) {
    final String gun =
        tarih.day.toString().padLeft(2, '0');
    final String ay =
        tarih.month.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year}';
  }
}
