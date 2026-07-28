package com.kampus.obs.dersprogrami;

import jakarta.persistence.*;
import java.time.LocalTime;

@Entity
@Table(
    name = "ders_programi",
    indexes = {
        @Index(
            name = "idx_ders_programi_ogrenci_no",
            columnList = "ogrenci_no"
        )
    }
)
public class DersProgrami {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", nullable = false, length = 30)
    private String ogrenciNo;

    @Column(name = "ders_kodu", nullable = false, length = 30)
    private String dersKodu;

    @Column(name = "ders_adi", nullable = false, length = 150)
    private String dersAdi;

    @Column(nullable = false, length = 20)
    private String gun;

    @Column(name = "baslangic_saati", nullable = false)
    private LocalTime baslangicSaati;

    @Column(name = "bitis_saati", nullable = false)
    private LocalTime bitisSaati;

    @Column(length = 50)
    private String derslik;

    @Column(name = "ogretim_elemani", length = 150)
    private String ogretimElemani;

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

    public String getGun() {
        return gun;
    }

    public void setGun(String gun) {
        this.gun = gun;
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

    public String getOgretimElemani() {
        return ogretimElemani;
    }

    public void setOgretimElemani(String ogretimElemani) {
        this.ogretimElemani = ogretimElemani;
    }
}
