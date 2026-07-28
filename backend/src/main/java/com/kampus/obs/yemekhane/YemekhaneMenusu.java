package com.kampus.obs.yemekhane;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(
        name = "yemekhane_menuleri",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_yemekhane_menu_tarih",
                        columnNames = "tarih"
                )
        }
)
public class YemekhaneMenusu {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(
            nullable = false,
            unique = true
    )
    private LocalDate tarih;

    @Column(
            name = "baslangic_yemegi",
            nullable = false,
            length = 150
    )
    private String baslangicYemegi;

    @Column(
            name = "ana_yemek",
            nullable = false,
            length = 150
    )
    private String anaYemek;

    @Column(
            name = "yardimci_yemek",
            nullable = false,
            length = 150
    )
    private String yardimciYemek;

    @Column(
            name = "tatli_veya_meyve",
            nullable = false,
            length = 150
    )
    private String tatliVeyaMeyve;

    @Column(
            name = "vejetaryen_yemek",
            length = 150
    )
    private String vejetaryenYemek;

    @Column(
            nullable = false
    )
    private Integer kalori;

    @Column(
            name = "aktif_mi",
            nullable = false
    )
    private Boolean aktifMi = true;

    @Column(
            name = "olusturma_tarihi",
            nullable = false,
            updatable = false
    )
    private LocalDateTime olusturmaTarihi;

    @Column(
            name = "guncelleme_tarihi",
            nullable = false
    )
    private LocalDateTime guncellemeTarihi;

    public YemekhaneMenusu() {
    }

    @PrePersist
    public void kaydetmedenOnce() {
        LocalDateTime simdi =
                LocalDateTime.now();

        if (aktifMi == null) {
            aktifMi = true;
        }

        olusturmaTarihi = simdi;
        guncellemeTarihi = simdi;
    }

    @PreUpdate
    public void guncellemedenOnce() {
        if (aktifMi == null) {
            aktifMi = true;
        }

        guncellemeTarihi =
                LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public void setId(
            Long id
    ) {
        this.id = id;
    }

    public LocalDate getTarih() {
        return tarih;
    }

    public void setTarih(
            LocalDate tarih
    ) {
        this.tarih = tarih;
    }

    public String getBaslangicYemegi() {
        return baslangicYemegi;
    }

    public void setBaslangicYemegi(
            String baslangicYemegi
    ) {
        this.baslangicYemegi =
                baslangicYemegi;
    }

    public String getAnaYemek() {
        return anaYemek;
    }

    public void setAnaYemek(
            String anaYemek
    ) {
        this.anaYemek = anaYemek;
    }

    public String getYardimciYemek() {
        return yardimciYemek;
    }

    public void setYardimciYemek(
            String yardimciYemek
    ) {
        this.yardimciYemek =
                yardimciYemek;
    }

    public String getTatliVeyaMeyve() {
        return tatliVeyaMeyve;
    }

    public void setTatliVeyaMeyve(
            String tatliVeyaMeyve
    ) {
        this.tatliVeyaMeyve =
                tatliVeyaMeyve;
    }

    public String getVejetaryenYemek() {
        return vejetaryenYemek;
    }

    public void setVejetaryenYemek(
            String vejetaryenYemek
    ) {
        this.vejetaryenYemek =
                vejetaryenYemek;
    }

    public Integer getKalori() {
        return kalori;
    }

    public void setKalori(
            Integer kalori
    ) {
        this.kalori = kalori;
    }

    public Boolean getAktifMi() {
        return aktifMi;
    }

    public void setAktifMi(
            Boolean aktifMi
    ) {
        this.aktifMi = aktifMi;
    }

    public LocalDateTime getOlusturmaTarihi() {
        return olusturmaTarihi;
    }

    public void setOlusturmaTarihi(
            LocalDateTime olusturmaTarihi
    ) {
        this.olusturmaTarihi =
                olusturmaTarihi;
    }

    public LocalDateTime getGuncellemeTarihi() {
        return guncellemeTarihi;
    }

    public void setGuncellemeTarihi(
            LocalDateTime guncellemeTarihi
    ) {
        this.guncellemeTarihi =
                guncellemeTarihi;
    }
}