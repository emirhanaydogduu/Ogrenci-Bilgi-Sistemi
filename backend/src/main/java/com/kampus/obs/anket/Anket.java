package com.kampus.obs.anket;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "anketler")
public class Anket {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(
            name = "ders_kodu",
            nullable = false
    )
    private String dersKodu;

    @Column(
            name = "ders_adi",
            nullable = false
    )
    private String dersAdi;

    @Column(
            name = "hoca_adi",
            nullable = false
    )
    private String hocaAdi;

    @Column(
            nullable = false
    )
    private String donem;

    @Column(
            name = "aktif_mi",
            nullable = false
    )
    private Boolean aktifMi = true;

    public Anket() {
    }

    public Anket(
            String dersKodu,
            String dersAdi,
            String hocaAdi,
            String donem,
            Boolean aktifMi
    ) {
        this.dersKodu = dersKodu;
        this.dersAdi = dersAdi;
        this.hocaAdi = hocaAdi;
        this.donem = donem;
        this.aktifMi = aktifMi;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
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

    public String getHocaAdi() {
        return hocaAdi;
    }

    public void setHocaAdi(String hocaAdi) {
        this.hocaAdi = hocaAdi;
    }

    public String getDonem() {
        return donem;
    }

    public void setDonem(String donem) {
        this.donem = donem;
    }

    public Boolean getAktifMi() {
        return aktifMi;
    }

    public void setAktifMi(Boolean aktifMi) {
        this.aktifMi = aktifMi;
    }
}