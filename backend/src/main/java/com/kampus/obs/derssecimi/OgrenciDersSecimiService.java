package com.kampus.obs.derssecimi;

import com.kampus.obs.acilanders.AcilanDersRepository;
import com.kampus.obs.ogrenci.OgrenciRepository;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class OgrenciDersSecimiService {

    private static final String TASLAK = "TASLAK";
    private static final String DANISMAN_ONAYINDA =
            "DANISMAN_ONAYINDA";

    private final OgrenciDersSecimiRepository secimRepository;
    private final OgrenciRepository ogrenciRepository;
    private final AcilanDersRepository acilanDersRepository;

    public OgrenciDersSecimiService(
            OgrenciDersSecimiRepository secimRepository,
            OgrenciRepository ogrenciRepository,
            AcilanDersRepository acilanDersRepository
    ) {
        this.secimRepository = secimRepository;
        this.ogrenciRepository = ogrenciRepository;
        this.acilanDersRepository = acilanDersRepository;
    }

    // Öğrencinin seçtiği bütün dersleri getirir.
    public List<OgrenciDersSecimi> ogrencininSecimleriniGetir(
            String ogrenciNo
    ) {
        ogrenciyiKontrolEt(ogrenciNo);

        return secimRepository.findByOgrenciNo(ogrenciNo);
    }

    // Checkbox işaretlenince dersi kaydeder.
    public OgrenciDersSecimi dersSec(
            String ogrenciNo,
            Long dersId
    ) {
        ogrenciyiKontrolEt(ogrenciNo);
        dersiKontrolEt(dersId);

        return secimRepository
                .findByOgrenciNoAndDersId(ogrenciNo, dersId)
                .orElseGet(() -> {
                    OgrenciDersSecimi yeniSecim =
                            new OgrenciDersSecimi();

                    yeniSecim.setOgrenciNo(ogrenciNo);
                    yeniSecim.setDersId(dersId);
                    yeniSecim.setDurum(TASLAK);

                    return secimRepository.save(yeniSecim);
                });
    }

    // Checkbox işareti kaldırılınca seçimi siler.
    @Transactional
    public void dersSeciminiKaldir(
            String ogrenciNo,
            Long dersId
    ) {
        ogrenciyiKontrolEt(ogrenciNo);
        dersiKontrolEt(dersId);

        OgrenciDersSecimi secim = secimRepository
                .findByOgrenciNoAndDersId(ogrenciNo, dersId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Bu öğrenciye ait ders seçimi bulunamadı."
                        )
                );

        if (!TASLAK.equals(secim.getDurum())) {
            throw new IllegalStateException(
                    "Danışman onayına gönderilen ders silinemez."
            );
        }

        secimRepository.delete(secim);
    }

    // Taslak seçimleri danışman onayına gönderir.
    @Transactional
    public List<OgrenciDersSecimi> danismanaGonder(
            String ogrenciNo
    ) {
        ogrenciyiKontrolEt(ogrenciNo);

        List<OgrenciDersSecimi> taslakSecimler =
                secimRepository
                        .findByOgrenciNo(ogrenciNo)
                        .stream()
                        .filter(secim ->
                                TASLAK.equals(secim.getDurum())
                        )
                        .toList();

        if (taslakSecimler.isEmpty()) {
            throw new IllegalStateException(
                    "Danışmana gönderilecek taslak ders seçimi bulunamadı."
            );
        }

        for (OgrenciDersSecimi secim : taslakSecimler) {
            secim.setDurum(DANISMAN_ONAYINDA);
        }

        return secimRepository.saveAll(taslakSecimler);
    }

    private void ogrenciyiKontrolEt(String ogrenciNo) {
        if (ogrenciNo == null || ogrenciNo.isBlank()) {
            throw new IllegalArgumentException(
                    "Öğrenci numarası boş olamaz."
            );
        }

        ogrenciRepository
                .findByOgrenciNo(ogrenciNo)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Öğrenci bulunamadı: " + ogrenciNo
                        )
                );
    }

    private void dersiKontrolEt(Long dersId) {
        if (dersId == null || dersId <= 0) {
            throw new IllegalArgumentException(
                    "Geçerli bir ders ID değeri girilmelidir."
            );
        }

        if (!acilanDersRepository.existsById(dersId)) {
            throw new IllegalArgumentException(
                    "Açılan ders bulunamadı. Ders ID: " + dersId
            );
        }
    }
}