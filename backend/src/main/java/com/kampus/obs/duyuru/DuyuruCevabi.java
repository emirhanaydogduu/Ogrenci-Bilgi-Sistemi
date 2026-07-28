package com.kampus.obs.duyuru;

import java.time.LocalDateTime;

public class DuyuruCevabi {
    private final Long id;
    private final String baslik;
    private final String gonderen;
    private final String icerik;
    private final LocalDateTime tarih;
    private final boolean okunduMu;

    public DuyuruCevabi(Duyuru duyuru) {
        this.id = duyuru.getId();
        this.baslik = duyuru.getBaslik();
        this.gonderen = duyuru.getGonderen();
        this.icerik = duyuru.getIcerik();
        this.tarih = duyuru.getTarih();
        this.okunduMu = duyuru.isOkunduMu();
    }

    public Long getId() { return id; }
    public String getBaslik() { return baslik; }
    public String getGonderen() { return gonderen; }
    public String getIcerik() { return icerik; }
    public LocalDateTime getTarih() { return tarih; }
    public boolean isOkunduMu() { return okunduMu; }
}
