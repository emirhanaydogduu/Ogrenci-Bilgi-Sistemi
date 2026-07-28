package com.kampus.obs.staj;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "staj_basvurulari")
public class StajBasvurusu {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(
            name = "ogrenci_no",
            nullable = false
    )
    private String ogrenciNo;

    @Column(
            name = "staj_turu",
            nullable = false
    )
    private String stajTuru;

    @Column(
            name = "kurum_adi",
            nullable = false
    )
    private String kurumAdi;

    @Column(
            name = "baslangic_tarihi",
            nullable = false
    )
    private LocalDate baslangicTarihi;

    @Column(
            name = "bitis_tarihi",
            nullable = false
    )
    private LocalDate bitisTarihi;

    @Column(
            name = "is_gunu",
            nullable = false
    )
    private Integer isGunu;

    @Column(
            nullable = false
    )
    private String durum = "BEKLIYOR";

    @Column(
            name = "basvuru_tarihi",
            nullable = false
    )
    private LocalDateTime basvuruTarihi;

    @Column(
            length = 500
    )
    private String aciklama;

    public StajBasvurusu() {
    }

    public StajBasvurusu(
            String ogrenciNo,
            String stajTuru,
            String kurumAdi,
            LocalDate baslangicTarihi,
            LocalDate bitisTarihi,
            Integer isGunu,
            String aciklama
    ) {
        this.ogrenciNo = ogrenciNo;
        this.stajTuru = stajTuru;
        this.kurumAdi = kurumAdi;
        this.baslangicTarihi = baslangicTarihi;
        this.bitisTarihi = bitisTarihi;
        this.isGunu = isGunu;
        this.aciklama = aciklama;
    }

    @PrePersist
    public void kaydetmedenOnce() {
        if (basvuruTarihi == null) {
            basvuruTarihi = LocalDateTime.now();
        }

        if (durum == null || durum.isBlank()) {
            durum = "BEKLIYOR";
        }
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

    public String getStajTuru() {
        return stajTuru;
    }

    public void setStajTuru(
            String stajTuru
    ) {
        this.stajTuru = stajTuru;
    }

    public String getKurumAdi() {
        return kurumAdi;
    }

    public void setKurumAdi(
            String kurumAdi
    ) {
        this.kurumAdi = kurumAdi;
    }

    public LocalDate getBaslangicTarihi() {
        return baslangicTarihi;
    }

    public void setBaslangicTarihi(
            LocalDate baslangicTarihi
    ) {
        this.baslangicTarihi =
                baslangicTarihi;
    }

    public LocalDate getBitisTarihi() {
        return bitisTarihi;
    }

    public void setBitisTarihi(
            LocalDate bitisTarihi
    ) {
        this.bitisTarihi =
                bitisTarihi;
    }

    public Integer getIsGunu() {
        return isGunu;
    }

    public void setIsGunu(
            Integer isGunu
    ) {
        this.isGunu = isGunu;
    }

    public String getDurum() {
        return durum;
    }

    public void setDurum(
            String durum
    ) {
        this.durum = durum;
    }

    public LocalDateTime getBasvuruTarihi() {
        return basvuruTarihi;
    }

    public void setBasvuruTarihi(
            LocalDateTime basvuruTarihi
    ) {
        this.basvuruTarihi =
                basvuruTarihi;
    }

    public String getAciklama() {
        return aciklama;
    }

    public void setAciklama(
            String aciklama
    ) {
        this.aciklama = aciklama;
    }
}