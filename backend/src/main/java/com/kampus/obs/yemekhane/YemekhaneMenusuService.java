package com.kampus.obs.yemekhane;

import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;

@Service
public class YemekhaneMenusuService {

    private final YemekhaneMenusuRepository
            yemekhaneMenusuRepository;

    public YemekhaneMenusuService(
            YemekhaneMenusuRepository yemekhaneMenusuRepository
    ) {
        this.yemekhaneMenusuRepository =
                yemekhaneMenusuRepository;
    }

    /*
     * Bugünün aktif yemek menüsünü getirir.
     */
    public YemekhaneMenusu bugununMenusunuGetir() {
        LocalDate bugun =
                LocalDate.now();

        return tariheGoreMenuGetir(
                bugun
        );
    }

    /*
     * Belirtilen tarihin aktif yemek menüsünü getirir.
     */
    public YemekhaneMenusu tariheGoreMenuGetir(
            LocalDate tarih
    ) {
        if (tarih == null) {
            throw new IllegalArgumentException(
                    "Menü tarihi boş olamaz."
            );
        }

        return yemekhaneMenusuRepository
                .findByTarihAndAktifMiTrue(
                        tarih
                )
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Bu tarihe ait aktif yemekhane menüsü bulunamadı: "
                                        + tarih
                        )
                );
    }

    /*
     * Belirtilen tarih aralığındaki aktif menüleri getirir.
     */
    public List<YemekhaneMenusu>
    tarihAraligindakiMenuleriGetir(
            LocalDate baslangicTarihi,
            LocalDate bitisTarihi
    ) {
        if (baslangicTarihi == null ||
                bitisTarihi == null) {
            throw new IllegalArgumentException(
                    "Başlangıç ve bitiş tarihleri boş olamaz."
            );
        }

        if (bitisTarihi.isBefore(
                baslangicTarihi
        )) {
            throw new IllegalArgumentException(
                    "Bitiş tarihi başlangıç tarihinden önce olamaz."
            );
        }

        return yemekhaneMenusuRepository
                .findByTarihBetweenAndAktifMiTrueOrderByTarihAsc(
                        baslangicTarihi,
                        bitisTarihi
                );
    }

    /*
     * Yeni yemek menüsü oluşturur.
     */
    @Transactional
    public YemekhaneMenusu menuOlustur(
            YemekhaneMenusu yeniMenu
    ) {
        menuyuKontrolEt(
                yeniMenu
        );

        boolean tarihDahaOnceEklenmisMi =
                yemekhaneMenusuRepository
                        .existsByTarih(
                                yeniMenu.getTarih()
                        );

        if (tarihDahaOnceEklenmisMi) {
            throw new IllegalStateException(
                    "Bu tarihe ait bir yemekhane menüsü zaten bulunuyor."
            );
        }

        yeniMenu.setId(
                null
        );

        yeniMenu.setBaslangicYemegi(
                yeniMenu
                        .getBaslangicYemegi()
                        .trim()
        );

        yeniMenu.setAnaYemek(
                yeniMenu
                        .getAnaYemek()
                        .trim()
        );

        yeniMenu.setYardimciYemek(
                yeniMenu
                        .getYardimciYemek()
                        .trim()
        );

        yeniMenu.setTatliVeyaMeyve(
                yeniMenu
                        .getTatliVeyaMeyve()
                        .trim()
        );

        if (yeniMenu.getVejetaryenYemek() != null) {
            yeniMenu.setVejetaryenYemek(
                    yeniMenu
                            .getVejetaryenYemek()
                            .trim()
            );
        }

        if (yeniMenu.getAktifMi() == null) {
            yeniMenu.setAktifMi(
                    true
            );
        }

        return yemekhaneMenusuRepository.save(
                yeniMenu
        );
    }

    /*
     * Mevcut yemek menüsünü günceller.
     */
    @Transactional
    public YemekhaneMenusu menuGuncelle(
            Long menuId,
            YemekhaneMenusu yeniBilgiler
    ) {
        if (menuId == null) {
            throw new IllegalArgumentException(
                    "Menü kimliği boş olamaz."
            );
        }

        menuyuKontrolEt(
                yeniBilgiler
        );

        YemekhaneMenusu mevcutMenu =
                yemekhaneMenusuRepository
                        .findById(
                                menuId
                        )
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Yemekhane menüsü bulunamadı."
                                )
                        );

        boolean tarihDegistiMi =
                !mevcutMenu
                        .getTarih()
                        .equals(
                                yeniBilgiler.getTarih()
                        );

        if (tarihDegistiMi &&
                yemekhaneMenusuRepository.existsByTarih(
                        yeniBilgiler.getTarih()
                )) {
            throw new IllegalStateException(
                    "Yeni seçilen tarihe ait başka bir menü zaten bulunuyor."
            );
        }

        mevcutMenu.setTarih(
                yeniBilgiler.getTarih()
        );

        mevcutMenu.setBaslangicYemegi(
                yeniBilgiler
                        .getBaslangicYemegi()
                        .trim()
        );

        mevcutMenu.setAnaYemek(
                yeniBilgiler
                        .getAnaYemek()
                        .trim()
        );

        mevcutMenu.setYardimciYemek(
                yeniBilgiler
                        .getYardimciYemek()
                        .trim()
        );

        mevcutMenu.setTatliVeyaMeyve(
                yeniBilgiler
                        .getTatliVeyaMeyve()
                        .trim()
        );

        if (yeniBilgiler.getVejetaryenYemek() == null) {
            mevcutMenu.setVejetaryenYemek(
                    null
            );
        } else {
            mevcutMenu.setVejetaryenYemek(
                    yeniBilgiler
                            .getVejetaryenYemek()
                            .trim()
            );
        }

        mevcutMenu.setKalori(
                yeniBilgiler.getKalori()
        );

        if (yeniBilgiler.getAktifMi() != null) {
            mevcutMenu.setAktifMi(
                    yeniBilgiler.getAktifMi()
            );
        }

        return yemekhaneMenusuRepository.save(
                mevcutMenu
        );
    }

    /*
     * Menüyü aktif veya pasif hale getirir.
     */
    @Transactional
    public YemekhaneMenusu menuDurumunuGuncelle(
            Long menuId,
            Boolean aktifMi
    ) {
        if (menuId == null) {
            throw new IllegalArgumentException(
                    "Menü kimliği boş olamaz."
            );
        }

        if (aktifMi == null) {
            throw new IllegalArgumentException(
                    "Menü durumu boş olamaz."
            );
        }

        YemekhaneMenusu mevcutMenu =
                yemekhaneMenusuRepository
                        .findById(
                                menuId
                        )
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Yemekhane menüsü bulunamadı."
                                )
                        );

        mevcutMenu.setAktifMi(
                aktifMi
        );

        return yemekhaneMenusuRepository.save(
                mevcutMenu
        );
    }

    private void menuyuKontrolEt(
            YemekhaneMenusu menu
    ) {
        if (menu == null) {
            throw new IllegalArgumentException(
                    "Yemekhane menüsü boş olamaz."
            );
        }

        if (menu.getTarih() == null) {
            throw new IllegalArgumentException(
                    "Menü tarihi boş olamaz."
            );
        }

        metniKontrolEt(
                menu.getBaslangicYemegi(),
                "Başlangıç yemeği"
        );

        metniKontrolEt(
                menu.getAnaYemek(),
                "Ana yemek"
        );

        metniKontrolEt(
                menu.getYardimciYemek(),
                "Yardımcı yemek"
        );

        metniKontrolEt(
                menu.getTatliVeyaMeyve(),
                "Tatlı veya meyve"
        );

        if (menu.getKalori() == null) {
            throw new IllegalArgumentException(
                    "Kalori bilgisi boş olamaz."
            );
        }

        if (menu.getKalori() <= 0) {
            throw new IllegalArgumentException(
                    "Kalori değeri sıfırdan büyük olmalıdır."
            );
        }

        if (menu.getKalori() > 10000) {
            throw new IllegalArgumentException(
                    "Kalori değeri 10000'den büyük olamaz."
            );
        }

        if (menu.getVejetaryenYemek() != null &&
                menu.getVejetaryenYemek().length() > 150) {
            throw new IllegalArgumentException(
                    "Vejetaryen yemek adı en fazla 150 karakter olabilir."
            );
        }
    }

    private void metniKontrolEt(
            String metin,
            String alanAdi
    ) {
        if (metin == null ||
                metin.isBlank()) {
            throw new IllegalArgumentException(
                    alanAdi + " boş olamaz."
            );
        }

        if (metin.trim().length() > 150) {
            throw new IllegalArgumentException(
                    alanAdi
                            + " en fazla 150 karakter olabilir."
            );
        }
    }
}