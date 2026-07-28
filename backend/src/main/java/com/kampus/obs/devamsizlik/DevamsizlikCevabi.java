package com.kampus.obs.devamsizlik;

public class DevamsizlikCevabi {

    private final Long id;
    private final String dersKodu;
    private final String dersAdi;
    private final int toplamDersSaati;
    private final int katildigiDersSaati;
    private final int devamsizDersSaati;
    private final int devamsizlikSiniri;
    private final int kalanDevamsizlikHakki;
    private final double devamYuzdesi;
    private final String durum;

    public DevamsizlikCevabi(Devamsizlik devamsizlik) {
        this.id = devamsizlik.getId();
        this.dersKodu = devamsizlik.getDersKodu();
        this.dersAdi = devamsizlik.getDersAdi();

        this.toplamDersSaati = guvenliDeger(
            devamsizlik.getToplamDersSaati()
        );

        this.devamsizDersSaati = guvenliDeger(
            devamsizlik.getDevamsizDersSaati()
        );

        this.devamsizlikSiniri = guvenliDeger(
            devamsizlik.getDevamsizlikSiniri()
        );

        this.katildigiDersSaati = Math.max(
            toplamDersSaati - devamsizDersSaati,
            0
        );

        this.kalanDevamsizlikHakki = Math.max(
            devamsizlikSiniri - devamsizDersSaati,
            0
        );

        if (toplamDersSaati == 0) {
            this.devamYuzdesi = 100.0;
        } else {
            double oran =
                katildigiDersSaati * 100.0 / toplamDersSaati;

            this.devamYuzdesi =
                Math.round(oran * 10.0) / 10.0;
        }

        if (devamsizDersSaati > devamsizlikSiniri) {
            this.durum = "KALDI";
        } else if (devamsizDersSaati == devamsizlikSiniri) {
            this.durum = "SINIRDA";
        } else {
            this.durum = "UYGUN";
        }
    }

    private int guvenliDeger(Integer deger) {
        if (deger == null) {
            return 0;
        }

        return Math.max(deger, 0);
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

    public int getToplamDersSaati() {
        return toplamDersSaati;
    }

    public int getKatildigiDersSaati() {
        return katildigiDersSaati;
    }

    public int getDevamsizDersSaati() {
        return devamsizDersSaati;
    }

    public int getDevamsizlikSiniri() {
        return devamsizlikSiniri;
    }

    public int getKalanDevamsizlikHakki() {
        return kalanDevamsizlikHakki;
    }

    public double getDevamYuzdesi() {
        return devamYuzdesi;
    }

    public String getDurum() {
        return durum;
    }
}
