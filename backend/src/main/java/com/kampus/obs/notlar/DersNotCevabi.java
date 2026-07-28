package com.kampus.obs.notlar;

public class DersNotCevabi {
    private final Long id;
    private final String kod;
    private final String ad;
    private final int kredi;
    private final double vize;
    private final double finalNotu;
    private final double ortalama;
    private final String harfNotu;
    private final double katsayi;
    private final boolean gectiMi;

    public DersNotCevabi(NotKaydi kayit) {
        this.id = kayit.getId();
        this.kod = kayit.getDersKodu();
        this.ad = kayit.getDersAdi();
        this.kredi = kayit.getKredi();
        this.vize = kayit.getVize();
        this.finalNotu = kayit.getFinalNotu();
        this.ortalama = ortalamaHesapla(vize, finalNotu);
        this.harfNotu = harfNotuHesapla(kayit.getHarfKesen(), ortalama, vize, finalNotu);
        this.katsayi = katsayiHesapla(harfNotu);
        this.gectiMi = harfNotu.equals("AA")
            || harfNotu.equals("BA")
            || harfNotu.equals("BB")
            || harfNotu.equals("CB")
            || harfNotu.equals("CC")
            || harfNotu.equals("DC")
            || harfNotu.equals("DD");
    }

    private static double ortalamaHesapla(double vize, double finalNotu) {
        return (vize * 0.4) + (finalNotu * 0.6);
    }

    private static String harfNotuHesapla(String harfKesen, double ortalama, double vize, double finalNotu) {
        if (harfKesen != null && !harfKesen.isBlank()) return harfKesen;
        if (vize == 0 && finalNotu == 0) return "-";
        if (ortalama >= 90) return "AA";
        if (ortalama >= 85) return "BA";
        if (ortalama >= 80) return "BB";
        if (ortalama >= 75) return "CB";
        if (ortalama >= 65) return "CC";
        if (ortalama >= 58) return "DC";
        if (ortalama >= 50) return "DD";
        if (ortalama >= 40) return "FD";
        return "FF";
    }

    private static double katsayiHesapla(String harfNotu) {
        return switch (harfNotu) {
            case "AA" -> 4.0;
            case "BA" -> 3.5;
            case "BB" -> 3.0;
            case "CB" -> 2.5;
            case "CC" -> 2.0;
            case "DC" -> 1.5;
            case "DD" -> 1.0;
            case "FD" -> 0.5;
            default -> 0.0;
        };
    }

    public Long getId() { return id; }
    public String getKod() { return kod; }
    public String getAd() { return ad; }
    public int getKredi() { return kredi; }
    public double getVize() { return vize; }
    public double getFinalNotu() { return finalNotu; }
    public double getOrtalama() { return ortalama; }
    public String getHarfNotu() { return harfNotu; }
    public double getKatsayi() { return katsayi; }
    public boolean isGectiMi() { return gectiMi; }
}
