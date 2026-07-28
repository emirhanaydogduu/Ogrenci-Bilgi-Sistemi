package com.kampus.obs.harc;

import com.kampus.obs.ogrenci.OgrenciRepository;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Service
public class HarcBilgisiService {

    private final HarcBilgisiRepository
            harcBilgisiRepository;

    private final OgrenciRepository
            ogrenciRepository;

    public HarcBilgisiService(
            HarcBilgisiRepository harcBilgisiRepository,
            OgrenciRepository ogrenciRepository
    ) {
        this.harcBilgisiRepository =
                harcBilgisiRepository;

        this.ogrenciRepository =
                ogrenciRepository;
    }

    /*
     * Öğrencinin bütün harç kayıtlarını getirir.
     */
    public List<HarcBilgisi>
    ogrencininHarcBilgileriniGetir(
            String ogrenciNo
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(ogrenciNo);

        return harcBilgisiRepository
                .findByOgrenciNoOrderByIdDesc(
                        temizOgrenciNo
                );
    }

    /*
     * Öğrenci ve dönem için tek bir
     * harç kaydını getirir.
     */
    public HarcBilgisi donemHarcBilgisiniGetir(
            String ogrenciNo,
            String donem
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(ogrenciNo);

        String temizDonem =
                donemiKontrolEt(donem);

        return harcBilgisiRepository
                .findByOgrenciNoAndDonem(
                        temizOgrenciNo,
                        temizDonem
                )
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Bu döneme ait harç bilgisi bulunamadı."
                        )
                );
    }

    /*
     * Yeni harç kaydı oluşturur.
     * Bu metodu şimdilik API testi ve
     * örnek veri eklemek için kullanacağız.
     */
    public HarcBilgisi harcBilgisiOlustur(
            String ogrenciNo,
            String donem,
            BigDecimal toplamBorc,
            BigDecimal odenenTutar,
            LocalDate sonOdemeTarihi
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(ogrenciNo);

        String temizDonem =
                donemiKontrolEt(donem);

        BigDecimal temizToplamBorc =
                toplamBorcuKontrolEt(
                        toplamBorc
                );

        BigDecimal temizOdenenTutar =
                odenenTutariKontrolEt(
                        odenenTutar,
                        temizToplamBorc
                );

        boolean kayitVarMi =
                harcBilgisiRepository
                        .existsByOgrenciNoAndDonem(
                                temizOgrenciNo,
                                temizDonem
                        );

        if (kayitVarMi) {
            throw new IllegalStateException(
                    "Bu öğrenci için belirtilen "
                            + "döneme ait harç kaydı zaten var."
            );
        }

        HarcBilgisi yeniHarcBilgisi =
                new HarcBilgisi();

        yeniHarcBilgisi.setOgrenciNo(
                temizOgrenciNo
        );

        yeniHarcBilgisi.setDonem(
                temizDonem
        );

        yeniHarcBilgisi.setToplamBorc(
                temizToplamBorc
        );

        yeniHarcBilgisi.setOdenenTutar(
                temizOdenenTutar
        );

        yeniHarcBilgisi.setSonOdemeTarihi(
                sonOdemeTarihi
        );

        return harcBilgisiRepository.save(
                yeniHarcBilgisi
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
                .findByOgrenciNo(
                        temizOgrenciNo
                )
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Öğrenci bulunamadı: "
                                        + temizOgrenciNo
                        )
                );

        return temizOgrenciNo;
    }

    private String donemiKontrolEt(
            String donem
    ) {
        if (donem == null ||
                donem.isBlank()) {
            throw new IllegalArgumentException(
                    "Dönem bilgisi boş olamaz."
            );
        }

        return donem.trim();
    }

    private BigDecimal toplamBorcuKontrolEt(
            BigDecimal toplamBorc
    ) {
        if (toplamBorc == null) {
            throw new IllegalArgumentException(
                    "Toplam borç boş olamaz."
            );
        }

        if (toplamBorc.compareTo(
                BigDecimal.ZERO
        ) < 0) {
            throw new IllegalArgumentException(
                    "Toplam borç negatif olamaz."
            );
        }

        return toplamBorc;
    }

    private BigDecimal odenenTutariKontrolEt(
            BigDecimal odenenTutar,
            BigDecimal toplamBorc
    ) {
        BigDecimal temizOdenenTutar =
                odenenTutar == null
                        ? BigDecimal.ZERO
                        : odenenTutar;

        if (temizOdenenTutar.compareTo(
                BigDecimal.ZERO
        ) < 0) {
            throw new IllegalArgumentException(
                    "Ödenen tutar negatif olamaz."
            );
        }

        if (temizOdenenTutar.compareTo(
                toplamBorc
        ) > 0) {
            throw new IllegalArgumentException(
                    "Ödenen tutar toplam borçtan "
                            + "fazla olamaz."
            );
        }

        return temizOdenenTutar;
    }
}