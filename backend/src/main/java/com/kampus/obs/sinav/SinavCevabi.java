package com.kampus.obs.sinav;

import java.time.format.DateTimeFormatter;

public class SinavCevabi {

    private static final DateTimeFormatter TARIH_FORMATI =
        DateTimeFormatter.ofPattern("yyyy-MM-dd");

    private static final DateTimeFormatter SAAT_FORMATI =
        DateTimeFormatter.ofPattern("HH:mm");

    private final Long id;
    private final String dersKodu;
    private final String dersAdi;
    private final String sinavTuru;
    private final String tarih;
    private final String baslangicSaati;
    private final String bitisSaati;
    private final String derslik;

    public SinavCevabi(Sinav sinav) {
        this.id = sinav.getId();
        this.dersKodu = sinav.getDersKodu();
        this.dersAdi = sinav.getDersAdi();
        this.sinavTuru = sinav.getSinavTuru();

        this.tarih = sinav.getTarih() == null
            ? null
            : sinav.getTarih().format(TARIH_FORMATI);

        this.baslangicSaati = sinav.getBaslangicSaati() == null
            ? null
            : sinav.getBaslangicSaati().format(SAAT_FORMATI);

        this.bitisSaati = sinav.getBitisSaati() == null
            ? null
            : sinav.getBitisSaati().format(SAAT_FORMATI);

        this.derslik = sinav.getDerslik();
    }

    public Long getId() {
        return id;
    }

    public String getDersKodu() {
        return dersKodu;
    }

    public String getDersAdi() {
        return dersAdi;
    }

    public String getSinavTuru() {
        return sinavTuru;
    }

    public String getTarih() {
        return tarih;
    }

    public String getBaslangicSaati() {
        return baslangicSaati;
    }

    public String getBitisSaati() {
        return bitisSaati;
    }

    public String getDerslik() {
        return derslik;
    }
}
