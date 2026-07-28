package com.kampus.obs.acilanders;

import jakarta.persistence.*;

@Entity
@Table(name = "acilan_dersler")
public class AcilanDers {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String donem;

    @Column(name = "ders_kodu", nullable = false)
    private String dersKodu;

    @Column(name = "ders_adi", nullable = false)
    private String dersAdi;

    @Column(nullable = false)
    private Integer akts;

    @Column(name = "zorunlu_mu", nullable = false)
    private Boolean zorunluMu;

    @Column(name = "ogretim_elemani", nullable = false)
    private String ogretimElemani;

    @Column(nullable = false)
    private Integer kontenjan;

    public AcilanDers() {
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getDonem() {
        return donem;
    }

    public void setDonem(String donem) {
        this.donem = donem;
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

    public Integer getAkts() {
        return akts;
    }

    public void setAkts(Integer akts) {
        this.akts = akts;
    }

    public Boolean getZorunluMu() {
        return zorunluMu;
    }

    public void setZorunluMu(Boolean zorunluMu) {
        this.zorunluMu = zorunluMu;
    }

    public String getOgretimElemani() {
        return ogretimElemani;
    }

    public void setOgretimElemani(String ogretimElemani) {
        this.ogretimElemani = ogretimElemani;
    }

    public Integer getKontenjan() {
        return kontenjan;
    }

    public void setKontenjan(Integer kontenjan) {
        this.kontenjan = kontenjan;
    }
}