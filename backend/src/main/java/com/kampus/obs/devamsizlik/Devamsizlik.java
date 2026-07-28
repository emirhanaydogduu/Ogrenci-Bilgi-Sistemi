package com.kampus.obs.devamsizlik;

import jakarta.persistence.*;

@Entity
@Table(
    name = "devamsizliklar",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_devamsizlik_ogrenci_ders",
            columnNames = {"ogrenci_no", "ders_kodu"}
        )
    },
    indexes = {
        @Index(
            name = "idx_devamsizlik_ogrenci_no",
            columnList = "ogrenci_no"
        )
    }
)
public class Devamsizlik {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", nullable = false, length = 30)
    private String ogrenciNo;

    @Column(name = "ders_kodu", nullable = false, length = 30)
    private String dersKodu;

    @Column(name = "ders_adi", nullable = false, length = 150)
    private String dersAdi;

    @Column(name = "toplam_ders_saati", nullable = false)
    private Integer toplamDersSaati;

    @Column(name = "devamsiz_ders_saati", nullable = false)
    private Integer devamsizDersSaati;

    @Column(name = "devamsizlik_siniri", nullable = false)
    private Integer devamsizlikSiniri;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getOgrenciNo() {
        return ogrenciNo;
    }

    public void setOgrenciNo(String ogrenciNo) {
        this.ogrenciNo = ogrenciNo;
    }

    public String getDersKodu() {
        return dersKodu;
    }

    public void setDersKodu(String dersKodu) {
        this.dersKodu = dersKodu;
    }

    public String getDersAdi() {
        return dersAdi;
    }

    public void setDersAdi(String dersAdi) {
        this.dersAdi = dersAdi;
    }

    public Integer getToplamDersSaati() {
        return toplamDersSaati;
    }

    public void setToplamDersSaati(Integer toplamDersSaati) {
        this.toplamDersSaati = toplamDersSaati;
    }

    public Integer getDevamsizDersSaati() {
        return devamsizDersSaati;
    }

    public void setDevamsizDersSaati(Integer devamsizDersSaati) {
        this.devamsizDersSaati = devamsizDersSaati;
    }

    public Integer getDevamsizlikSiniri() {
        return devamsizlikSiniri;
    }

    public void setDevamsizlikSiniri(Integer devamsizlikSiniri) {
        this.devamsizlikSiniri = devamsizlikSiniri;
    }
}
