package com.kampus.obs.common;

import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * İlk kurulumda dersler tablosunu doldurmak için kullanılan başlangıç kataloğudur.
 * Uygulama çalışırken ders adı, kredi ve AKTS için gerçek kaynak PostgreSQL'deki dersler tablosudur.
 */
public final class DersKatalogu {

    public static final String BOLUM = "Bilgisayar Mühendisliği";
    public static final int MUFREDAT_YILI = 2023;

    private static final int VARSAYILAN_KREDI = 4;
    private static final int VARSAYILAN_AKTS = 6;

    private static final List<DersTanimi> DERSLER = List.of(
            ders(1, "CENG101", "Programlama Temelleri", true),
            ders(1, "CENG103", "Bilgisayar Mühendisliğine Giriş", true),
            ders(1, "MATH101", "Matematik I", true),
            ders(1, "PHYS101", "Fizik I", true),
            ders(1, "ENG101", "Akademik İngilizce I", true),

            ders(2, "CENG102", "Nesne Yönelimli Programlama", true),
            ders(2, "CENG104", "Veri Yapıları", true),
            ders(2, "MATH102", "Matematik II", true),
            ders(2, "PHYS102", "Fizik II", true),
            ders(2, "ENG102", "Akademik İngilizce II", true),

            ders(3, "CENG201", "Algoritma Analizi", true),
            ders(3, "CENG203", "Sayısal Tasarım", true),
            ders(3, "CENG205", "Bilgisayar Organizasyonu", true),
            ders(3, "MATH201", "Ayrık Matematik", true),
            ders(3, "STAT201", "Olasılık ve İstatistik", true),

            ders(4, "CENG202", "Mobil Programlama", true),
            ders(4, "CENG204", "Veritabanı Yönetimi", true),
            ders(4, "CENG206", "Bilgisayar Ağları", true),
            ders(4, "CENG208", "Web Programlama", true),
            ders(4, "MATH202", "Sayısal Yöntemler", true),

            ders(5, "CENG301", "İşletim Sistemleri", true),
            ders(5, "CENG303", "Mikroişlemciler", true),
            ders(5, "CENG305", "Yazılım Mühendisliği", true),
            ders(5, "CENG307", "Programlama Dilleri", true),
            ders(5, "CENG309", "Otomata Teorisi", true),

            ders(6, "ELEC301", "Yapay Zekaya Giriş", false),
            ders(6, "ELEC303", "Siber Güvenlik", false),
            ders(6, "ELEC305", "Bulut Bilişim", false),
            ders(6, "ELEC307", "Veri Madenciliği", false),
            ders(6, "ELEC309", "Görüntü İşleme", false),

            ders(7, "ELEC401", "Makine Öğrenmesi", false),
            ders(7, "ELEC403", "Dağıtık Sistemler", false),
            ders(7, "ELEC405", "Mobil Uygulama Geliştirme", false),
            ders(7, "ELEC407", "Nesnelerin İnterneti", false),
            ders(7, "ELEC409", "İnsan-Bilgisayar Etkileşimi", false),

            ders(8, "ELEC402", "Derin Öğrenme", false),
            ders(8, "ELEC404", "Büyük Veri Sistemleri", false),
            ders(8, "ELEC406", "Blokzincir Teknolojileri", false),
            ders(8, "ELEC408", "Bilgisayarlı Görü", false),
            ders(8, "ELEC410", "Bitirme Projesi", false)
    );

    private static final Map<String, DersTanimi> DERSLER_KODA_GORE =
            DERSLER.stream().collect(Collectors.toUnmodifiableMap(
                    ders -> normalizeEt(ders.dersKodu()),
                    Function.identity()
            ));

    private DersKatalogu() {
    }

    public static List<DersTanimi> tumDersler() {
        return DERSLER;
    }

    public static Optional<DersTanimi> dersBul(String dersKodu) {
        if (dersKodu == null || dersKodu.isBlank()) {
            return Optional.empty();
        }
        return Optional.ofNullable(
                DERSLER_KODA_GORE.get(normalizeEt(dersKodu))
        );
    }

    public static String normalizeEt(String dersKodu) {
        return dersKodu.trim().toUpperCase(Locale.ROOT);
    }

    public static String donemAdi(int yariyil) {
        String mevsim = yariyil % 2 == 1 ? "Güz" : "Bahar";
        return yariyil + ". Yarıyıl (" + mevsim + ")";
    }

    private static DersTanimi ders(
            int yariyil,
            String dersKodu,
            String dersAdi,
            boolean zorunluMu
    ) {
        return new DersTanimi(
                yariyil,
                dersKodu,
                dersAdi,
                VARSAYILAN_KREDI,
                VARSAYILAN_AKTS,
                zorunluMu,
                zorunluMu ? null : "Teknik Seçmeli"
        );
    }

    public record DersTanimi(
            int yariyil,
            String dersKodu,
            String dersAdi,
            int kredi,
            int akts,
            boolean zorunluMu,
            String secmeliGrup
    ) {
    }
}
