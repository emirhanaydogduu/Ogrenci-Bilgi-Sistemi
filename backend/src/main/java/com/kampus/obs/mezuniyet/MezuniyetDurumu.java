package com.kampus.obs.mezuniyet;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;

/**
 * Veritabanında ayrı bir mezuniyet kaydı tutmaz.
 * Bu sınıf, öğrencinin notları, ders bilgileri ve staj kayıtlarından
 * her GET isteğinde hesaplanan API cevabıdır.
 */
public class MezuniyetDurumu {

    private final String ogrenciNo;
    private final int toplamAkts;
    private final int tamamlananAkts;
    private final int kalanAkts;
    private final int zorunluToplamAkts;
    private final int zorunluTamamlananAkts;
    private final int secmeliToplamAkts;
    private final int secmeliTamamlananAkts;
    private final BigDecimal mevcutGno;
    private final BigDecimal minimumGno;
    private final boolean zorunluStajTamamlandiMi;
    private final int tahminiKalanYariyil;
    private final double ilerlemeOrani;
    private final boolean mezuniyeteUygunMu;
    private final LocalDateTime guncellemeTarihi;

    public MezuniyetDurumu(
            String ogrenciNo,
            int toplamAkts,
            int tamamlananAkts,
            int zorunluToplamAkts,
            int zorunluTamamlananAkts,
            int secmeliToplamAkts,
            int secmeliTamamlananAkts,
            BigDecimal mevcutGno,
            BigDecimal minimumGno,
            boolean zorunluStajTamamlandiMi
    ) {
        this.ogrenciNo = ogrenciNo;
        this.toplamAkts = Math.max(toplamAkts, 0);
        this.tamamlananAkts = sinirla(
                tamamlananAkts,
                0,
                this.toplamAkts
        );
        this.kalanAkts = Math.max(
                this.toplamAkts - this.tamamlananAkts,
                0
        );

        this.zorunluToplamAkts = Math.max(zorunluToplamAkts, 0);
        this.zorunluTamamlananAkts = sinirla(
                zorunluTamamlananAkts,
                0,
                this.zorunluToplamAkts
        );

        this.secmeliToplamAkts = Math.max(secmeliToplamAkts, 0);
        this.secmeliTamamlananAkts = sinirla(
                secmeliTamamlananAkts,
                0,
                this.secmeliToplamAkts
        );

        this.mevcutGno = olceklendir(mevcutGno);
        this.minimumGno = olceklendir(minimumGno);
        this.zorunluStajTamamlandiMi = zorunluStajTamamlandiMi;
        this.tahminiKalanYariyil = (int) Math.ceil(this.kalanAkts / 30.0);
        this.ilerlemeOrani = this.toplamAkts == 0
                ? 0.0
                : (double) this.tamamlananAkts / this.toplamAkts;
        this.mezuniyeteUygunMu =
                this.tamamlananAkts >= this.toplamAkts
                        && this.mevcutGno.compareTo(this.minimumGno) >= 0
                        && this.zorunluStajTamamlandiMi;
        this.guncellemeTarihi = LocalDateTime.now();
    }

    private static int sinirla(int deger, int minimum, int maksimum) {
        return Math.min(Math.max(deger, minimum), maksimum);
    }

    private static BigDecimal olceklendir(BigDecimal deger) {
        BigDecimal guvenliDeger = deger == null
                ? BigDecimal.ZERO
                : deger;

        return guvenliDeger.setScale(2, RoundingMode.HALF_UP);
    }

    public String getOgrenciNo() {
        return ogrenciNo;
    }

    public int getToplamAkts() {
        return toplamAkts;
    }

    public int getTamamlananAkts() {
        return tamamlananAkts;
    }

    public int getKalanAkts() {
        return kalanAkts;
    }

    public int getZorunluToplamAkts() {
        return zorunluToplamAkts;
    }

    public int getZorunluTamamlananAkts() {
        return zorunluTamamlananAkts;
    }

    public int getSecmeliToplamAkts() {
        return secmeliToplamAkts;
    }

    public int getSecmeliTamamlananAkts() {
        return secmeliTamamlananAkts;
    }

    public BigDecimal getMevcutGno() {
        return mevcutGno;
    }

    public BigDecimal getMinimumGno() {
        return minimumGno;
    }

    public boolean isZorunluStajTamamlandiMi() {
        return zorunluStajTamamlandiMi;
    }

    public int getTahminiKalanYariyil() {
        return tahminiKalanYariyil;
    }

    public double getIlerlemeOrani() {
        return ilerlemeOrani;
    }

    public boolean isMezuniyeteUygunMu() {
        return mezuniyeteUygunMu;
    }

    public LocalDateTime getGuncellemeTarihi() {
        return guncellemeTarihi;
    }
}
