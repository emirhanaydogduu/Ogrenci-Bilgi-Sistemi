package com.kampus.obs.notlar;

import java.util.List;

public class DonemNotCevabi {
    private final String ad;
    private final boolean aktifMi;
    private final List<DersNotCevabi> dersler;
    private final double donemOrtalamasi;
    private final int toplamKredi;

    public DonemNotCevabi(String ad, boolean aktifMi, List<DersNotCevabi> dersler) {
        this.ad = ad;
        this.aktifMi = aktifMi;
        this.dersler = dersler;
        this.toplamKredi = dersler.stream()
            .filter(d -> !d.getHarfNotu().equals("-"))
            .mapToInt(DersNotCevabi::getKredi)
            .sum();
        double toplamPuan = dersler.stream()
            .filter(d -> !d.getHarfNotu().equals("-"))
            .mapToDouble(d -> d.getKatsayi() * d.getKredi())
            .sum();
        this.donemOrtalamasi = toplamKredi == 0 ? 0.0 : toplamPuan / toplamKredi;
    }

    public String getAd() { return ad; }
    public boolean isAktifMi() { return aktifMi; }
    public List<DersNotCevabi> getDersler() { return dersler; }
    public double getDonemOrtalamasi() { return donemOrtalamasi; }
    public int getToplamKredi() { return toplamKredi; }
}
