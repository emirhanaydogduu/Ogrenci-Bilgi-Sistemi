package com.kampus.obs.mezuniyet;

import com.kampus.obs.common.OgrenciBulunamadiException;
import com.kampus.obs.mufredat.MufredatDersi;
import com.kampus.obs.mufredat.MufredatService;
import com.kampus.obs.notlar.DersNotCevabi;
import com.kampus.obs.notlar.NotKaydi;
import com.kampus.obs.notlar.NotRepository;
import com.kampus.obs.ogrenci.Ogrenci;
import com.kampus.obs.ogrenci.OgrenciRepository;
import com.kampus.obs.staj.StajBasvurusu;
import com.kampus.obs.staj.StajBasvurusuRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class MezuniyetDurumuService {

    private static final BigDecimal MINIMUM_GNO =
            new BigDecimal("2.00");

    private static final String TAMAMLANDI = "TAMAMLANDI";
    private static final String YAZ_STAJI_1 = "YAZ_STAJI_1";
    private static final String YAZ_STAJI_2 = "YAZ_STAJI_2";
    private static final String ISYERI_EGITIMI = "ISYERI_EGITIMI";

    private final OgrenciRepository ogrenciRepository;
    private final NotRepository notRepository;
    private final MufredatService mufredatService;
    private final StajBasvurusuRepository stajBasvurusuRepository;

    public MezuniyetDurumuService(
            OgrenciRepository ogrenciRepository,
            NotRepository notRepository,
            MufredatService mufredatService,
            StajBasvurusuRepository stajBasvurusuRepository
    ) {
        this.ogrenciRepository = ogrenciRepository;
        this.notRepository = notRepository;
        this.mufredatService = mufredatService;
        this.stajBasvurusuRepository = stajBasvurusuRepository;
    }

    /**
     * Mezuniyet ilerlemesi ayrı bir öğrenci kaydında tutulmaz.
     * Notlar, müfredat ve staj kayıtlarından her istekte yeniden hesaplanır.
     */
    @Transactional(readOnly = true)
    public MezuniyetDurumu mezuniyetDurumunuGetir(
            String ogrenciNo
    ) {
        Ogrenci ogrenci = ogrenciyiGetir(ogrenciNo);

        List<NotKaydi> notlar = notRepository
                .findByOgrenciNoOrderByDonemAdiAscDersKoduAsc(
                        ogrenci.getOgrenciNo()
                );

        List<MufredatDersi> mufredatDersleri =
                mufredatService.mufredatDersleriniBul(ogrenci);

        Map<String, NotKaydi> basariliDersler =
                basariliDersleriBul(notlar);

        int toplamAkts = 0;
        int tamamlananAkts = 0;
        int zorunluToplamAkts = 0;
        int zorunluTamamlananAkts = 0;
        int secmeliToplamAkts = 0;
        int secmeliTamamlananAkts = 0;

        for (MufredatDersi mufredatDersi : mufredatDersleri) {
            int akts = Math.max(mufredatDersi.getAkts(), 0);
            boolean zorunluMu = Boolean.TRUE.equals(
                    mufredatDersi.getZorunluMu()
            );

            toplamAkts += akts;

            if (zorunluMu) {
                zorunluToplamAkts += akts;
            } else {
                secmeliToplamAkts += akts;
            }

            String dersKodu = dersKodunuNormalizeEt(
                    mufredatDersi.getDersKodu()
            );

            if (!basariliDersler.containsKey(dersKodu)) {
                continue;
            }

            tamamlananAkts += akts;

            if (zorunluMu) {
                zorunluTamamlananAkts += akts;
            } else {
                secmeliTamamlananAkts += akts;
            }
        }

        BigDecimal mevcutGno = genelNotOrtalamasiHesapla(notlar);
        boolean zorunluStajTamamlandiMi =
                zorunluStajTamamlandiMi(
                        ogrenci.getOgrenciNo()
                );

        return new MezuniyetDurumu(
                ogrenci.getOgrenciNo(),
                toplamAkts,
                tamamlananAkts,
                zorunluToplamAkts,
                zorunluTamamlananAkts,
                secmeliToplamAkts,
                secmeliTamamlananAkts,
                mevcutGno,
                MINIMUM_GNO,
                zorunluStajTamamlandiMi
        );
    }

    private Map<String, NotKaydi> basariliDersleriBul(
            List<NotKaydi> notlar
    ) {
        Map<String, NotKaydi> basariliDersler =
                new LinkedHashMap<>();

        for (NotKaydi notKaydi : notlar) {
            if (notKaydi.getDersKodu() == null
                    || notKaydi.getDersKodu().isBlank()) {
                continue;
            }

            // Aktif dönem henüz tamamlanmadığı için mezuniyet AKTS'sine
            // dahil edilmez. Böylece müfredattaki "ALINIYOR" durumu ile
            // mezuniyet ilerlemesi birbiriyle çelişmez.
            if (notKaydi.isAktifDonem()) {
                continue;
            }

            DersNotCevabi dersNotu = new DersNotCevabi(notKaydi);
            if (!dersNotu.isGectiMi()) {
                continue;
            }

            String normalizeKod = dersKodunuNormalizeEt(
                    notKaydi.getDersKodu()
            );

            // Aynı ders tekrar alınmış olsa bile AKTS bir kez sayılır.
            basariliDersler.put(normalizeKod, notKaydi);
        }

        return basariliDersler;
    }

    private BigDecimal genelNotOrtalamasiHesapla(
            List<NotKaydi> notlar
    ) {
        int toplamKredi = 0;
        double toplamPuan = 0.0;

        for (NotKaydi notKaydi : notlar) {
            if (notKaydi.isAktifDonem()) {
                continue;
            }

            DersNotCevabi dersNotu = new DersNotCevabi(notKaydi);

            if ("-".equals(dersNotu.getHarfNotu())) {
                continue;
            }

            int kredi = Math.max(dersNotu.getKredi(), 0);
            toplamKredi += kredi;
            toplamPuan += dersNotu.getKatsayi() * kredi;
        }

        if (toplamKredi == 0) {
            return BigDecimal.ZERO.setScale(
                    2,
                    RoundingMode.HALF_UP
            );
        }

        return BigDecimal.valueOf(toplamPuan / toplamKredi)
                .setScale(2, RoundingMode.HALF_UP);
    }

    private boolean zorunluStajTamamlandiMi(String ogrenciNo) {
        Set<String> tamamlananStajTurleri = stajBasvurusuRepository
                .findByOgrenciNoAndDurum(ogrenciNo, TAMAMLANDI)
                .stream()
                .map(StajBasvurusu::getStajTuru)
                .filter(stajTuru ->
                        stajTuru != null && !stajTuru.isBlank()
                )
                .map(stajTuru ->
                        stajTuru.trim().toUpperCase(Locale.ROOT)
                )
                .collect(Collectors.toSet());

        boolean ikiYazStajiTamam =
                tamamlananStajTurleri.contains(YAZ_STAJI_1)
                        && tamamlananStajTurleri.contains(YAZ_STAJI_2);

        boolean isyeriEgitimiTamam =
                tamamlananStajTurleri.contains(ISYERI_EGITIMI);

        return ikiYazStajiTamam || isyeriEgitimiTamam;
    }

    private Ogrenci ogrenciyiGetir(String ogrenciNo) {
        if (ogrenciNo == null || ogrenciNo.isBlank()) {
            throw new IllegalArgumentException(
                    "Öğrenci numarası boş olamaz."
            );
        }

        String temizOgrenciNo = ogrenciNo.trim();

        return ogrenciRepository
                .findByOgrenciNo(temizOgrenciNo)
                .orElseThrow(() ->
                        new OgrenciBulunamadiException(
                                temizOgrenciNo
                        )
                );
    }

    private String dersKodunuNormalizeEt(String dersKodu) {
        return dersKodu.trim().toUpperCase(Locale.ROOT);
    }
}
