package com.kampus.obs.ogrenci;

import jakarta.persistence.*;

@Entity
@Table(name = "akademisyenler")
public class Akademisyen {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false)
    private String ad;
    @Column(nullable = false)
    private String soyad;
    private String unvan;
    @Column(nullable = false, unique = true)
    private String email;
    private String telefon;
    private String ofis;
    @Column(name = "gorusme_saatleri", length = 500)
    private String gorusmeSaatleri;
    @Column(name = "fotograf_url")
    private String fotografUrl;
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getAd() { return ad; }
    public void setAd(String ad) { this.ad = ad; }
    public String getSoyad() { return soyad; }
    public void setSoyad(String soyad) { this.soyad = soyad; }
    public String getUnvan() { return unvan; }
    public void setUnvan(String unvan) { this.unvan = unvan; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getTelefon() { return telefon; }
    public void setTelefon(String telefon) { this.telefon = telefon; }
    public String getOfis() { return ofis; }
    public void setOfis(String ofis) { this.ofis = ofis; }
    public String getGorusmeSaatleri() { return gorusmeSaatleri; }
    public void setGorusmeSaatleri(String gorusmeSaatleri) { this.gorusmeSaatleri = gorusmeSaatleri; }
    public String getFotografUrl() { return fotografUrl; }
    public void setFotografUrl(String fotografUrl) { this.fotografUrl = fotografUrl; }
}
