package com.kampus.obs.mufredat;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
        name = "mufredat_dersleri",
        uniqueConstraints = @UniqueConstraint(
                name = "uk_mufredat_bolum_yil_ders",
                columnNames = {
                        "bolum",
                        "mufredat_yili",
                        "ders_kodu"
                }
        )
)
public class MufredatDersi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String bolum;

    @Column(name = "mufredat_yili", nullable = false)
    private Integer mufredatYili;

    @Column(nullable = false)
    private Integer yariyil;

    @Column(name = "ders_kodu", nullable = false)
    private String dersKodu;

    @Column(name = "ders_adi", nullable = false)
    private String dersAdi;

    @Column(nullable = false)
    private Integer kredi;

    @Column(nullable = false)
    private Integer akts;

    @Column(name = "zorunlu_mu", nullable = false)
    private Boolean zorunluMu;

    @Column(name = "secmeli_grup")
    private String secmeliGrup;

    public MufredatDersi() {
    }

    public MufredatDersi(
            String bolum,
            Integer mufredatYili,
            Integer yariyil,
            String dersKodu,
            String dersAdi,
            Integer kredi,
            Integer akts,
            Boolean zorunluMu,
            String secmeliGrup
    ) {
        this.bolum = bolum;
        this.mufredatYili = mufredatYili;
        this.yariyil = yariyil;
        this.dersKodu = dersKodu;
        this.dersAdi = dersAdi;
        this.kredi = kredi;
        this.akts = akts;
        this.zorunluMu = zorunluMu;
        this.secmeliGrup = secmeliGrup;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getBolum() {
        return bolum;
    }

    public void setBolum(String bolum) {
        this.bolum = bolum;
    }

    public Integer getMufredatYili() {
        return mufredatYili;
    }

    public void setMufredatYili(Integer mufredatYili) {
        this.mufredatYili = mufredatYili;
    }

    public Integer getYariyil() {
        return yariyil;
    }

    public void setYariyil(Integer yariyil) {
        this.yariyil = yariyil;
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

    public Integer getKredi() {
        return kredi;
    }

    public void setKredi(Integer kredi) {
        this.kredi = kredi;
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

    public String getSecmeliGrup() {
        return secmeliGrup;
    }

    public void setSecmeliGrup(String secmeliGrup) {
        this.secmeliGrup = secmeliGrup;
    }
}
