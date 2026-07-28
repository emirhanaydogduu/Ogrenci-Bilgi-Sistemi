package com.kampus.obs.takvim;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "akademik_takvim")
public class AkademikTakvim {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private LocalDate tarih;

    @Column(nullable = false)
    private String olay;

    @Column(nullable = false)
    private String tip;

    public AkademikTakvim() {
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public LocalDate getTarih() {
        return tarih;
    }

    public void setTarih(LocalDate tarih) {
        this.tarih = tarih;
    }

    public String getOlay() {
        return olay;
    }

    public void setOlay(String olay) {
        this.olay = olay;
    }

    public String getTip() {
        return tip;
    }

    public void setTip(String tip) {
        this.tip = tip;
    }
}