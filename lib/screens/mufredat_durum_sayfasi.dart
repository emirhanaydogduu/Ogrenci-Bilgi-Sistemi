import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mufredat_durumu.dart';
import '../providers/obs_saglayici.dart';

class MufredatDurumSayfasi extends StatelessWidget {
  const MufredatDurumSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        return RefreshIndicator(
          onRefresh: saglayici.mufredatDurumunuYukle,
          child: _icerikOlustur(context: context, saglayici: saglayici),
        );
      },
    );
  }

  Widget _icerikOlustur({
    required BuildContext context,
    required ObsSaglayici saglayici,
  }) {
    if (saglayici.mufredatDurumuYukleniyor &&
        saglayici.mufredatDurumu == null) {
      return ListView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        children: <Widget>[
          SizedBox(height: 180),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final MufredatDurumu? mufredat = saglayici.mufredatDurumu;

    if (mufredat == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const SizedBox(height: 80),
          _hataKarti(
            context: context,
            mesaj:
                saglayici.mufredatDurumuHatasi ??
                'Müfredat bilgisi bulunamadı.',
            tekrarDene: saglayici.mufredatDurumunuYukle,
          ),
        ],
      );
    }

    final List<MapEntry<int, List<MufredatDersiDurumu>>> yariyillar =
        mufredat.yariyillaraGoreDersler.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        _ozetKarti(context: context, mufredat: mufredat),
        const SizedBox(height: 16),
        _durumOzetleri(context: context, mufredat: mufredat),
        const SizedBox(height: 16),
        ...yariyillar.map((MapEntry<int, List<MufredatDersiDurumu>> entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _yariyilKarti(
              context: context,
              yariyil: entry.key,
              dersler: entry.value,
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _ozetKarti({
    required BuildContext context,
    required MufredatDurumu mufredat,
  }) {
    final ColorScheme renkSemasi = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: renkSemasi.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.schema_outlined, color: renkSemasi.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      mufredat.bolum,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${mufredat.mufredatYili} müfredatı',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Text(
                mufredat.ilerlemeYuzdesiMetni,
                style: TextStyle(
                  color: renkSemasi.primary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: mufredat.ilerlemeOrani,
              minHeight: 11,
              backgroundColor: Theme.of(
                context,
              ).dividerColor.withValues(alpha: 0.25),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${mufredat.tamamlananAkts} / '
                '${mufredat.toplamAkts} AKTS',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${mufredat.dersler.length} ders',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _aktsKutusu(
                  context: context,
                  baslik: 'Zorunlu',
                  tamamlanan: mufredat.zorunluTamamlananAkts,
                  toplam: mufredat.zorunluToplamAkts,
                  renk: Colors.orange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _aktsKutusu(
                  context: context,
                  baslik: 'Seçmeli',
                  tamamlanan: mufredat.secmeliTamamlananAkts,
                  toplam: mufredat.secmeliToplamAkts,
                  renk: Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _aktsKutusu({
    required BuildContext context,
    required String baslik,
    required int tamamlanan,
    required int toplam,
    required Color renk,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            baslik,
            style: TextStyle(
              color: renk,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '$tamamlanan / $toplam AKTS',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _durumOzetleri({
    required BuildContext context,
    required MufredatDurumu mufredat,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        _durumRozeti(
          ikon: Icons.check_circle_outline,
          metin: '${mufredat.basariliDersSayisi} başarılı',
          renk: Colors.green,
        ),
        _durumRozeti(
          ikon: Icons.highlight_off_outlined,
          metin: '${mufredat.basarisizDersSayisi} başarısız',
          renk: Colors.redAccent,
        ),
        _durumRozeti(
          ikon: Icons.schedule_outlined,
          metin: '${mufredat.alinanDersSayisi} alınıyor',
          renk: Colors.orange,
        ),
        _durumRozeti(
          ikon: Icons.radio_button_unchecked,
          metin: '${mufredat.alinmayanDersSayisi} alınmadı',
          renk: Colors.grey,
        ),
      ],
    );
  }

  Widget _durumRozeti({
    required IconData ikon,
    required String metin,
    required Color renk,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: renk.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(ikon, color: renk, size: 17),
          const SizedBox(width: 6),
          Text(
            metin,
            style: TextStyle(
              color: renk,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _yariyilKarti({
    required BuildContext context,
    required int yariyil,
    required List<MufredatDersiDurumu> dersler,
  }) {
    final int toplamAkts = dersler.fold<int>(
      0,
      (int toplam, MufredatDersiDurumu ders) => toplam + ders.akts,
    );

    final int tamamlananAkts = dersler
        .where((MufredatDersiDurumu ders) => ders.basariliMi)
        .fold<int>(
          0,
          (int toplam, MufredatDersiDurumu ders) => toplam + ders.akts,
        );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: ExpansionTile(
        initiallyExpanded: yariyil <= 2,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
        leading: CircleAvatar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.12),
          child: Text(
            '$yariyil',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          '$yariyil. Yarıyıl',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$tamamlananAkts / $toplamAkts AKTS tamamlandı',
          style: const TextStyle(fontSize: 12),
        ),
        children: dersler
            .map(
              (MufredatDersiDurumu ders) =>
                  _dersSatiri(context: context, ders: ders),
            )
            .toList(),
      ),
    );
  }

  Widget _dersSatiri({
    required BuildContext context,
    required MufredatDersiDurumu ders,
  }) {
    final Color durumRengi = _durumRengi(ders.durum);
    final IconData durumIkonu = _durumIkonu(ders.durum);

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: durumRengi.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: durumRengi.withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: durumRengi.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(durumIkonu, color: durumRengi, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${ders.dersKodu} - ${ders.dersAdi}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    _kucukEtiket(
                      metin: '${ders.akts} AKTS',
                      renk: Theme.of(context).colorScheme.primary,
                    ),
                    _kucukEtiket(
                      metin: '${ders.kredi} kredi',
                      renk: Colors.blueGrey,
                    ),
                    _kucukEtiket(
                      metin: ders.dersTuruMetni,
                      renk: ders.zorunluMu ? Colors.orange : Colors.purple,
                    ),
                    if (ders.donemAdi?.trim().isNotEmpty == true)
                      _kucukEtiket(metin: ders.donemAdi!, renk: Colors.teal),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: durumRengi.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              ders.durumMetni,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: durumRengi,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kucukEtiket({required String metin, required Color renk}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        metin,
        style: TextStyle(
          color: renk,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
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
          children: <Widget>[
            Icon(
              Icons.schema_outlined,
              size: 54,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 14),
            const Text(
              'Müfredat bilgisi yüklenemedi',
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

  Color _durumRengi(String durum) {
    switch (durum) {
      case 'BASARILI':
        return Colors.green;
      case 'BASARISIZ':
        return Colors.redAccent;
      case 'ALINIYOR':
        return Colors.orange;
      case 'ALINMADI':
      default:
        return Colors.grey;
    }
  }

  IconData _durumIkonu(String durum) {
    switch (durum) {
      case 'BASARILI':
        return Icons.check;
      case 'BASARISIZ':
        return Icons.close;
      case 'ALINIYOR':
        return Icons.schedule;
      case 'ALINMADI':
      default:
        return Icons.radio_button_unchecked;
    }
  }
}
