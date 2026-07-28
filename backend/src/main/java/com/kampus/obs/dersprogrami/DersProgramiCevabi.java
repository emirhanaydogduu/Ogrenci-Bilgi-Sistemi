package com.kampus.obs.dersprogrami;

import java.time.format.DateTimeFormatter;

public class DersProgramiCevabi {

    private static final DateTimeFormatter SAAT_FORMATI =
        DateTimeFormatter.ofPattern("HH:mm");

    private final Long id;
    private final String dersKodu;
    private final String dersAdi;
    private final String gun;
    private final String baslangicSaati;
    private final String bitisSaati;
    private final String derslik;
    private final String ogretimElemani;

    public DersProgramiCevabi(DersProgrami ders) {
        this.id = ders.getId();
        this.dersKodu = ders.getDersKodu();
        this.dersAdi = ders.getDersAdi();
        this.gun = ders.getGun();

        this.baslangicSaati = ders.getBaslangicSaati()
            .format(SAAT_FORMATI);

        this.bitisSaati = ders.getBitisSaati()
            .format(SAAT_FORMATI);

        this.derslik = ders.getDerslik();
        this.ogretimElemani = ders.getOgretimElemani();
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

    public String getGun() {
        return gun;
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

    public String getOgretimElemani() {
        return ogretimElemani;
    }
}
