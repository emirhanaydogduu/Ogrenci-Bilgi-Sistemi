package com.kampus.obs.ders;

import com.kampus.obs.common.DersKatalogu;
import java.util.ArrayList;
import java.util.List;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Dersler tablosuna yalnızca eksik katalog derslerini ekler.
 * Var olan dersleri her açılışta ezmez; çalışma anındaki tek kaynak DB'dir.
 */
@Component
@Order(0)
public class DersVeriBaslaticisi implements ApplicationRunner {

    private final DersRepository dersRepository;

    public DersVeriBaslaticisi(DersRepository dersRepository) {
        this.dersRepository = dersRepository;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        List<Ders> eklenecekler = new ArrayList<>();

        for (DersKatalogu.DersTanimi tanim : DersKatalogu.tumDersler()) {
            if (dersRepository.findByKodIgnoreCase(tanim.dersKodu()).isPresent()) {
                continue;
            }

            eklenecekler.add(new Ders(
                    tanim.dersKodu(),
                    tanim.dersAdi(),
                    tanim.kredi(),
                    tanim.akts()
            ));
        }

        if (!eklenecekler.isEmpty()) {
            dersRepository.saveAll(eklenecekler);
        }
    }
}
