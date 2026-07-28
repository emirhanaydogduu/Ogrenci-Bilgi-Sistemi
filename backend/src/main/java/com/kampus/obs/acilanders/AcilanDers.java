package com.kampus.obs.acilanders;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.kampus.obs.ders.Ders;
import jakarta.persistence.*;

@Entity
@Table(name = "acilan_dersler")
public class AcilanDers {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String donem;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "ders_id")
    private Ders ders;

    @Column(name = "zorunlu_mu", nullable = false)
    private Boolean zorunluMu;

    @Column(name = "ogretim_elemani", nullable = false)
    private String ogretimElemani;

    @Column(nullable = false)
    private Integer kontenjan;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getDonem() { return donem; }
    public void setDonem(String donem) { this.donem = donem; }
    @JsonIgnore public Ders getDers() { return ders; }
    public void setDers(Ders ders) { this.ders = ders; }
    public String getDersKodu() { return ders == null ? null : ders.getKod(); }
    public String getDersAdi() { return ders == null ? null : ders.getAd(); }
    public Integer getAkts() { return ders == null ? 0 : ders.getAkts(); }
    public Boolean getZorunluMu() { return zorunluMu; }
    public void setZorunluMu(Boolean zorunluMu) { this.zorunluMu = zorunluMu; }
    public String getOgretimElemani() { return ogretimElemani; }
    public void setOgretimElemani(String ogretimElemani) { this.ogretimElemani = ogretimElemani; }
    public Integer getKontenjan() { return kontenjan; }
    public void setKontenjan(Integer kontenjan) { this.kontenjan = kontenjan; }
}
