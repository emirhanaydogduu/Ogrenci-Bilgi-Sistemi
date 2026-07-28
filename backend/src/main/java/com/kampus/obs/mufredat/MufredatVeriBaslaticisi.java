package com.kampus.obs.mufredat;

import com.kampus.obs.common.DersKatalogu;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class MufredatVeriBaslaticisi implements ApplicationRunner {

    private final MufredatDersiRepository repository;

    public MufredatVeriBaslaticisi(MufredatDersiRepository repository) {
        this.repository = repository;
    }

    /**
     * Sadece tablo boşken ekleme yapmak yerine her açılışta upsert uygular.
     * Böylece eski veritabanındaki yanlış ders adı/kredi değerleri de düzelir.
     */
    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        List<MufredatDersi> mevcutDersler = repository
                .findByBolumIgnoreCaseAndMufredatYiliOrderByYariyilAscDersKoduAsc(
                        DersKatalogu.BOLUM,
                        DersKatalogu.MUFREDAT_YILI
                );

        Map<String, MufredatDersi> mevcutDerslerKodaGore =
                new LinkedHashMap<>();
        for (MufredatDersi ders : mevcutDersler) {
            mevcutDerslerKodaGore.put(
                    DersKatalogu.normalizeEt(ders.getDersKodu()),
                    ders
            );
        }

        List<MufredatDersi> kaydedilecekler = new ArrayList<>();
        for (DersKatalogu.DersTanimi tanim : DersKatalogu.tumDersler()) {
            MufredatDersi ders = mevcutDerslerKodaGore.get(
                    DersKatalogu.normalizeEt(tanim.dersKodu())
            );

            if (ders == null) {
                ders = new MufredatDersi();
            }

            ders.setBolum(DersKatalogu.BOLUM);
            ders.setMufredatYili(DersKatalogu.MUFREDAT_YILI);
            ders.setYariyil(tanim.yariyil());
            ders.setDersKodu(tanim.dersKodu());
            ders.setDersAdi(tanim.dersAdi());
            ders.setKredi(tanim.kredi());
            ders.setAkts(tanim.akts());
            ders.setZorunluMu(tanim.zorunluMu());
            ders.setSecmeliGrup(tanim.secmeliGrup());
            kaydedilecekler.add(ders);
        }

        repository.saveAll(kaydedilecekler);
    }
}
