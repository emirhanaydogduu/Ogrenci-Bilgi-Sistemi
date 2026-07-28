package com.kampus.obs.belge;

import com.kampus.obs.ogrenci.OgrenciRepository;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Set;

@Service
public class BelgeTalebiService {

    private static final String BEKLIYOR =
            "BEKLIYOR";

    private static final String IPTAL_EDILDI =
            "IPTAL_EDILDI";

    private static final Set<String>
            GECERLI_BELGE_TURLERI = Set.of(
            "OGRENCI_BELGESI",
            "TRANSKRIPT",
            "DISIPLIN_BELGESI",
            "ASKERLIK_BELGESI"
    );

    private final BelgeTalebiRepository
            belgeTalebiRepository;

    private final OgrenciRepository
            ogrenciRepository;

    public BelgeTalebiService(
            BelgeTalebiRepository belgeTalebiRepository,
            OgrenciRepository ogrenciRepository
    ) {
        this.belgeTalebiRepository =
                belgeTalebiRepository;

        this.ogrenciRepository =
                ogrenciRepository;
    }

    /*
     * Öğrencinin bütün belge taleplerini getirir.
     */
    public List<BelgeTalebi>
    ogrencininTalepleriniGetir(
            String ogrenciNo
    ) {
        ogrenciyiKontrolEt(ogrenciNo);

        return belgeTalebiRepository
                .findByOgrenciNoOrderByTalepTarihiDesc(
                        ogrenciNo.trim()
                );
    }

    /*
     * Yeni belge talebi oluşturur.
     */
    public BelgeTalebi belgeTalebiOlustur(
            String ogrenciNo,
            String belgeTuru,
            String aciklama
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(ogrenciNo);

        String temizBelgeTuru =
                belgeTurunuKontrolEt(belgeTuru);

        boolean bekleyenTalepVarMi =
                belgeTalebiRepository
                        .existsByOgrenciNoAndBelgeTuruAndDurum(
                                temizOgrenciNo,
                                temizBelgeTuru,
                                BEKLIYOR
                        );

        if (bekleyenTalepVarMi) {
            throw new IllegalStateException(
                    "Bu belge türü için zaten "
                            + "bekleyen bir talebiniz var."
            );
        }

        BelgeTalebi yeniTalep =
                new BelgeTalebi();

        yeniTalep.setOgrenciNo(
                temizOgrenciNo
        );

        yeniTalep.setBelgeTuru(
                temizBelgeTuru
        );

        yeniTalep.setDurum(
                BEKLIYOR
        );

        yeniTalep.setAciklama(
                aciklamayiTemizle(aciklama)
        );

        return belgeTalebiRepository.save(
                yeniTalep
        );
    }

    /*
     * Öğrenci yalnızca bekleyen talebini
     * iptal edebilir.
     */
    @Transactional
    public BelgeTalebi belgeTalebiniIptalEt(
            Long talepId,
            String ogrenciNo
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(ogrenciNo);

        if (talepId == null || talepId <= 0) {
            throw new IllegalArgumentException(
                    "Geçerli bir talep ID değeri girilmelidir."
            );
        }

        BelgeTalebi talep =
                belgeTalebiRepository
                        .findByIdAndOgrenciNo(
                                talepId,
                                temizOgrenciNo
                        )
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Belge talebi bulunamadı."
                                )
                        );

        if (!BEKLIYOR.equals(talep.getDurum())) {
            throw new IllegalStateException(
                    "Yalnızca bekleyen belge "
                            + "talepleri iptal edilebilir."
            );
        }

        talep.setDurum(
                IPTAL_EDILDI
        );

        return belgeTalebiRepository.save(
                talep
        );
    }

    private String ogrenciyiKontrolEt(
            String ogrenciNo
    ) {
        if (ogrenciNo == null ||
                ogrenciNo.isBlank()) {
            throw new IllegalArgumentException(
                    "Öğrenci numarası boş olamaz."
            );
        }

        String temizOgrenciNo =
                ogrenciNo.trim();

        ogrenciRepository
                .findByOgrenciNo(temizOgrenciNo)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Öğrenci bulunamadı: "
                                        + temizOgrenciNo
                        )
                );

        return temizOgrenciNo;
    }

    private String belgeTurunuKontrolEt(
            String belgeTuru
    ) {
        if (belgeTuru == null ||
                belgeTuru.isBlank()) {
            throw new IllegalArgumentException(
                    "Belge türü boş olamaz."
            );
        }

        String temizBelgeTuru =
                belgeTuru.trim().toUpperCase();

        if (!GECERLI_BELGE_TURLERI.contains(
                temizBelgeTuru
        )) {
            throw new IllegalArgumentException(
                    "Geçersiz belge türü: "
                            + temizBelgeTuru
            );
        }

        return temizBelgeTuru;
    }

    private String aciklamayiTemizle(
            String aciklama
    ) {
        if (aciklama == null ||
                aciklama.isBlank()) {
            return null;
        }

        String temizAciklama =
                aciklama.trim();

        if (temizAciklama.length() > 500) {
            throw new IllegalArgumentException(
                    "Açıklama en fazla "
                            + "500 karakter olabilir."
            );
        }

        return temizAciklama;
    }
}