package com.kampus.obs.notlar;

import jakarta.persistence.*;

@Entity
@Table(name = "notlar") // PostgreSQL'de oluşturulacak tablonun adı!
public class NotKaydi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String ogrenciNo;
    private String donemAdi;
    private boolean aktifDonem;
    private String dersKodu;
    private String dersAdi;
    private int kredi;
    private double vize;
    private double finalNotu;
    private String harfKesen;

    // --- GETTER VE SETTER METOTLARI ---
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getOgrenciNo() { return ogrenciNo; }
    public void setOgrenciNo(String ogrenciNo) { this.ogrenciNo = ogrenciNo; }

    public String getDonemAdi() { return donemAdi; }
    public void setDonemAdi(String donemAdi) { this.donemAdi = donemAdi; }

    public boolean isAktifDonem() { return aktifDonem; }
    public void setAktifDonem(boolean aktifDonem) { this.aktifDonem = aktifDonem; }

    public String getDersKodu() { return dersKodu; }
    public void setDersKodu(String dersKodu) { this.dersKodu = dersKodu; }

    public String getDersAdi() { return dersAdi; }
    public void setDersAdi(String dersAdi) { this.dersAdi = dersAdi; }

    public int getKredi() { return kredi; }
    public void setKredi(int kredi) { this.kredi = kredi; }

    public double getVize() { return vize; }
    public void setVize(double vize) { this.vize = vize; }

    public double getFinalNotu() { return finalNotu; }
    public void setFinalNotu(double finalNotu) { this.finalNotu = finalNotu; }

    public String getHarfKesen() { return harfKesen; }
    public void setHarfKesen(String harfKesen) { this.harfKesen = harfKesen; }
}