package com.kampus.obs;

import java.util.List;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Aynı dersin farklı tablolarda farklı ad/krediyle görünmesini engeller.
 */
@Component
@Order(2)
public class DersVeriTutarliligiBaslaticisi implements ApplicationRunner {

    private final NotRepository notRepository;
    private final DersProgramiRepository dersProgramiRepository;
    private final SinavRepository sinavRepository;
    private final DevamsizlikRepository devamsizlikRepository;
    private final AcilanDersRepository acilanDersRepository;
    private final AnketRepository anketRepository;

    public DersVeriTutarliligiBaslaticisi(
            NotRepository notRepository,
            DersProgramiRepository dersProgramiRepository,
            SinavRepository sinavRepository,
            DevamsizlikRepository devamsizlikRepository,
            AcilanDersRepository acilanDersRepository,
            AnketRepository anketRepository
    ) {
        this.notRepository = notRepository;
        this.dersProgramiRepository = dersProgramiRepository;
        this.sinavRepository = sinavRepository;
        this.devamsizlikRepository = devamsizlikRepository;
        this.acilanDersRepository = acilanDersRepository;
        this.anketRepository = anketRepository;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        notlariEsitle();
        dersPrograminiEsitle();
        sinavlariEsitle();
        devamsizliklariEsitle();
        acilanDersleriEsitle();
        anketleriEsitle();
    }

    private void notlariEsitle() {
        List<NotKaydi> kayitlar = notRepository.findAll();
        for (NotKaydi kayit : kayitlar) {
            DersKatalogu.dersBul(kayit.getDersKodu()).ifPresent(tanim -> {
                kayit.setDersKodu(tanim.dersKodu());
                kayit.setDersAdi(tanim.dersAdi());
                kayit.setKredi(tanim.kredi());
            });
        }
        notRepository.saveAll(kayitlar);
    }

    private void dersPrograminiEsitle() {
        List<DersProgrami> kayitlar = dersProgramiRepository.findAll();
        for (DersProgrami kayit : kayitlar) {
            DersKatalogu.dersBul(kayit.getDersKodu()).ifPresent(tanim -> {
                kayit.setDersKodu(tanim.dersKodu());
                kayit.setDersAdi(tanim.dersAdi());
            });
        }
        dersProgramiRepository.saveAll(kayitlar);
    }

    private void sinavlariEsitle() {
        List<Sinav> kayitlar = sinavRepository.findAll();
        for (Sinav kayit : kayitlar) {
            DersKatalogu.dersBul(kayit.getDersKodu()).ifPresent(tanim -> {
                kayit.setDersKodu(tanim.dersKodu());
                kayit.setDersAdi(tanim.dersAdi());
            });
        }
        sinavRepository.saveAll(kayitlar);
    }

    private void devamsizliklariEsitle() {
        List<Devamsizlik> kayitlar = devamsizlikRepository.findAll();
        for (Devamsizlik kayit : kayitlar) {
            DersKatalogu.dersBul(kayit.getDersKodu()).ifPresent(tanim -> {
                kayit.setDersKodu(tanim.dersKodu());
                kayit.setDersAdi(tanim.dersAdi());
            });
        }
        devamsizlikRepository.saveAll(kayitlar);
    }

    private void acilanDersleriEsitle() {
        List<AcilanDers> kayitlar = acilanDersRepository.findAll();
        for (AcilanDers kayit : kayitlar) {
            DersKatalogu.dersBul(kayit.getDersKodu()).ifPresent(tanim -> {
                kayit.setDersKodu(tanim.dersKodu());
                kayit.setDersAdi(tanim.dersAdi());
                kayit.setAkts(tanim.akts());
                kayit.setZorunluMu(tanim.zorunluMu());
            });
        }
        acilanDersRepository.saveAll(kayitlar);
    }

    private void anketleriEsitle() {
        List<Anket> kayitlar = anketRepository.findAll();
        for (Anket kayit : kayitlar) {
            DersKatalogu.dersBul(kayit.getDersKodu()).ifPresent(tanim -> {
                kayit.setDersKodu(tanim.dersKodu());
                kayit.setDersAdi(tanim.dersAdi());
            });
        }
        anketRepository.saveAll(kayitlar);
    }
}
