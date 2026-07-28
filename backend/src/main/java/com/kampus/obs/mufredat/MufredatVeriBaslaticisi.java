package com.kampus.obs.mufredat;

import com.kampus.obs.common.DersKatalogu;
import com.kampus.obs.ders.Ders;
import com.kampus.obs.ders.DersRepository;
import java.util.ArrayList;
import java.util.List;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
@Order(2)
public class MufredatVeriBaslaticisi implements ApplicationRunner {

    private final MufredatDersiRepository mufredatRepository;
    private final DersRepository dersRepository;

    public MufredatVeriBaslaticisi(
            MufredatDersiRepository mufredatRepository,
            DersRepository dersRepository
    ) {
        this.mufredatRepository = mufredatRepository;
        this.dersRepository = dersRepository;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        List<MufredatDersi> kaydedilecekler = new ArrayList<>();

        for (DersKatalogu.DersTanimi tanim : DersKatalogu.tumDersler()) {
            Ders ders = dersRepository.findByKodIgnoreCase(tanim.dersKodu())
                    .orElseThrow(() -> new IllegalStateException(
                            "Dersler tablosunda katalog dersi bulunamadı: "
                                    + tanim.dersKodu()
                    ));

            MufredatDersi mufredatDersi = mufredatRepository
                    .findByBolumIgnoreCaseAndMufredatYiliAndDers_Id(
                            DersKatalogu.BOLUM,
                            DersKatalogu.MUFREDAT_YILI,
                            ders.getId()
                    )
                    .orElseGet(MufredatDersi::new);

            mufredatDersi.setBolum(DersKatalogu.BOLUM);
            mufredatDersi.setMufredatYili(DersKatalogu.MUFREDAT_YILI);
            mufredatDersi.setYariyil(tanim.yariyil());
            mufredatDersi.setDers(ders);
            mufredatDersi.setZorunluMu(tanim.zorunluMu());
            mufredatDersi.setSecmeliGrup(tanim.secmeliGrup());
            kaydedilecekler.add(mufredatDersi);
        }

        mufredatRepository.saveAll(kaydedilecekler);
    }
}
