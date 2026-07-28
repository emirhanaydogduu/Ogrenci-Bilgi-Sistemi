package com.kampus.obs.duyuru;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "duyurular")
public class Duyuru {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", length = 30)
    private String ogrenciNo;

    @Column(nullable = false, length = 200)
    private String baslik;

    @Column(nullable = false, length = 150)
    private String gonderen;

    @Column(nullable = false, columnDefinition = "text")
    private String icerik;

    @Column(nullable = false)
    private LocalDateTime tarih;

    @Column(name = "okundu_mu", nullable = false)
    private boolean okunduMu;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getOgrenciNo() { return ogrenciNo; }
    public void setOgrenciNo(String ogrenciNo) { this.ogrenciNo = ogrenciNo; }
    public String getBaslik() { return baslik; }
    public void setBaslik(String baslik) { this.baslik = baslik; }
    public String getGonderen() { return gonderen; }
    public void setGonderen(String gonderen) { this.gonderen = gonderen; }
    public String getIcerik() { return icerik; }
    public void setIcerik(String icerik) { this.icerik = icerik; }
    public LocalDateTime getTarih() { return tarih; }
    public void setTarih(LocalDateTime tarih) { this.tarih = tarih; }
    public boolean isOkunduMu() { return okunduMu; }
    public void setOkunduMu(boolean okunduMu) { this.okunduMu = okunduMu; }
}
