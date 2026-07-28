package com.kampus.obs.mufredat;

import java.util.List;

public class MufredatCevabi {

    private final String ogrenciNo;
    private final String bolum;
    private final int mufredatYili;
    private final int toplamAkts;
    private final int tamamlananAkts;
    private final int zorunluToplamAkts;
    private final int zorunluTamamlananAkts;
    private final int secmeliToplamAkts;
    private final int secmeliTamamlananAkts;
    private final int basariliDersSayisi;
    private final int basarisizDersSayisi;
    private final int alinanDersSayisi;
    private final int alinmayanDersSayisi;
    private final List<MufredatDersDurumuCevabi> dersler;

    public MufredatCevabi(
            String ogrenciNo,
            String bolum,
            int mufredatYili,
            List<MufredatDersDurumuCevabi> dersler
    ) {
        this.ogrenciNo = ogrenciNo;
        this.bolum = bolum;
        this.mufredatYili = mufredatYili;
        this.dersler = List.copyOf(dersler);

        this.toplamAkts = dersler.stream()
                .mapToInt(MufredatDersDurumuCevabi::getAkts)
                .sum();

        this.tamamlananAkts = dersler.stream()
                .filter(ders -> "BASARILI".equals(ders.getDurum()))
                .mapToInt(MufredatDersDurumuCevabi::getAkts)
                .sum();

        this.zorunluToplamAkts = dersler.stream()
                .filter(MufredatDersDurumuCevabi::isZorunluMu)
                .mapToInt(MufredatDersDurumuCevabi::getAkts)
                .sum();

        this.zorunluTamamlananAkts = dersler.stream()
                .filter(MufredatDersDurumuCevabi::isZorunluMu)
                .filter(ders -> "BASARILI".equals(ders.getDurum()))
                .mapToInt(MufredatDersDurumuCevabi::getAkts)
                .sum();

        this.secmeliToplamAkts = dersler.stream()
                .filter(ders -> !ders.isZorunluMu())
                .mapToInt(MufredatDersDurumuCevabi::getAkts)
                .sum();

        this.secmeliTamamlananAkts = dersler.stream()
                .filter(ders -> !ders.isZorunluMu())
                .filter(ders -> "BASARILI".equals(ders.getDurum()))
                .mapToInt(MufredatDersDurumuCevabi::getAkts)
                .sum();

        this.basariliDersSayisi = durumSayisi("BASARILI");
        this.basarisizDersSayisi = durumSayisi("BASARISIZ");
        this.alinanDersSayisi = durumSayisi("ALINIYOR");
        this.alinmayanDersSayisi = durumSayisi("ALINMADI");
    }

    private int durumSayisi(String durum) {
        return (int) dersler.stream()
                .filter(ders -> durum.equals(ders.getDurum()))
                .count();
    }

    public String getOgrenciNo() {
        return ogrenciNo;
    }

    public String getBolum() {
        return bolum;
    }

    public int getMufredatYili() {
        return mufredatYili;
    }

    public int getToplamAkts() {
        return toplamAkts;
    }

    public int getTamamlananAkts() {
        return tamamlananAkts;
    }

    public int getZorunluToplamAkts() {
        return zorunluToplamAkts;
    }

    public int getZorunluTamamlananAkts() {
        return zorunluTamamlananAkts;
    }

    public int getSecmeliToplamAkts() {
        return secmeliToplamAkts;
    }

    public int getSecmeliTamamlananAkts() {
        return secmeliTamamlananAkts;
    }

    public int getBasariliDersSayisi() {
        return basariliDersSayisi;
    }

    public int getBasarisizDersSayisi() {
        return basarisizDersSayisi;
    }

    public int getAlinanDersSayisi() {
        return alinanDersSayisi;
    }

    public int getAlinmayanDersSayisi() {
        return alinmayanDersSayisi;
    }

    public List<MufredatDersDurumuCevabi> getDersler() {
        return dersler;
    }
}
