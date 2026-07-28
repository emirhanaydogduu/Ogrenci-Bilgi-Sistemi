import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mezuniyet_durumu.dart';
import '../providers/obs_saglayici.dart';

class MezuniyetIlerlemeSayfasi extends StatelessWidget {
  const MezuniyetIlerlemeSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        return RefreshIndicator(
          onRefresh: saglayici.mezuniyetDurumunuYukle,
          child: _sayfaIcerigi(context: context, saglayici: saglayici),
        );
      },
    );
  }

  Widget _sayfaIcerigi({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    if (saglayici.mezuniyetDurumuYukleniyor &&
        saglayici.mezuniyetDurumu == null) {
      return ListView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        children: [
          SizedBox(height: 180),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final durum = saglayici.mezuniyetDurumu;

    if (durum == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 80),
          _hataKarti(
            context: context,
            mesaj:
                saglayici.mezuniyetDurumuHatasi ??
                'Mezuniyet ilerleme bilgisi bulunamadı.',
            tekrarDene: saglayici.mezuniyetDurumunuYukle,
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _anaIlerlemeKarti(context: context, durum: durum),
        const SizedBox(height: 16),
        _dersTuruIlerlemeleri(context: context, durum: durum),
        const SizedBox(height: 16),
        _mezuniyetKosullariKarti(context: context, durum: durum),
        const SizedBox(height: 16),
        _ozetBilgilerKarti(context: context, durum: durum),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _anaIlerlemeKarti({
    required BuildContext context,
    required MezuniyetDurumu durum,
  }) {
    final renkSemasi = Theme.of(context).colorScheme;
    final ilerlemeOrani = durum.ilerlemeOrani.clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'MEZUNİYET İLERLEMESİ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: ilerlemeOrani,
                  strokeWidth: 13,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Theme.of(
                    context,
                  ).dividerColor.withValues(alpha: 0.25),
                  color: renkSemasi.primary,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${durum.tamamlananAkts}',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '/ ${durum.toplamAkts} AKTS',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    durum.ilerlemeYuzdesiMetni,
                    style: TextStyle(
                      color: renkSemasi.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: renkSemasi.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.schedule_outlined, color: renkSemasi.primary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Tahmini kalan süre: ${durum.kalanSureMetni}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: renkSemasi.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _mezuniyetDurumuRozeti(context: context, durum: durum),
        ],
      ),
    );
  }

  Widget _mezuniyetDurumuRozeti({
    required BuildContext context,
    required MezuniyetDurumu durum,
  }) {
    final basariliMi = durum.mezuniyeteUygunMu;
    final renk = basariliMi ? Colors.green : Colors.orange;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: renk.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            basariliMi
                ? Icons.verified_outlined
                : Icons.hourglass_bottom_outlined,
            color: renk,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              durum.mezuniyetDurumuMetni,
              textAlign: TextAlign.center,
              style: TextStyle(color: renk, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dersTuruIlerlemeleri({
    required BuildContext context,
    required MezuniyetDurumu durum,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final darEkran = constraints.maxWidth < 420;

        final zorunluKart = _miniIlerlemeKarti(
          context: context,
          baslik: 'Zorunlu Ders',
          ikon: Icons.menu_book_outlined,
          tamamlanan: durum.zorunluTamamlananAkts,
          toplam: durum.zorunluToplamAkts,
          oran: durum.zorunluIlerlemeOrani,
          renk: Colors.orange,
        );

        final secmeliKart = _miniIlerlemeKarti(
          context: context,
          baslik: 'Seçmeli Ders',
          ikon: Icons.auto_awesome_outlined,
          tamamlanan: durum.secmeliTamamlananAkts,
          toplam: durum.secmeliToplamAkts,
          oran: durum.secmeliIlerlemeOrani,
          renk: Colors.purple,
        );

        if (darEkran) {
          return Column(
            children: [zorunluKart, const SizedBox(height: 12), secmeliKart],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: zorunluKart),
            const SizedBox(width: 12),
            Expanded(child: secmeliKart),
          ],
        );
      },
    );
  }

  Widget _miniIlerlemeKarti({
    required BuildContext context,
    required String baslik,
    required IconData ikon,
    required int tamamlanan,
    required int toplam,
    required double oran,
    required Color renk,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Icon(ikon, color: renk, size: 30),
          const SizedBox(height: 10),
          Text(
            baslik,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: oran.clamp(0.0, 1.0),
              color: renk,
              backgroundColor: Theme.of(
                context,
              ).dividerColor.withValues(alpha: 0.25),
              minHeight: 9,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$tamamlanan / $toplam AKTS',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mezuniyetKosullariKarti({
    required BuildContext context,
    required MezuniyetDurumu durum,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.fact_check_outlined),
                SizedBox(width: 10),
                Text(
                  'Mezuniyet Koşulları',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _kosulSatiri(
              context: context,
              baslik: 'AKTS şartı',
              aciklama: '${durum.tamamlananAkts} / ${durum.toplamAkts} AKTS',
              tamamlandiMi: durum.aktsTamamlandiMi,
            ),
            const Divider(height: 24),
            _kosulSatiri(
              context: context,
              baslik: 'Genel not ortalaması',
              aciklama: '${durum.gnoMetni} / En az ${durum.minimumGnoMetni}',
              tamamlandiMi: durum.gnoYeterliMi,
            ),
            const Divider(height: 24),
            _kosulSatiri(
              context: context,
              baslik: 'Zorunlu staj',
              aciklama: durum.stajDurumuMetni,
              tamamlandiMi: durum.zorunluStajTamamlandiMi,
            ),
          ],
        ),
      ),
    );
  }

  Widget _kosulSatiri({
    required BuildContext context,
    required String baslik,
    required String aciklama,
    required bool tamamlandiMi,
  }) {
    final renk = tamamlandiMi ? Colors.green : Colors.orange;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: renk.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            tamamlandiMi ? Icons.check : Icons.schedule,
            color: renk,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(baslik, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 3),
              Text(
                aciklama,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          tamamlandiMi ? 'Tamam' : 'Eksik',
          style: TextStyle(
            color: renk,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _ozetBilgilerKarti({
    required BuildContext context,
    required MezuniyetDurumu durum,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            _bilgiSatiri(
              context: context,
              ikon: Icons.task_alt_outlined,
              baslik: 'Tamamlanan AKTS',
              deger: '${durum.tamamlananAkts}',
            ),
            const Divider(height: 24),
            _bilgiSatiri(
              context: context,
              ikon: Icons.pending_actions_outlined,
              baslik: 'Kalan AKTS',
              deger: '${durum.kalanAkts}',
            ),
            const Divider(height: 24),
            _bilgiSatiri(
              context: context,
              ikon: Icons.school_outlined,
              baslik: 'Mevcut GNO',
              deger: durum.gnoMetni,
            ),
            if (durum.guncellemeTarihi != null) ...[
              const Divider(height: 24),
              _bilgiSatiri(
                context: context,
                ikon: Icons.update_outlined,
                baslik: 'Hesaplanma zamanı',
                deger: _tarihSaatMetni(durum.guncellemeTarihi!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bilgiSatiri({
    required BuildContext context,
    required IconData ikon,
    required String baslik,
    required String deger,
  }) {
    return Row(
      children: [
        Icon(ikon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            baslik,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Text(deger, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _hataKarti({
    required BuildContext context,
    required String mesaj,
    required Future<void> Function() tekrarDene,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.school_outlined,
              size: 50,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 14),
            const Text(
              'Mezuniyet bilgisi yüklenemedi',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(mesaj, textAlign: TextAlign.center),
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

  String _tarihSaatMetni(DateTime tarih) {
    final gun = tarih.day.toString().padLeft(2, '0');
    final ay = tarih.month.toString().padLeft(2, '0');
    final saat = tarih.hour.toString().padLeft(2, '0');
    final dakika = tarih.minute.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year} $saat:$dakika';
  }
}
