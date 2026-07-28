package com.kampus.obs.auth;

public class GirisCevabi {

    private boolean basarili;
    private String mesaj;
    private Long ogrenciId;
    private String ogrenciNo;
    private String adSoyad;

    public GirisCevabi(
        boolean basarili,
        String mesaj,
        Long ogrenciId,
        String ogrenciNo,
        String adSoyad
    ) {
        this.basarili = basarili;
        this.mesaj = mesaj;
        this.ogrenciId = ogrenciId;
        this.ogrenciNo = ogrenciNo;
        this.adSoyad = adSoyad;
    }

    public boolean isBasarili() {
        return basarili;
    }

    public String getMesaj() {
        return mesaj;
    }

    public Long getOgrenciId() {
        return ogrenciId;
    }

    public String getOgrenciNo() {
        return ogrenciNo;
    }

    public String getAdSoyad() {
        return adSoyad;
    }
}
