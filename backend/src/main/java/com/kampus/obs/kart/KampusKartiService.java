package com.kampus.obs.kart;

import com.kampus.obs.ogrenci.OgrenciRepository;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;

@Service
public class KampusKartiService {

    private final KampusKartiRepository
            kampusKartiRepository;

    private final OgrenciRepository
            ogrenciRepository;

    public KampusKartiService(
            KampusKartiRepository kampusKartiRepository,
            OgrenciRepository ogrenciRepository
    ) {
        this.kampusKartiRepository =
                kampusKartiRepository;

        this.ogrenciRepository =
                ogrenciRepository;
    }

    /*
     * Öğrencinin kampüs kartı bilgisini getirir.
     */
    public KampusKarti kampusKartiniGetir(
            String ogrenciNo
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(
                        ogrenciNo
                );

        return kampusKartiRepository
                .findByOgrenciNo(
                        temizOgrenciNo
                )
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Öğrenciye ait kampüs kartı bulunamadı."
                        )
                );
    }

    /*
     * Öğrenci için yeni kampüs kartı oluşturur.
     */
    public KampusKarti kampusKartiOlustur(
            String ogrenciNo,
            BigDecimal baslangicBakiyesi
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(
                        ogrenciNo
                );

        BigDecimal temizBakiye =
                bakiyeyiKontrolEt(
                        baslangicBakiyesi
                );

        boolean kartVarMi =
                kampusKartiRepository
                        .existsByOgrenciNo(
                                temizOgrenciNo
                        );

        if (kartVarMi) {
            throw new IllegalStateException(
                    "Bu öğrenciye ait kampüs kartı zaten bulunuyor."
            );
        }

        KampusKarti yeniKart =
                new KampusKarti();

        yeniKart.setOgrenciNo(
                temizOgrenciNo
        );

        yeniKart.setBakiye(
                temizBakiye
        );

        yeniKart.setAktifMi(
                true
        );

        return kampusKartiRepository.save(
                yeniKart
        );
    }

    /*
     * Kampüs kartının bakiyesini doğrudan günceller.
     *
     * Bu metodu başlangıç verisi oluşturmak
     * veya yönetici işlemleri için kullanacağız.
     */
    @Transactional
    public KampusKarti bakiyeGuncelle(
            String ogrenciNo,
            BigDecimal yeniBakiye
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(
                        ogrenciNo
                );

        BigDecimal temizBakiye =
                bakiyeyiKontrolEt(
                        yeniBakiye
                );

        KampusKarti kampusKarti =
                kampusKartiRepository
                        .findByOgrenciNo(
                                temizOgrenciNo
                        )
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Öğrenciye ait kampüs kartı bulunamadı."
                                )
                        );

        kampusKarti.setBakiye(
                temizBakiye
        );

        return kampusKartiRepository.save(
                kampusKarti
        );
    }

    /*
     * Mevcut bakiyenin üzerine para ekler.
     */
    @Transactional
    public KampusKarti bakiyeYukle(
            String ogrenciNo,
            BigDecimal yuklenecekTutar
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(
                        ogrenciNo
                );

        BigDecimal temizTutar =
                yuklenecekTutariKontrolEt(
                        yuklenecekTutar
                );

        KampusKarti kampusKarti =
                kampusKartiRepository
                        .findByOgrenciNo(
                                temizOgrenciNo
                        )
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Öğrenciye ait kampüs kartı bulunamadı."
                                )
                        );

        if (!Boolean.TRUE.equals(
                kampusKarti.getAktifMi()
        )) {
            throw new IllegalStateException(
                    "Pasif kampüs kartına bakiye yüklenemez."
            );
        }

        BigDecimal mevcutBakiye =
                kampusKarti.getBakiye() == null
                        ? BigDecimal.ZERO
                        : kampusKarti.getBakiye();

        kampusKarti.setBakiye(
                mevcutBakiye.add(
                        temizTutar
                )
        );

        return kampusKartiRepository.save(
                kampusKarti
        );
    }

    /*
     * Kampüs kartını aktif veya pasif hale getirir.
     */
    @Transactional
    public KampusKarti kartDurumunuGuncelle(
            String ogrenciNo,
            Boolean aktifMi
    ) {
        String temizOgrenciNo =
                ogrenciyiKontrolEt(
                        ogrenciNo
                );

        if (aktifMi == null) {
            throw new IllegalArgumentException(
                    "Kart durumu boş olamaz."
            );
        }

        KampusKarti kampusKarti =
                kampusKartiRepository
                        .findByOgrenciNo(
                                temizOgrenciNo
                        )
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Öğrenciye ait kampüs kartı bulunamadı."
                                )
                        );

        kampusKarti.setAktifMi(
                aktifMi
        );

        return kampusKartiRepository.save(
                kampusKarti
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

    private BigDecimal bakiyeyiKontrolEt(
            BigDecimal bakiye
    ) {
        if (bakiye == null) {
            return BigDecimal.ZERO;
        }

        if (bakiye.compareTo(
                BigDecimal.ZERO
        ) < 0) {
            throw new IllegalArgumentException(
                    "Kampüs kartı bakiyesi negatif olamaz."
            );
        }

        return bakiye;
    }

    private BigDecimal yuklenecekTutariKontrolEt(
            BigDecimal tutar
    ) {
        if (tutar == null) {
            throw new IllegalArgumentException(
                    "Yüklenecek tutar boş olamaz."
            );
        }

        if (tutar.compareTo(
                BigDecimal.ZERO
        ) <= 0) {
            throw new IllegalArgumentException(
                    "Yüklenecek tutar sıfırdan büyük olmalıdır."
            );
        }

        return tutar;
    }
}