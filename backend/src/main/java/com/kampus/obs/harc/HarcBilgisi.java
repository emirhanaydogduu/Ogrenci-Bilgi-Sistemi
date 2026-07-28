package com.kampus.obs.harc;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(
        name = "harc_bilgileri",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_harc_ogrenci_donem",
                        columnNames = {
                                "ogrenci_no",
                                "donem"
                        }
                )
        }
)
public class HarcBilgisi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(
            name = "ogrenci_no",
            nullable = false
    )
    private String ogrenciNo;

    @Column(
            nullable = false
    )
    private String donem;

    @Column(
            name = "toplam_borc",
            nullable = false,
            precision = 12,
            scale = 2
    )
    private BigDecimal toplamBorc;

    @Column(
            name = "odenen_tutar",
            nullable = false,
            precision = 12,
            scale = 2
    )
    private BigDecimal odenenTutar =
            BigDecimal.ZERO;

    @Column(
            name = "son_odeme_tarihi"
    )
    private LocalDate sonOdemeTarihi;

    @Column(
            nullable = false
    )
    private String durum = "ODENMEDI";

    public HarcBilgisi() {
    }

    public HarcBilgisi(
            String ogrenciNo,
            String donem,
            BigDecimal toplamBorc,
            BigDecimal odenenTutar,
            LocalDate sonOdemeTarihi
    ) {
        this.ogrenciNo = ogrenciNo;
        this.donem = donem;
        this.toplamBorc = toplamBorc;
        this.odenenTutar = odenenTutar;
        this.sonOdemeTarihi = sonOdemeTarihi;
    }

    @PrePersist
    @PreUpdate
    public void kaydetmedenOnce() {
        if (odenenTutar == null) {
            odenenTutar = BigDecimal.ZERO;
        }

        durumuHesapla();
    }

    private void durumuHesapla() {
        if (toplamBorc == null) {
            durum = "ODENMEDI";
            return;
        }

        if (toplamBorc.compareTo(BigDecimal.ZERO) <= 0) {
            durum = "ODENDI";
            return;
        }

        if (odenenTutar.compareTo(toplamBorc) >= 0) {
            durum = "ODENDI";
            return;
        }

        if (odenenTutar.compareTo(BigDecimal.ZERO) > 0) {
            durum = "KISMEN_ODENDI";
            return;
        }

        durum = "ODENMEDI";
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getOgrenciNo() {
        return ogrenciNo;
    }

    public void setOgrenciNo(
            String ogrenciNo
    ) {
        this.ogrenciNo = ogrenciNo;
    }

    public String getDonem() {
        return donem;
    }

    public void setDonem(
            String donem
    ) {
        this.donem = donem;
    }

    public BigDecimal getToplamBorc() {
        return toplamBorc;
    }

    public void setToplamBorc(
            BigDecimal toplamBorc
    ) {
        this.toplamBorc = toplamBorc;
    }

    public BigDecimal getOdenenTutar() {
        return odenenTutar;
    }

    public void setOdenenTutar(
            BigDecimal odenenTutar
    ) {
        this.odenenTutar = odenenTutar;
    }

    public LocalDate getSonOdemeTarihi() {
        return sonOdemeTarihi;
    }

    public void setSonOdemeTarihi(
            LocalDate sonOdemeTarihi
    ) {
        this.sonOdemeTarihi =
                sonOdemeTarihi;
    }

    public String getDurum() {
        return durum;
    }

    public void setDurum(
            String durum
    ) {
        this.durum = durum;
    }

    public BigDecimal getKalanBorc() {
        if (toplamBorc == null) {
            return BigDecimal.ZERO;
        }

        BigDecimal odenen =
                odenenTutar == null
                        ? BigDecimal.ZERO
                        : odenenTutar;

        BigDecimal kalan =
                toplamBorc.subtract(odenen);

        if (kalan.compareTo(BigDecimal.ZERO) < 0) {
            return BigDecimal.ZERO;
        }

        return kalan;
    }
}