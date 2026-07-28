package com.kampus.obs.mufredat;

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
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(
        name = "mufredat_dersleri",
        uniqueConstraints = @UniqueConstraint(
                name = "uk_mufredat_bolum_yil_ders_id",
                columnNames = {"bolum", "mufredat_yili", "ders_id"}
        )
)
public class MufredatDersi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String bolum;

    @Column(name = "mufredat_yili", nullable = false)
    private Integer mufredatYili;

    @Column(nullable = false)
    private Integer yariyil;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "ders_id")
    private Ders ders;

    @Column(name = "zorunlu_mu", nullable = false)
    private Boolean zorunluMu;

    @Column(name = "secmeli_grup")
    private String secmeliGrup;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getBolum() { return bolum; }
    public void setBolum(String bolum) { this.bolum = bolum; }
    public Integer getMufredatYili() { return mufredatYili; }
    public void setMufredatYili(Integer mufredatYili) { this.mufredatYili = mufredatYili; }
    public Integer getYariyil() { return yariyil; }
    public void setYariyil(Integer yariyil) { this.yariyil = yariyil; }

    @JsonIgnore
    public Ders getDers() { return ders; }
    public void setDers(Ders ders) { this.ders = ders; }

    public String getDersKodu() { return ders == null ? null : ders.getKod(); }
    public String getDersAdi() { return ders == null ? null : ders.getAd(); }
    public Integer getKredi() { return ders == null ? 0 : ders.getKredi(); }
    public Integer getAkts() { return ders == null ? 0 : ders.getAkts(); }

    public Boolean getZorunluMu() { return zorunluMu; }
    public void setZorunluMu(Boolean zorunluMu) { this.zorunluMu = zorunluMu; }
    public String getSecmeliGrup() { return secmeliGrup; }
    public void setSecmeliGrup(String secmeliGrup) { this.secmeliGrup = secmeliGrup; }
}
