package com.kampus.obs.sinav;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalTime;

@Entity
@Table(
    name = "sinavlar",
    indexes = {
        @Index(
            name = "idx_sinavlar_ogrenci_no",
            columnList = "ogrenci_no"
        )
    }
)
public class Sinav {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", nullable = false, length = 30)
    private String ogrenciNo;

    @Column(name = "ders_kodu", nullable = false, length = 30)
    private String dersKodu;

    @Column(name = "ders_adi", nullable = false, length = 150)
    private String dersAdi;

    @Column(name = "sinav_turu", nullable = false, length = 30)
    private String sinavTuru;

    @Column(nullable = false)
    private LocalDate tarih;

    @Column(name = "baslangic_saati", nullable = false)
    private LocalTime baslangicSaati;

    @Column(name = "bitis_saati")
    private LocalTime bitisSaati;

    @Column(length = 50)
    private String derslik;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getOgrenciNo() {
        return ogrenciNo;
    }

    public void setOgrenciNo(String ogrenciNo) {
        this.ogrenciNo = ogrenciNo;
    }

    public String getDersKodu() {
        return dersKodu;
    }

    public void setDersKodu(String dersKodu) {
        this.dersKodu = dersKodu;
    }

    public String getDersAdi() {
        return dersAdi;
    }

    public void setDersAdi(String dersAdi) {
        this.dersAdi = dersAdi;
    }

    public String getSinavTuru() {
        return sinavTuru;
    }

    public void setSinavTuru(String sinavTuru) {
        this.sinavTuru = sinavTuru;
    }

    public LocalDate getTarih() {
        return tarih;
    }

    public void setTarih(LocalDate tarih) {
        this.tarih = tarih;
    }

    public LocalTime getBaslangicSaati() {
        return baslangicSaati;
    }

    public void setBaslangicSaati(LocalTime baslangicSaati) {
        this.baslangicSaati = baslangicSaati;
    }

    public LocalTime getBitisSaati() {
        return bitisSaati;
    }

    public void setBitisSaati(LocalTime bitisSaati) {
        this.bitisSaati = bitisSaati;
    }

    public String getDerslik() {
        return derslik;
    }

    public void setDerslik(String derslik) {
        this.derslik = derslik;
    }
}
