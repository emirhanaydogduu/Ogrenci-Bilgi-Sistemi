package com.kampus.obs.ogrenci;

public class DanismanCevabi {
    private final Long id;
    private final String ad;
    private final String soyad;
    private final String adSoyad;
    private final String unvan;
    private final String email;
    private final String telefon;
    private final String ofis;
    private final String gorusmeSaatleri;
    private final String fotografUrl;
    public DanismanCevabi(Akademisyen akademisyen) {
        this.id = akademisyen.getId();
        this.ad = akademisyen.getAd();
        this.soyad = akademisyen.getSoyad();
        this.adSoyad = birlestir(akademisyen.getUnvan(), akademisyen.getAd(), akademisyen.getSoyad());
        this.unvan = akademisyen.getUnvan();
        this.email = akademisyen.getEmail();
        this.telefon = akademisyen.getTelefon();
        this.ofis = akademisyen.getOfis();
        this.gorusmeSaatleri = akademisyen.getGorusmeSaatleri();
        this.fotografUrl = akademisyen.getFotografUrl();
    }
    private static String birlestir(String... parcalar) {
        StringBuilder sonuc = new StringBuilder();
        for (String parca : parcalar) {
            if (parca != null && !parca.isBlank()) {
                if (sonuc.length() > 0) sonuc.append(' ');
                sonuc.append(parca.trim());
            }
        }
        return sonuc.toString();
    }
    public Long getId() { return id; }
    public String getAd() { return ad; }
    public String getSoyad() { return soyad; }
    public String getAdSoyad() { return adSoyad; }
    public String getUnvan() { return unvan; }
    public String getEmail() { return email; }
    public String getTelefon() { return telefon; }
    public String getOfis() { return ofis; }
    public String getGorusmeSaatleri() { return gorusmeSaatleri; }
    public String getFotografUrl() { return fotografUrl; }
}
