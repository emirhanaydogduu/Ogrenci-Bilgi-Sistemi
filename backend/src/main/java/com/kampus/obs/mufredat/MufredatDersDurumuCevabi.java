package com.kampus.obs.mufredat;

import com.kampus.obs.notlar.DersNotCevabi;
import com.kampus.obs.notlar.NotKaydi;
public class MufredatDersDurumuCevabi {

    private final Long id;
    private final int yariyil;
    private final String dersKodu;
    private final String dersAdi;
    private final int kredi;
    private final int akts;
    private final boolean zorunluMu;
    private final String secmeliGrup;
    private final String durum;
    private final String harfNotu;
    private final String donemAdi;
    private final Double vize;
    private final Double finalNotu;
    private final Double ortalama;

    public MufredatDersDurumuCevabi(
            MufredatDersi mufredatDersi,
            String durum,
            NotKaydi notKaydi
    ) {
        this.id = mufredatDersi.getId();
        this.yariyil = mufredatDersi.getYariyil();
        this.dersKodu = mufredatDersi.getDersKodu();
        this.dersAdi = mufredatDersi.getDersAdi();
        this.kredi = mufredatDersi.getKredi();
        this.akts = mufredatDersi.getAkts();
        this.zorunluMu = Boolean.TRUE.equals(
                mufredatDersi.getZorunluMu()
        );
        this.secmeliGrup = mufredatDersi.getSecmeliGrup();
        this.durum = durum;

        if (notKaydi == null) {
            this.harfNotu = "-";
            this.donemAdi = null;
            this.vize = null;
            this.finalNotu = null;
            this.ortalama = null;
        } else {
            DersNotCevabi dersNotu = new DersNotCevabi(notKaydi);
            this.harfNotu = dersNotu.getHarfNotu();
            this.donemAdi = notKaydi.getDonemAdi();
            this.vize = notKaydi.getVize();
            this.finalNotu = notKaydi.getFinalNotu();
            this.ortalama = dersNotu.getOrtalama();
        }
    }

    public Long getId() {
        return id;
    }

    public int getYariyil() {
        return yariyil;
    }

    public String getDersKodu() {
        return dersKodu;
    }

    public String getDersAdi() {
        return dersAdi;
    }

    public int getKredi() {
        return kredi;
    }

    public int getAkts() {
        return akts;
    }

    public boolean isZorunluMu() {
        return zorunluMu;
    }

    public String getSecmeliGrup() {
        return secmeliGrup;
    }

    public String getDurum() {
        return durum;
    }

    public String getHarfNotu() {
        return harfNotu;
    }

    public String getDonemAdi() {
        return donemAdi;
    }

    public Double getVize() {
        return vize;
    }

    public Double getFinalNotu() {
        return finalNotu;
    }

    public Double getOrtalama() {
        return ortalama;
    }
}
