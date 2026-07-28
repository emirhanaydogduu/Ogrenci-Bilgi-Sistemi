package com.kampus.obs.devamsizlik;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.kampus.obs.ders.Ders;
import jakarta.persistence.*;

@Entity
@Table(
    name = "devamsizliklar",
    uniqueConstraints = @UniqueConstraint(
        name = "uk_devamsizlik_ogrenci_ders_id",
        columnNames = {"ogrenci_no", "ders_id"}
    ),
    indexes = @Index(name = "idx_devamsizlik_ogrenci_no", columnList = "ogrenci_no")
)
public class Devamsizlik {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "ogrenci_no", nullable = false, length = 30)
    private String ogrenciNo;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "ders_id")
    private Ders ders;

    @Column(name = "toplam_ders_saati", nullable = false)
    private Integer toplamDersSaati;

    @Column(name = "devamsiz_ders_saati", nullable = false)
    private Integer devamsizDersSaati;

    @Column(name = "devamsizlik_siniri", nullable = false)
    private Integer devamsizlikSiniri;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getOgrenciNo() { return ogrenciNo; }
    public void setOgrenciNo(String ogrenciNo) { this.ogrenciNo = ogrenciNo; }
    @JsonIgnore public Ders getDers() { return ders; }
    public void setDers(Ders ders) { this.ders = ders; }
    public String getDersKodu() { return ders == null ? null : ders.getKod(); }
    public String getDersAdi() { return ders == null ? null : ders.getAd(); }
    public Integer getToplamDersSaati() { return toplamDersSaati; }
    public void setToplamDersSaati(Integer toplamDersSaati) { this.toplamDersSaati = toplamDersSaati; }
    public Integer getDevamsizDersSaati() { return devamsizDersSaati; }
    public void setDevamsizDersSaati(Integer devamsizDersSaati) { this.devamsizDersSaati = devamsizDersSaati; }
    public Integer getDevamsizlikSiniri() { return devamsizlikSiniri; }
    public void setDevamsizlikSiniri(Integer devamsizlikSiniri) { this.devamsizlikSiniri = devamsizlikSiniri; }
}
