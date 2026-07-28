package com.kampus.obs.kart;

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
import java.time.LocalDateTime;

@Entity
@Table(
        name = "kampus_kartlari",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_kampus_karti_ogrenci",
                        columnNames = "ogrenci_no"
                )
        }
)
public class KampusKarti {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(
            name = "ogrenci_no",
            nullable = false,
            length = 30
    )
    private String ogrenciNo;

    @Column(
            nullable = false,
            precision = 12,
            scale = 2
    )
    private BigDecimal bakiye = BigDecimal.ZERO;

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

    public KampusKarti() {
    }

    public KampusKarti(
            String ogrenciNo,
            BigDecimal bakiye
    ) {
        this.ogrenciNo = ogrenciNo;
        this.bakiye = bakiye;
        this.aktifMi = true;
    }

    @PrePersist
    public void kaydetmedenOnce() {
        LocalDateTime simdi =
                LocalDateTime.now();

        if (bakiye == null) {
            bakiye = BigDecimal.ZERO;
        }

        if (aktifMi == null) {
            aktifMi = true;
        }

        olusturmaTarihi = simdi;
        guncellemeTarihi = simdi;
    }

    @PreUpdate
    public void guncellemedenOnce() {
        if (bakiye == null) {
            bakiye = BigDecimal.ZERO;
        }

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

    public String getOgrenciNo() {
        return ogrenciNo;
    }

    public void setOgrenciNo(
            String ogrenciNo
    ) {
        this.ogrenciNo = ogrenciNo;
    }

    public BigDecimal getBakiye() {
        return bakiye;
    }

    public void setBakiye(
            BigDecimal bakiye
    ) {
        this.bakiye = bakiye;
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