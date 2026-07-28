import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kampus_karti.dart';
import '../models/yemekhane_menusu.dart';
import '../providers/obs_saglayici.dart';

class KampusKartSayfasi extends StatelessWidget {
  final String ogrenciAd;
  final String ogrenciNo;

  const KampusKartSayfasi({
    super.key,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });

  Future<void> _verileriYenile(
    ObsSaglayici saglayici,
  ) async {
    await Future.wait([
      saglayici.kampusKartiniYukle(),
      saglayici.bugununYemekhaneMenusunuYukle(),
    ]);
  }

  void _qrKodGoster(
    BuildContext context,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Geçiş QR Kodunuz',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Icon(
                Icons.qr_code_2,
                size: 200,
                color: Colors.black,
              ),
              const SizedBox(height: 20),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 30,
                  end: 0,
                ),
                duration: const Duration(seconds: 30),
                builder: (context, deger, child) {
                  return Column(
                    children: [
                      LinearProgressIndicator(
                        value: deger / 30,
                        backgroundColor: Colors.grey[300],
                        color: deger > 10
                            ? Colors.green
                            : Colors.red,
                        minHeight: 10,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Karekod ${deger.ceil()} saniye içinde yenilenecek',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  );
                },
                onEnd: () {
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'QR kodun süresi doldu.',
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Kapat'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _bakiyeYuklemePenceresiniAc(
    BuildContext context,
  ) async {
    // Provider nesnesini modal açılmadan önce alıyoruz.
    // Modal içinde Consumer/watch kullanmıyoruz.
    final saglayici = context.read<ObsSaglayici>();

    final yuklenenTutar = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (modalContext) {
        return _BakiyeYuklemeFormu(
          saglayici: saglayici,
        );
      },
    );

    if (yuklenenTutar == null || !context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${yuklenenTutar.toStringAsFixed(2)} TL bakiye yüklendi.',
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        final karanlikModMu =
            Theme.of(context).brightness == Brightness.dark;

        return RefreshIndicator(
          onRefresh: () => _verileriYenile(saglayici),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _kampusKartiBolumu(
                context: context,
                saglayici: saglayici,
              ),
              const SizedBox(height: 30),
              _yemekhaneBasligi(
                context: context,
                menu: saglayici.bugununYemekhaneMenusu,
              ),
              const SizedBox(height: 16),
              _yemekhaneBolumu(
                context: context,
                saglayici: saglayici,
                karanlikModMu: karanlikModMu,
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _kampusKartiBolumu({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    if (saglayici.kampusKartiYukleniyor &&
        saglayici.kampusKarti == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    final kart = saglayici.kampusKarti;

    if (kart == null) {
      return _hataKarti(
        context: context,
        ikon: Icons.credit_card_off,
        baslik: 'Kampüs kartı yüklenemedi',
        mesaj: saglayici.kampusKartiHatasi ??
            'Öğrenciye ait kampüs kartı bulunamadı.',
        tekrarDene: saglayici.kampusKartiniYukle,
      );
    }

    return _kampusKarti(
      context: context,
      kart: kart,
      islemdeMi: saglayici.kampusKartiIslemdeMi,
    );
  }

  Widget _kampusKarti({
    required BuildContext context,
    required KampusKarti kart,
    required bool islemdeMi,
  }) {
    final aktifMi = kart.aktifMi;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: aktifMi
            ? const Color(0xFF1E3A8A)
            : Colors.blueGrey.shade700,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 30,
              ),
              const Spacer(),
              Text(
                'KAMPÜSKART',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: aktifMi
                      ? Colors.green.withValues(alpha: 0.25)
                      : Colors.red.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: aktifMi
                        ? Colors.greenAccent
                        : Colors.redAccent,
                  ),
                ),
                child: Text(
                  kart.durumMetni,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            'Güncel Bakiye',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          Text(
            kart.bakiyeMetni,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 30),
          LayoutBuilder(
            builder: (context, constraints) {
              final darAlan = constraints.maxWidth < 430;

              final ogrenciBilgisi = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ogrenciAd.toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ogrenciNo,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              );

              final butonlar = Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: aktifMi && !islemdeMi
                        ? () => _qrKodGoster(context)
                        : null,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('QR ÜRET'),
                  ),
                  ElevatedButton.icon(
                    onPressed: aktifMi && !islemdeMi
                        ? () => _bakiyeYuklemePenceresiniAc(
                              context,
                            )
                        : null,
                    icon: const Icon(Icons.add_card),
                    label: const Text('BAKİYE YÜKLE'),
                  ),
                ],
              );

              if (darAlan) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ogrenciBilgisi,
                    const SizedBox(height: 18),
                    butonlar,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: ogrenciBilgisi),
                  const SizedBox(width: 16),
                  Flexible(child: butonlar),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _yemekhaneBasligi({
    required BuildContext context,
    required YemekhaneMenusu? menu,
  }) {
    final tarihMetni = menu?.tarihMetni ??
        _tarihMetniOlustur(
          DateTime.now(),
        );

    return Row(
      children: [
        const Expanded(
          child: Text(
            'Günün Yemek Menüsü',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text(
          tarihMetni,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey
                : Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _yemekhaneBolumu({
    required BuildContext context,
    required ObsSaglayici saglayici,
    required bool karanlikModMu,
  }) {
    if (saglayici.yemekhaneMenusuYukleniyor &&
        saglayici.bugununYemekhaneMenusu == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    final menu = saglayici.bugununYemekhaneMenusu;

    if (menu == null) {
      return _hataKarti(
        context: context,
        ikon: Icons.no_meals_outlined,
        baslik: 'Yemekhane menüsü bulunamadı',
        mesaj: saglayici.yemekhaneMenusuHatasi ??
            'Bugün için aktif bir yemek menüsü bulunmuyor.',
        tekrarDene: saglayici.bugununYemekhaneMenusunuYukle,
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _yemekSatiriOlustur(
            ikon: Icons.soup_kitchen,
            yemekAdi: menu.baslangicYemegi,
            tur: 'Başlangıç',
            karanlikModMu: karanlikModMu,
          ),
          const Divider(height: 1),
          _yemekSatiriOlustur(
            ikon: Icons.set_meal,
            yemekAdi: menu.anaYemek,
            tur: 'Ana Yemek',
            karanlikModMu: karanlikModMu,
          ),
          const Divider(height: 1),
          _yemekSatiriOlustur(
            ikon: Icons.rice_bowl,
            yemekAdi: menu.yardimciYemek,
            tur: 'Yardımcı Yemek',
            karanlikModMu: karanlikModMu,
          ),
          const Divider(height: 1),
          _yemekSatiriOlustur(
            ikon: Icons.apple,
            yemekAdi: menu.tatliVeyaMeyve,
            tur: 'Tatlı / Meyve',
            karanlikModMu: karanlikModMu,
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF4ADE80).withValues(alpha: 0.15),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                if (menu.vejetaryenSecenekVarMi)
                  Text(
                    '🌱 Vejetaryen: ${menu.vejetaryenYemek}',
                    style: TextStyle(
                      color: karanlikModMu
                          ? const Color(0xFF4ADE80)
                          : Colors.green[800],
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  const Text(
                    'Vejetaryen seçenek belirtilmemiş.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                Text(
                  '🔥 ${menu.kaloriMetni}',
                  style: const TextStyle(
                    color: Colors.orange,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _yemekSatiriOlustur({
    required IconData ikon,
    required String yemekAdi,
    required String tur,
    required bool karanlikModMu,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: karanlikModMu
              ? const Color(0xFF0F172A)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          ikon,
          color: karanlikModMu
              ? Colors.white70
              : Colors.black87,
        ),
      ),
      title: Text(
        yemekAdi,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        tur,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _hataKarti({
    required BuildContext context,
    required IconData ikon,
    required String baslik,
    required String mesaj,
    required Future<void> Function() tekrarDene,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(
              ikon,
              size: 44,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              baslik,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mesaj,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: tekrarDene,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  String _tarihMetniOlustur(
    DateTime tarih,
  ) {
    final gun = tarih.day.toString().padLeft(2, '0');
    final ay = tarih.month.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year}';
  }
}

class _BakiyeYuklemeFormu extends StatefulWidget {
  final ObsSaglayici saglayici;

  const _BakiyeYuklemeFormu({
    required this.saglayici,
  });

  @override
  State<_BakiyeYuklemeFormu> createState() =>
      _BakiyeYuklemeFormuState();
}

class _BakiyeYuklemeFormuState
    extends State<_BakiyeYuklemeFormu> {
  final GlobalKey<FormState> _formAnahtari =
      GlobalKey<FormState>();

  final TextEditingController _tutarController =
      TextEditingController();

  bool _islemdeMi = false;
  String? _hataMesaji;

  @override
  void dispose() {
    _tutarController.dispose();
    super.dispose();
  }

  Future<void> _bakiyeYukle() async {
    if (_islemdeMi) {
      return;
    }

    final formGecerliMi =
        _formAnahtari.currentState?.validate() ?? false;

    if (!formGecerliMi) {
      return;
    }

    final tutar = double.parse(
      _tutarController.text
          .trim()
          .replaceAll(',', '.'),
    );

    setState(() {
      _islemdeMi = true;
      _hataMesaji = null;
    });

    try {
      await widget.saglayici.kampusKartinaBakiyeYukle(
        tutar,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(tutar);
    } catch (hata) {
      if (!mounted) {
        return;
      }

      setState(() {
        _hataMesaji = hata
            .toString()
            .replaceFirst('Exception: ', '');
        _islemdeMi = false;
      });
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formAnahtari,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Kampüs Kartına Bakiye Yükle',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _islemdeMi
                      ? null
                      : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  tooltip: 'Kapat',
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Test amacıyla yüklenecek tutarı gir.',
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _tutarController,
              enabled: !_islemdeMi,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _bakiyeYukle(),
              decoration: const InputDecoration(
                labelText: 'Tutar',
                hintText: 'Örnek: 50.00',
                suffixText: 'TL',
                border: OutlineInputBorder(),
              ),
              validator: (deger) {
                final metin = deger
                        ?.trim()
                        .replaceAll(',', '.') ??
                    '';

                final tutar = double.tryParse(metin);

                if (tutar == null) {
                  return 'Geçerli bir tutar gir.';
                }

                if (tutar <= 0) {
                  return 'Tutar sıfırdan büyük olmalı.';
                }

                return null;
              },
            ),
            if (_hataMesaji != null) ...[
              const SizedBox(height: 12),
              Text(
                _hataMesaji!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _islemdeMi
                    ? null
                    : _bakiyeYukle,
                icon: _islemdeMi
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add_card),
                label: Text(
                  _islemdeMi
                      ? 'Yükleniyor...'
                      : 'Bakiye Yükle',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

