package com.kampus.obs.notlar;

import com.kampus.obs.common.DersKatalogu;
import com.kampus.obs.ders.Ders;
import com.kampus.obs.ders.DersRepository;
import com.kampus.obs.ogrenci.OgrenciRepository;
import java.util.ArrayList;
import java.util.List;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Demo öğrencisinin hiç not kaydı yoksa örnek veriyi bir kez oluşturur.
 * Var olan notları değiştirmez veya silmez.
 */
@Component
@Order(3)
public class NotVeriTutarliligiBaslaticisi implements ApplicationRunner {

    private static final String ORNEK_OGRENCI_NO = "20231024050";
    private static final int AKTIF_YARIYIL = 4;

    private final OgrenciRepository ogrenciRepository;
    private final NotRepository notRepository;
    private final DersRepository dersRepository;

    public NotVeriTutarliligiBaslaticisi(
            OgrenciRepository ogrenciRepository,
            NotRepository notRepository,
            DersRepository dersRepository
    ) {
        this.ogrenciRepository = ogrenciRepository;
        this.notRepository = notRepository;
        this.dersRepository = dersRepository;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (ogrenciRepository.findByOgrenciNo(ORNEK_OGRENCI_NO).isEmpty()) {
            return;
        }

        if (!notRepository
                .findByOgrenciNoOrderByDonemAdiAscDers_KodAsc(ORNEK_OGRENCI_NO)
                .isEmpty()) {
            return;
        }

        List<NotKaydi> kayitlar = new ArrayList<>();
        for (NotTaslagi taslak : notTaslaklari()) {
            DersKatalogu.DersTanimi tanim = DersKatalogu
                    .dersBul(taslak.dersKodu())
                    .orElseThrow();

            Ders ders = dersRepository.findByKodIgnoreCase(tanim.dersKodu())
                    .orElseThrow();

            NotKaydi kayit = new NotKaydi();
            kayit.setOgrenciNo(ORNEK_OGRENCI_NO);
            kayit.setDers(ders);
            kayit.setDonemAdi(DersKatalogu.donemAdi(tanim.yariyil()));
            kayit.setAktifDonem(tanim.yariyil() == AKTIF_YARIYIL);
            kayit.setVize(taslak.vize());
            kayit.setFinalNotu(taslak.finalNotu());
            kayit.setHarfKesen(null);
            kayitlar.add(kayit);
        }

        notRepository.saveAll(kayitlar);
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

    private record NotTaslagi(String dersKodu, double vize, double finalNotu) {
    }
}
