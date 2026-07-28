package com.kampus.obs.anket;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

import java.time.LocalDateTime;

@Entity
@Table(
        name = "ogrenci_anket_cevaplari",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_ogrenci_anket",
                        columnNames = {
                                "ogrenci_no",
                                "anket_id"
                        }
                )
        }
)
public class OgrenciAnketCevabi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(
            name = "ogrenci_no",
            nullable = false
    )
    private String ogrenciNo;

    @Column(
            name = "anket_id",
            nullable = false
    )
    private Long anketId;

    @Column(
            name = "ders_puani",
            nullable = false
    )
    private Integer dersPuani;

    @Column(
            name = "hoca_puani",
            nullable = false
    )
    private Integer hocaPuani;

    @Column(
            name = "gorus",
            length = 1000
    )
    private String gorus;

    @Column(
            name = "tamamlanma_tarihi",
            nullable = false
    )
    private LocalDateTime tamamlanmaTarihi;

    public OgrenciAnketCevabi() {
    }

    public OgrenciAnketCevabi(
            String ogrenciNo,
            Long anketId,
            Integer dersPuani,
            Integer hocaPuani,
            String gorus
    ) {
        this.ogrenciNo = ogrenciNo;
        this.anketId = anketId;
        this.dersPuani = dersPuani;
        this.hocaPuani = hocaPuani;
        this.gorus = gorus;
    }

    @PrePersist
    public void kaydetmedenOnce() {
        if (tamamlanmaTarihi == null) {
            tamamlanmaTarihi = LocalDateTime.now();
        }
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

    public Long getAnketId() {
        return anketId;
    }

    public void setAnketId(Long anketId) {
        this.anketId = anketId;
    }

    public Integer getDersPuani() {
        return dersPuani;
    }

    public void setDersPuani(Integer dersPuani) {
        this.dersPuani = dersPuani;
    }

    public Integer getHocaPuani() {
        return hocaPuani;
    }

    public void setHocaPuani(Integer hocaPuani) {
        this.hocaPuani = hocaPuani;
    }

    public String getGorus() {
        return gorus;
    }

    public void setGorus(String gorus) {
        this.gorus = gorus;
    }

    public LocalDateTime getTamamlanmaTarihi() {
        return tamamlanmaTarihi;
    }

    public void setTamamlanmaTarihi(
            LocalDateTime tamamlanmaTarihi
    ) {
        this.tamamlanmaTarihi = tamamlanmaTarihi;
    }
}