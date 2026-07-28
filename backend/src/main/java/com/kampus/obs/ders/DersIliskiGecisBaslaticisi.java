package com.kampus.obs.ders;

import java.util.List;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Eski şemadaki ders_kodu/ders_adi/kredi/akts tekrarlarını ders_id ilişkisine
 * taşır. Geçiş tamamlandıktan sonra eski tekrar sütunlarını kaldırır.
 */
@Component
@Order(1)
public class DersIliskiGecisBaslaticisi implements ApplicationRunner {

    private static final List<TabloTanimi> TABLOLAR = List.of(
            new TabloTanimi("notlar", List.of("ders_kodu", "ders_adi", "kredi")),
            new TabloTanimi("mufredat_dersleri", List.of("ders_kodu", "ders_adi", "kredi", "akts")),
            new TabloTanimi("sinavlar", List.of("ders_kodu", "ders_adi")),
            new TabloTanimi("devamsizliklar", List.of("ders_kodu", "ders_adi")),
            new TabloTanimi("ders_programi", List.of("ders_kodu", "ders_adi")),
            new TabloTanimi("acilan_dersler", List.of("ders_kodu", "ders_adi", "akts")),
            new TabloTanimi("anketler", List.of("ders_kodu", "ders_adi"))
    );

    private final JdbcTemplate jdbcTemplate;

    public DersIliskiGecisBaslaticisi(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        for (TabloTanimi tablo : TABLOLAR) {
            if (!tabloVarMi(tablo.ad())) {
                continue;
            }

            legacyYedegiOlustur(tablo.ad());
            eskiDersleriDerslerTablosunaTasi(tablo.ad());
            dersIliskisiniDoldur(tablo.ad());
            baglanamayanKayitlariKontrolEt(tablo.ad());
            eskiSutunlariKaldir(tablo);
            iliskiyiGuclendir(tablo.ad());
        }

        ozelKisitlariOlustur();
    }


    private void legacyYedegiOlustur(String tablo) {
        if (!sutunVarMi(tablo, "ders_kodu")) {
            return;
        }

        String yedekTablo = tablo + "_ders_legacy_yedek";
        if (!tabloVarMi(yedekTablo)) {
            jdbcTemplate.execute(
                    "CREATE TABLE " + yedekTablo + " AS TABLE " + tablo
            );
        }
    }

    private void eskiDersleriDerslerTablosunaTasi(String tablo) {
        if (!sutunVarMi(tablo, "ders_kodu")) {
            return;
        }

        String adIfadesi = sutunVarMi(tablo, "ders_adi")
                ? "COALESCE(NULLIF(TRIM(t.ders_adi), ''), UPPER(TRIM(t.ders_kodu)))"
                : "UPPER(TRIM(t.ders_kodu))";

        String krediIfadesi = sutunVarMi(tablo, "kredi")
                ? "GREATEST(COALESCE(t.kredi, 4), 0)"
                : "4";

        String aktsIfadesi = sutunVarMi(tablo, "akts")
                ? "GREATEST(COALESCE(t.akts, 6), 0)"
                : "6";

        String sql = """
                INSERT INTO dersler (kod, ad, kredi, akts)
                SELECT DISTINCT
                    UPPER(TRIM(t.ders_kodu)),
                    %s,
                    %s,
                    %s
                FROM %s t
                WHERE t.ders_kodu IS NOT NULL
                  AND TRIM(t.ders_kodu) <> ''
                ON CONFLICT (kod) DO NOTHING
                """.formatted(adIfadesi, krediIfadesi, aktsIfadesi, tablo);

        jdbcTemplate.update(sql);
    }

    private void dersIliskisiniDoldur(String tablo) {
        if (!sutunVarMi(tablo, "ders_id") || !sutunVarMi(tablo, "ders_kodu")) {
            return;
        }

        jdbcTemplate.update("""
                UPDATE %s t
                   SET ders_id = d.id
                  FROM dersler d
                 WHERE t.ders_id IS NULL
                   AND t.ders_kodu IS NOT NULL
                   AND UPPER(TRIM(t.ders_kodu)) = UPPER(TRIM(d.kod))
                """.formatted(tablo));
    }

