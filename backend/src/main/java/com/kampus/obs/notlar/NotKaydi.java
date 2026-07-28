package com.kampus.obs.notlar;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.kampus.obs.ders.Ders;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.Transient;

@Entity
@Table(name = "notlar")
public class NotKaydi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", nullable = false)
    private String ogrenciNo;

    @Column(name = "donem_adi", nullable = false)
    private String donemAdi;

    @Column(name = "aktif_donem", nullable = false)
    private boolean aktifDonem;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "ders_id")
    private Ders ders;

    @Transient
    private String istekDersKodu;

    private double vize;

    @Column(name = "final_notu")
    private double finalNotu;

    @Column(name = "harf_kesen")
    private String harfKesen;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getOgrenciNo() { return ogrenciNo; }
    public void setOgrenciNo(String ogrenciNo) { this.ogrenciNo = ogrenciNo; }

    public String getDonemAdi() { return donemAdi; }
    public void setDonemAdi(String donemAdi) { this.donemAdi = donemAdi; }

    public boolean isAktifDonem() { return aktifDonem; }
    public void setAktifDonem(boolean aktifDonem) { this.aktifDonem = aktifDonem; }

    @JsonIgnore
    public Ders getDers() { return ders; }
    public void setDers(Ders ders) { this.ders = ders; }

    public String getDersKodu() {
        return ders == null ? istekDersKodu : ders.getKod();
    }

    public void setDersKodu(String dersKodu) {
        this.istekDersKodu = dersKodu;
    }

    public String getDersAdi() {
        return ders == null ? null : ders.getAd();
    }

    public void setDersAdi(String dersAdi) {
        // Geriye dönük JSON uyumluluğu için kabul edilir; gerçek değer dersler tablosundan gelir.
    }

    public int getKredi() {
        return ders == null || ders.getKredi() == null ? 0 : ders.getKredi();
    }

    public void setKredi(int kredi) {
        // Geriye dönük JSON uyumluluğu için kabul edilir; gerçek değer dersler tablosundan gelir.
    }

    public double getVize() { return vize; }
    public void setVize(double vize) { this.vize = vize; }

    public double getFinalNotu() { return finalNotu; }
    public void setFinalNotu(double finalNotu) { this.finalNotu = finalNotu; }

    public String getHarfKesen() { return harfKesen; }
    public void setHarfKesen(String harfKesen) { this.harfKesen = harfKesen; }
}
