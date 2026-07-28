package com.kampus.obs.derssecimi;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
        name = "ogrenci_ders_secimleri",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_ogrenci_ders",
                        columnNames = {"ogrenci_no", "ders_id"}
                )
        }
)
public class OgrenciDersSecimi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", nullable = false)
    private String ogrenciNo;

    @Column(name = "ders_id", nullable = false)
    private Long dersId;

    @Column(nullable = false)
    private String durum = "TASLAK";

    public OgrenciDersSecimi() {
    }

    public OgrenciDersSecimi(
            String ogrenciNo,
            Long dersId,
            String durum
    ) {
        this.ogrenciNo = ogrenciNo;
        this.dersId = dersId;
        this.durum = durum;
    }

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

    public Long getDersId() {
        return dersId;
    }

    public void setDersId(Long dersId) {
        this.dersId = dersId;
    }

    public String getDurum() {
        return durum;
    }

    public void setDurum(String durum) {
        this.durum = durum;
    }
}