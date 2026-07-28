package com.kampus.obs.notlar;

import com.kampus.obs.ogrenci.OgrenciProfilCevabi;
import java.util.List;

public class NotlarCevabi {
    private final OgrenciOzet ogrenci;
    private final List<DonemNotCevabi> donemler;
    private final double genelNotOrtalamasi;
    private final int toplamKredi;

    public NotlarCevabi(OgrenciProfilCevabi profil, List<DonemNotCevabi> donemler) {
        this.ogrenci = new OgrenciOzet(profil.getAdSoyad(), profil.getOgrenciNo());
        this.donemler = donemler;
        // Genel ortalama ve tamamlanan kredi yalnızca kapanmış dönemlerden
        // hesaplanır. Aktif dönem, transkriptte görünür fakat AGNO'ya dönem
        // tamamlanmadan eklenmez.
        this.toplamKredi = donemler.stream()
            .filter(donem -> !donem.isAktifMi())
            .mapToInt(DonemNotCevabi::getToplamKredi)
            .sum();
        double toplamPuan = donemler.stream()
            .filter(donem -> !donem.isAktifMi())
            .flatMap(d -> d.getDersler().stream())
            .filter(d -> !d.getHarfNotu().equals("-"))
            .mapToDouble(d -> d.getKatsayi() * d.getKredi())
            .sum();
        this.genelNotOrtalamasi = toplamKredi == 0 ? 0.0 : toplamPuan / toplamKredi;
    }

    public OgrenciOzet getOgrenci() { return ogrenci; }
    public List<DonemNotCevabi> getDonemler() { return donemler; }
    public double getGenelNotOrtalamasi() { return genelNotOrtalamasi; }
    public int getToplamKredi() { return toplamKredi; }

    public static class OgrenciOzet {
        private final String ad;
        private final String no;

        public OgrenciOzet(String ad, String no) {
            this.ad = ad;
            this.no = no;
        }

        public String getAd() { return ad; }
        public String getNo() { return no; }
    }
}
