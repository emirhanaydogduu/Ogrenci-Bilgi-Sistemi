package com.kampus.obs.mufredat;

import com.kampus.obs.common.OgrenciBulunamadiException;
import com.kampus.obs.notlar.DersNotCevabi;
import com.kampus.obs.notlar.NotKaydi;
import com.kampus.obs.notlar.NotRepository;
import com.kampus.obs.ogrenci.Ogrenci;
import com.kampus.obs.ogrenci.OgrenciRepository;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class MufredatService {

    private static final String VARSAYILAN_BOLUM =
            "Bilgisayar Mühendisliği";

    private static final String BASARILI = "BASARILI";
    private static final String BASARISIZ = "BASARISIZ";
    private static final String ALINIYOR = "ALINIYOR";
    private static final String ALINMADI = "ALINMADI";

    private final OgrenciRepository ogrenciRepository;
    private final NotRepository notRepository;
    private final MufredatDersiRepository mufredatDersiRepository;

    public MufredatService(
            OgrenciRepository ogrenciRepository,
            NotRepository notRepository,
            MufredatDersiRepository mufredatDersiRepository
    ) {
        this.ogrenciRepository = ogrenciRepository;
        this.notRepository = notRepository;
        this.mufredatDersiRepository = mufredatDersiRepository;
    }

    @Transactional(readOnly = true)
    public MufredatCevabi mufredatDurumunuGetir(
            String ogrenciNo
    ) {
        Ogrenci ogrenci = ogrenciyiGetir(ogrenciNo);
        List<MufredatDersi> mufredatDersleri =
                mufredatDersleriniBul(ogrenci);

        List<NotKaydi> notlar = notRepository
                .findByOgrenciNoOrderByDonemAdiAscDersKoduAsc(
                        ogrenci.getOgrenciNo()
                );

        Map<String, List<NotKaydi>> notlarDersKodunaGore =
                notlariGrupla(notlar);

        List<MufredatDersDurumuCevabi> dersDurumlari =
                new ArrayList<>();

        for (MufredatDersi mufredatDersi : mufredatDersleri) {
            List<NotKaydi> dersNotlari = notlarDersKodunaGore
                    .getOrDefault(
                            dersKodunuNormalizeEt(
                                    mufredatDersi.getDersKodu()
                            ),
                            List.of()
                    );

            DersDurumuSonucu sonuc = dersDurumunuBelirle(
                    dersNotlari
            );

            dersDurumlari.add(
                    new MufredatDersDurumuCevabi(
                            mufredatDersi,
                            sonuc.durum(),
                            sonuc.notKaydi()
                    )
            );
        }

        MufredatDersi ilkDers = mufredatDersleri.get(0);

        return new MufredatCevabi(
                ogrenci.getOgrenciNo(),
                ilkDers.getBolum(),
                ilkDers.getMufredatYili(),
                dersDurumlari
        );
    }

    /**
     * Mezuniyet servisi de aynı müfredat seçimini kullansın diye
     * bölüm ve kayıt yılına uygun dersleri tek noktadan döndürür.
     */
    @Transactional(readOnly = true)
    public List<MufredatDersi> mufredatDersleriniBul(
            Ogrenci ogrenci
    ) {
        String bolum = temizBolum(ogrenci.getBolum());
        Integer kayitYili = ogrenci.getKayitYili();

        if (kayitYili != null) {
            List<MufredatDersi> kayitYiliMufredati =
                    mufredatDersiRepository
                            .findByBolumIgnoreCaseAndMufredatYiliOrderByYariyilAscDersKoduAsc(
                                    bolum,
                                    kayitYili
                            );

            if (!kayitYiliMufredati.isEmpty()) {
                return kayitYiliMufredati;
            }
        }

        Optional<MufredatDersi> bolumunEnYeniDersi =
                mufredatDersiRepository
                        .findFirstByBolumIgnoreCaseOrderByMufredatYiliDesc(
                                bolum
                        );

        if (bolumunEnYeniDersi.isPresent()) {
            MufredatDersi bulunan = bolumunEnYeniDersi.get();
            return mufredatDersiRepository
                    .findByBolumIgnoreCaseAndMufredatYiliOrderByYariyilAscDersKoduAsc(
                            bulunan.getBolum(),
                            bulunan.getMufredatYili()
                    );
        }

        Optional<MufredatDersi> sistemdekiEnYeniDers =
                mufredatDersiRepository
                        .findFirstByOrderByMufredatYiliDesc();

        if (sistemdekiEnYeniDers.isPresent()) {
            MufredatDersi bulunan = sistemdekiEnYeniDers.get();
            return mufredatDersiRepository
                    .findByBolumIgnoreCaseAndMufredatYiliOrderByYariyilAscDersKoduAsc(
                            bulunan.getBolum(),
                            bulunan.getMufredatYili()
                    );
        }

        throw new IllegalStateException(
                "Sistemde tanımlı müfredat bulunamadı."
        );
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

    private Map<String, List<NotKaydi>> notlariGrupla(
            List<NotKaydi> notlar
    ) {
        Map<String, List<NotKaydi>> sonuc =
                new LinkedHashMap<>();

        for (NotKaydi notKaydi : notlar) {
            if (notKaydi.getDersKodu() == null
                    || notKaydi.getDersKodu().isBlank()) {
                continue;
            }

            String kod = dersKodunuNormalizeEt(
                    notKaydi.getDersKodu()
            );

            sonuc.computeIfAbsent(
                    kod,
                    anahtar -> new ArrayList<>()
            ).add(notKaydi);
        }

        return sonuc;
    }

    private DersDurumuSonucu dersDurumunuBelirle(
            List<NotKaydi> dersNotlari
    ) {
        if (dersNotlari.isEmpty()) {
            return new DersDurumuSonucu(ALINMADI, null);
        }

        // Aktif dönemdeki dersler, not girilmiş olsa bile dönem kapanana
        // kadar "alınıyor" olarak görünmelidir.
        Optional<NotKaydi> devamEdenKayit = dersNotlari.stream()
                .filter(this::devamEdiyorMu)
                .max(Comparator.comparingLong(this::guvenliId));

        if (devamEdenKayit.isPresent()) {
            return new DersDurumuSonucu(
                    ALINIYOR,
                    devamEdenKayit.get()
            );
        }

        Optional<NotKaydi> basariliKayit = dersNotlari.stream()
                .filter(this::basariliMi)
                .max(Comparator.comparingLong(this::guvenliId));

        if (basariliKayit.isPresent()) {
            return new DersDurumuSonucu(
                    BASARILI,
                    basariliKayit.get()
            );
        }

        NotKaydi sonKayit = dersNotlari.stream()
                .max(Comparator.comparingLong(this::guvenliId))
                .orElseThrow();

        return new DersDurumuSonucu(
                BASARISIZ,
                sonKayit
        );
    }

    private boolean basariliMi(NotKaydi notKaydi) {
        return new DersNotCevabi(notKaydi).isGectiMi();
    }

    private boolean devamEdiyorMu(NotKaydi notKaydi) {
        DersNotCevabi dersNotu = new DersNotCevabi(notKaydi);
        return notKaydi.isAktifDonem()
                || "-".equals(dersNotu.getHarfNotu());
    }

    private long guvenliId(NotKaydi notKaydi) {
        return notKaydi.getId() == null
                ? 0L
                : notKaydi.getId();
    }

    private String temizBolum(String bolum) {
        if (bolum == null || bolum.isBlank()) {
            return VARSAYILAN_BOLUM;
        }

        return bolum.trim();
    }

    private String dersKodunuNormalizeEt(String dersKodu) {
        return dersKodu.trim().toUpperCase(Locale.ROOT);
    }

    private record DersDurumuSonucu(
            String durum,
            NotKaydi notKaydi
    ) {
    }
}
