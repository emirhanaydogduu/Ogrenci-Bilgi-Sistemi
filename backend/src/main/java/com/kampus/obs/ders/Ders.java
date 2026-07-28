package com.kampus.obs.ders;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import java.util.Locale;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
        name = "dersler",
        uniqueConstraints = @UniqueConstraint(
                name = "uk_dersler_kod",
                columnNames = "kod"
        )
)
public class Ders {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 30)
    private String kod;

    @Column(nullable = false, length = 150)
    private String ad;

    @Column(nullable = false)
    private Integer kredi;

    @Column(nullable = false)
    private Integer akts;

    public Ders() {
    }

    public Ders(String kod, String ad, Integer kredi, Integer akts) {
        this.kod = kod;
        this.ad = ad;
        this.kredi = kredi;
        this.akts = akts;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getKod() {
        return kod;
    }

    public void setKod(String kod) {
        this.kod = kod;
    }

    public String getAd() {
        return ad;
    }

    public void setAd(String ad) {
        this.ad = ad;
    }

    public Integer getKredi() {
        return kredi;
    }

    public void setKredi(Integer kredi) {
        this.kredi = kredi;
    }

    public Integer getAkts() {
        return akts;
    }

    public void setAkts(Integer akts) {
        this.akts = akts;
    }

    @PrePersist
    @PreUpdate
    private void normalizeEt() {
        if (kod == null || kod.isBlank()) {
            throw new IllegalArgumentException("Ders kodu boş olamaz.");
        }
        if (ad == null || ad.isBlank()) {
            throw new IllegalArgumentException("Ders adı boş olamaz.");
        }

        kod = kod.trim().toUpperCase(Locale.ROOT);
        ad = ad.trim();
        kredi = kredi == null ? 0 : Math.max(kredi, 0);
        akts = akts == null ? 0 : Math.max(akts, 0);
    }
}
