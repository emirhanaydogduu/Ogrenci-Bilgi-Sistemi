package com.kampus.obs.ogrenci;

import java.time.LocalDate;

public class OgrenciProfilCevabi {
    private final Long id;
    private final String ogrenciNo;
    private final String ad;
    private final String soyad;
    private final String adSoyad;
    private final String fakulte;
    private final String bolum;
    private final int sinif;
    private final String email;
    private final String telefon;
    private final String tcKimlikNo;
    private final LocalDate dogumTarihi;
    private final String program;
    private final Integer kayitYili;
    private final String ogrenimDurumu;
    private final String fotografUrl;

    public OgrenciProfilCevabi(Ogrenci ogrenci) {
        this.id = ogrenci.getId();
        this.ogrenciNo = ogrenci.getOgrenciNo();
        this.ad = ogrenci.getAd();
        this.soyad = ogrenci.getSoyad();
        this.adSoyad = ogrenci.getAd() + " " + ogrenci.getSoyad();
        this.fakulte = ogrenci.getFakulte();
        this.bolum = ogrenci.getBolum();
        this.sinif = ogrenci.getSinif();
        this.email = ogrenci.getEmail();
        this.telefon = ogrenci.getTelefon();
        this.tcKimlikNo = ogrenci.getTcKimlikNo();
        this.dogumTarihi = ogrenci.getDogumTarihi();
        this.program = ogrenci.getProgram();
        this.kayitYili = ogrenci.getKayitYili();
        this.ogrenimDurumu = ogrenci.getOgrenimDurumu();
        this.fotografUrl = ogrenci.getFotografUrl();
    }

    public Long getId() { return id; }
    public String getOgrenciNo() { return ogrenciNo; }
    public String getAd() { return ad; }
    public String getSoyad() { return soyad; }
    public String getAdSoyad() { return adSoyad; }
    public String getFakulte() { return fakulte; }
    public String getBolum() { return bolum; }
    public int getSinif() { return sinif; }
    public String getEmail() { return email; }
    public String getTelefon() { return telefon; }
    public String getTcKimlikNo() { return tcKimlikNo; }
    public LocalDate getDogumTarihi() { return dogumTarihi; }
    public String getProgram() { return program; }
    public Integer getKayitYili() { return kayitYili; }
    public String getOgrenimDurumu() { return ogrenimDurumu; }
    public String getFotografUrl() { return fotografUrl; }
}
