package com.kampus.obs.belge;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

@Entity
@Table(name = "belge_talepleri")
public class BelgeTalebi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(
            name = "ogrenci_no",
            nullable = false
    )
    private String ogrenciNo;

    @Column(
            name = "belge_turu",
            nullable = false
    )
    private String belgeTuru;

    @Column(
            nullable = false
    )
    private String durum = "BEKLIYOR";

    @Column(
            name = "talep_tarihi",
            nullable = false
    )
    private LocalDateTime talepTarihi;

    @Column(
            name = "hazirlanma_tarihi"
    )
    private LocalDateTime hazirlanmaTarihi;

    @Column(
            length = 500
    )
    private String aciklama;

    public BelgeTalebi() {
    }

    public BelgeTalebi(
            String ogrenciNo,
            String belgeTuru,
            String durum,
            String aciklama
    ) {
        this.ogrenciNo = ogrenciNo;
        this.belgeTuru = belgeTuru;
        this.durum = durum;
        this.aciklama = aciklama;
    }

    @PrePersist
    public void kaydetmedenOnce() {
        if (talepTarihi == null) {
            talepTarihi = LocalDateTime.now();
        }

        if (durum == null || durum.isBlank()) {
            durum = "BEKLIYOR";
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

    public String getBelgeTuru() {
        return belgeTuru;
    }

    public void setBelgeTuru(String belgeTuru) {
        this.belgeTuru = belgeTuru;
    }

    public String getDurum() {
        return durum;
    }

    public void setDurum(String durum) {
        this.durum = durum;
    }

    public LocalDateTime getTalepTarihi() {
        return talepTarihi;
    }

    public void setTalepTarihi(
            LocalDateTime talepTarihi
    ) {
        this.talepTarihi = talepTarihi;
    }

    public LocalDateTime getHazirlanmaTarihi() {
        return hazirlanmaTarihi;
    }

    public void setHazirlanmaTarihi(
            LocalDateTime hazirlanmaTarihi
    ) {
        this.hazirlanmaTarihi = hazirlanmaTarihi;
    }

    public String getAciklama() {
        return aciklama;
    }

    public void setAciklama(String aciklama) {
        this.aciklama = aciklama;
    }
}