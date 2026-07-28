package com.kampus.obs.anket;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.kampus.obs.ders.Ders;
import jakarta.persistence.*;

@Entity
@Table(name = "anketler")
public class Anket {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "ders_id")
    private Ders ders;

    @Column(name = "hoca_adi", nullable = false)
    private String hocaAdi;

    @Column(nullable = false)
    private String donem;

    @Column(name = "aktif_mi", nullable = false)
    private Boolean aktifMi = true;

    public Anket() {
    }

    public Anket(Ders ders, String hocaAdi, String donem, Boolean aktifMi) {
        this.ders = ders;
        this.hocaAdi = hocaAdi;
        this.donem = donem;
        this.aktifMi = aktifMi;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    @JsonIgnore public Ders getDers() { return ders; }
    public void setDers(Ders ders) { this.ders = ders; }
    public String getDersKodu() { return ders == null ? null : ders.getKod(); }
    public String getDersAdi() { return ders == null ? null : ders.getAd(); }
    public String getHocaAdi() { return hocaAdi; }
    public void setHocaAdi(String hocaAdi) { this.hocaAdi = hocaAdi; }
    public String getDonem() { return donem; }
    public void setDonem(String donem) { this.donem = donem; }
    public Boolean getAktifMi() { return aktifMi; }
    public void setAktifMi(Boolean aktifMi) { this.aktifMi = aktifMi; }
}
