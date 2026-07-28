package com.kampus.obs.notlar;

import com.kampus.obs.common.DersKatalogu;
import com.kampus.obs.ogrenci.OgrenciRepository;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Demo öğrencisinin 1-4. yarıyıl not geçmişini müfredatla birebir eşitler.
 *
 * Eski sürümlerden kalmış, müfredatta bulunmayan veya aynı ders için tekrar
 * eden kayıtları temizler. Böylece "1. Dönem" ve "1. Yarıyıl" gibi iki ayrı
 * seçenek oluşmaz.
 */
@Component
@Order(3)
public class NotVeriTutarliligiBaslaticisi implements ApplicationRunner {

    private static final String ORNEK_OGRENCI_NO = "20231024050";
    private static final int AKTIF_YARIYIL = 4;

    private final OgrenciRepository ogrenciRepository;
    private final NotRepository notRepository;

    public NotVeriTutarliligiBaslaticisi(
            OgrenciRepository ogrenciRepository,
            NotRepository notRepository
    ) {
        this.ogrenciRepository = ogrenciRepository;
        this.notRepository = notRepository;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (ogrenciRepository.findByOgrenciNo(ORNEK_OGRENCI_NO).isEmpty()) {
            return;
        }

        List<NotTaslagi> taslaklar = notTaslaklari();
        Map<String, NotTaslagi> taslaklarKodaGore = new LinkedHashMap<>();
        for (NotTaslagi taslak : taslaklar) {
            taslaklarKodaGore.put(
                    DersKatalogu.normalizeEt(taslak.dersKodu()),
                    taslak
            );
        }

        List<NotKaydi> mevcutKayitlar = notRepository
                .findByOgrenciNoOrderByDonemAdiAscDersKoduAsc(
                        ORNEK_OGRENCI_NO
                );

        Map<String, NotKaydi> ilkKayitKodaGore = new LinkedHashMap<>();
        List<NotKaydi> silinecekKayitlar = new ArrayList<>();

        for (NotKaydi kayit : mevcutKayitlar) {
            String dersKodu = kayit.getDersKodu();
            if (dersKodu == null || dersKodu.isBlank()) {
                silinecekKayitlar.add(kayit);
                continue;
            }

            String normalizeKod = DersKatalogu.normalizeEt(dersKodu);

            // Demo öğrencisinin not listesinde yalnızca hazırlanan 20 ders bulunur.
            // Eski deneme dersleri, eski dönem adlarını da beraberinde taşıdığı için
            // burada temizlenir.
            if (!taslaklarKodaGore.containsKey(normalizeKod)) {
                silinecekKayitlar.add(kayit);
                continue;
            }

            NotKaydi oncekiKayit = ilkKayitKodaGore.putIfAbsent(
                    normalizeKod,
                    kayit
            );
            if (oncekiKayit != null) {
                // Aynı ders kodundan birden fazla kayıt varsa yalnızca biri kalır.
                silinecekKayitlar.add(kayit);
            }
        }

        if (!silinecekKayitlar.isEmpty()) {
            notRepository.deleteAll(silinecekKayitlar);
        }

        List<NotKaydi> kaydedilecekler = new ArrayList<>();
        for (NotTaslagi taslak : taslaklar) {
            DersKatalogu.DersTanimi tanim = DersKatalogu
                    .dersBul(taslak.dersKodu())
                    .orElseThrow();

            String normalizeKod = DersKatalogu.normalizeEt(tanim.dersKodu());
            NotKaydi kayit = ilkKayitKodaGore.get(normalizeKod);

            if (kayit == null) {
                kayit = new NotKaydi();
                kayit.setOgrenciNo(ORNEK_OGRENCI_NO);
            }

            kayit.setDersKodu(tanim.dersKodu());
            kayit.setDersAdi(tanim.dersAdi());
            kayit.setKredi(tanim.kredi());
            kayit.setDonemAdi(DersKatalogu.donemAdi(tanim.yariyil()));
            kayit.setAktifDonem(tanim.yariyil() == AKTIF_YARIYIL);

            // Eski test notları ve elle girilmiş çelişkili harf notları kalmasın.
            // Harf notu, vize-final ortalamasından otomatik hesaplanır.
            kayit.setVize(taslak.vize());
            kayit.setFinalNotu(taslak.finalNotu());
            kayit.setHarfKesen(null);

            kaydedilecekler.add(kayit);
        }

        notRepository.saveAll(kaydedilecekler);
    }

    private List<NotTaslagi> notTaslaklari() {
        return List.of(
                new NotTaslagi("CENG101", 90, 95),
                new NotTaslagi("CENG103", 88, 90),
                new NotTaslagi("MATH101", 70, 80),
                new NotTaslagi("PHYS101", 75, 82),
                new NotTaslagi("ENG101", 90, 92),

                new NotTaslagi("CENG102", 82, 86),
                new NotTaslagi("CENG104", 78, 84),
                new NotTaslagi("MATH102", 72, 78),
                new NotTaslagi("PHYS102", 68, 74),
                new NotTaslagi("ENG102", 88, 90),

                new NotTaslagi("CENG201", 76, 82),
                new NotTaslagi("CENG203", 80, 84),
                new NotTaslagi("CENG205", 74, 80),
                new NotTaslagi("MATH201", 70, 76),
                new NotTaslagi("STAT201", 84, 88),

                new NotTaslagi("CENG202", 85, 90),
                new NotTaslagi("CENG204", 75, 85),
                new NotTaslagi("CENG206", 78, 84),
                new NotTaslagi("CENG208", 82, 88),
                new NotTaslagi("MATH202", 74, 80)
        );
    }

    private record NotTaslagi(
            String dersKodu,
            double vize,
            double finalNotu
    ) {
    }
}
