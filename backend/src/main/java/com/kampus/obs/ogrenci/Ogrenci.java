package com.kampus.obs.ogrenci;

import java.time.LocalDate;
import jakarta.persistence.*;

@Entity
@Table(name = "ogrenciler")
public class Ogrenci {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", nullable = false, unique = true)
    private String ogrenciNo;

    @Column(nullable = false)
    private String sifre;

    @Column(nullable = false)
    private String ad;

    @Column(nullable = false)
    private String soyad;

    private String bolum;
    private String fakulte;
    private int sinif;
    private String email;
    private String telefon;

    @Column(name = "tc_kimlik_no", unique = true)
    private String tcKimlikNo;

    @Column(name = "dogum_tarihi")
    private LocalDate dogumTarihi;

    private String program;

    @Column(name = "kayit_yili")
    private Integer kayitYili;

    @Column(name = "ogrenim_durumu")
    private String ogrenimDurumu;

    @Column(name = "fotograf_url")
    private String fotografUrl;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "danisman_id")
    private Akademisyen danisman;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getOgrenciNo() { return ogrenciNo; }
    public void setOgrenciNo(String ogrenciNo) { this.ogrenciNo = ogrenciNo; }
    public String getSifre() { return sifre; }
    public void setSifre(String sifre) { this.sifre = sifre; }
    public String getAd() { return ad; }
    public void setAd(String ad) { this.ad = ad; }
    public String getSoyad() { return soyad; }
    public void setSoyad(String soyad) { this.soyad = soyad; }
    public String getBolum() { return bolum; }
    public void setBolum(String bolum) { this.bolum = bolum; }
    public String getFakulte() { return fakulte; }
    public void setFakulte(String fakulte) { this.fakulte = fakulte; }
    public int getSinif() { return sinif; }
    public void setSinif(int sinif) { this.sinif = sinif; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getTelefon() { return telefon; }
    public void setTelefon(String telefon) { this.telefon = telefon; }
    public String getTcKimlikNo() { return tcKimlikNo; }
    public void setTcKimlikNo(String tcKimlikNo) { this.tcKimlikNo = tcKimlikNo; }
    public LocalDate getDogumTarihi() { return dogumTarihi; }
    public void setDogumTarihi(LocalDate dogumTarihi) { this.dogumTarihi = dogumTarihi; }
    public String getProgram() { return program; }
    public void setProgram(String program) { this.program = program; }
    public Integer getKayitYili() { return kayitYili; }
    public void setKayitYili(Integer kayitYili) { this.kayitYili = kayitYili; }
    public String getOgrenimDurumu() { return ogrenimDurumu; }
    public void setOgrenimDurumu(String ogrenimDurumu) { this.ogrenimDurumu = ogrenimDurumu; }
    public String getFotografUrl() { return fotografUrl; }
    public void setFotografUrl(String fotografUrl) { this.fotografUrl = fotografUrl; }
    public Akademisyen getDanisman() { return danisman; }
    public void setDanisman(Akademisyen danisman) { this.danisman = danisman; }
}