    private void baglanamayanKayitlariKontrolEt(String tablo) {
        if (!sutunVarMi(tablo, "ders_id")) {
            return;
        }

        Long sayi = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM " + tablo + " WHERE ders_id IS NULL",
                Long.class
        );

        if (sayi != null && sayi > 0) {
            throw new IllegalStateException(
                    tablo + " tablosunda derse bağlanamayan " + sayi
                            + " kayıt var. Eski ders_kodu değerlerini kontrol et."
            );
        }
    }

    private void eskiSutunlariKaldir(TabloTanimi tablo) {
        for (String sutun : tablo.kaldirilacakSutunlar()) {
            if (sutunVarMi(tablo.ad(), sutun)) {
                jdbcTemplate.execute(
                        "ALTER TABLE " + tablo.ad()
                                + " DROP COLUMN IF EXISTS " + sutun + " CASCADE"
                );
            }
        }
    }

    private void iliskiyiGuclendir(String tablo) {
        if (!sutunVarMi(tablo, "ders_id")) {
            return;
        }

        jdbcTemplate.execute(
                "ALTER TABLE " + tablo + " ALTER COLUMN ders_id SET NOT NULL"
        );

        String kisitAdi = "fk_" + tablo + "_ders";
        jdbcTemplate.execute("""
                DO $$
                BEGIN
                    IF NOT EXISTS (
                        SELECT 1
                          FROM pg_constraint c
                          JOIN pg_class t ON t.oid = c.conrelid
                          JOIN pg_namespace n ON n.oid = t.relnamespace
                          JOIN pg_attribute a
                            ON a.attrelid = t.oid
                           AND a.attnum = ANY(c.conkey)
                         WHERE c.contype = 'f'
                           AND n.nspname = 'public'
                           AND t.relname = '%s'
                           AND a.attname = 'ders_id'
                    ) THEN
                        ALTER TABLE %s
                        ADD CONSTRAINT %s
                        FOREIGN KEY (ders_id) REFERENCES dersler(id);
                    END IF;
                END $$
                """.formatted(tablo, tablo, kisitAdi));

        jdbcTemplate.execute(
                "CREATE INDEX IF NOT EXISTS idx_" + tablo + "_ders_id ON "
                        + tablo + " (ders_id)"
        );
    }

    private void ozelKisitlariOlustur() {
        benzersizKisitEkle(
                "mufredat_dersleri",
                "uk_mufredat_bolum_yil_ders_id",
                "bolum, mufredat_yili, ders_id"
        );
        benzersizKisitEkle(
                "devamsizliklar",
                "uk_devamsizlik_ogrenci_ders_id",
                "ogrenci_no, ders_id"
        );
    }

    private void benzersizKisitEkle(
            String tablo,
            String kisitAdi,
            String sutunlar
    ) {
        if (!tabloVarMi(tablo)) {
            return;
        }

        jdbcTemplate.execute("""
                DO $$
                BEGIN
                    IF NOT EXISTS (
                        SELECT 1
                        FROM pg_constraint
                        WHERE conname = '%s'
                    ) THEN
                        ALTER TABLE %s
                        ADD CONSTRAINT %s UNIQUE (%s);
                    END IF;
                END $$
                """.formatted(kisitAdi, tablo, kisitAdi, sutunlar));
    }

    private boolean tabloVarMi(String tablo) {
        Boolean sonuc = jdbcTemplate.queryForObject("""
                SELECT EXISTS (
                    SELECT 1
                    FROM information_schema.tables
                    WHERE table_schema = 'public'
                      AND table_name = ?
                )
                """, Boolean.class, tablo);
        return Boolean.TRUE.equals(sonuc);
    }

    private boolean sutunVarMi(String tablo, String sutun) {
        Boolean sonuc = jdbcTemplate.queryForObject("""
                SELECT EXISTS (
                    SELECT 1
                    FROM information_schema.columns
                    WHERE table_schema = 'public'
                      AND table_name = ?
                      AND column_name = ?
                )
                """, Boolean.class, tablo, sutun);
        return Boolean.TRUE.equals(sonuc);
    }

    private record TabloTanimi(
            String ad,
            List<String> kaldirilacakSutunlar
    ) {
    }
}
