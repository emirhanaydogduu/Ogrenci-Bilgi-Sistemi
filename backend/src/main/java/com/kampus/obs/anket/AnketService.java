package com.kampus.obs.anket;

import com.kampus.obs.ogrenci.Ogrenci;
import com.kampus.obs.ogrenci.OgrenciRepository;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class AnketService {

    private final AnketRepository anketRepository;
    private final OgrenciAnketCevabiRepository cevapRepository;
    private final OgrenciRepository ogrenciRepository;

    public AnketService(
            AnketRepository anketRepository,
            OgrenciAnketCevabiRepository cevapRepository,
            OgrenciRepository ogrenciRepository
    ) {
        this.anketRepository = anketRepository;
        this.cevapRepository = cevapRepository;
        this.ogrenciRepository = ogrenciRepository;
    }

    /*
     * Aktif anketleri getirir.
     * Ogrencinin daha once tamamladigi anketlerde
     * tamamlandiMi degeri true olur.
     */
    public List<Map<String, Object>> ogrencininAnketleriniGetir(
            String ogrenciNo
    ) {
        ogrenciyiKontrolEt(ogrenciNo);

        List<Anket> aktifAnketler =
                anketRepository.findByAktifMiTrueOrderByIdAsc();

        List<OgrenciAnketCevabi> ogrencininCevaplari =
                cevapRepository.findByOgrenciNo(ogrenciNo);

        Set<Long> tamamlananAnketIdleri = new HashSet<>();

        for (OgrenciAnketCevabi cevap : ogrencininCevaplari) {
            tamamlananAnketIdleri.add(cevap.getAnketId());
        }

        return aktifAnketler
                .stream()
                .map(anket -> Map.<String, Object>of(
                        "id", anket.getId(),
                        "dersKodu", anket.getDersKodu(),
                        "dersAdi", anket.getDersAdi(),
                        "hocaAdi", anket.getHocaAdi(),
                        "donem", anket.getDonem(),
                        "tamamlandiMi",
                        tamamlananAnketIdleri.contains(
                                anket.getId()
                        )
                ))
                .toList();
    }

    /*
     * Ogrencinin anket cevabini kaydeder.
     */
    @Transactional
    public OgrenciAnketCevabi anketiTamamla(
            String ogrenciNo,
            Long anketId,
            Integer dersPuani,
            Integer hocaPuani,
            String gorus
    ) {
        ogrenciyiKontrolEt(ogrenciNo);

        Anket anket = anketiKontrolEt(anketId);

        if (!Boolean.TRUE.equals(anket.getAktifMi())) {
            throw new IllegalStateException(
                    "Bu anket artik aktif degil."
            );
        }

        puaniKontrolEt(
                dersPuani,
                "Ders puani"
        );

        puaniKontrolEt(
                hocaPuani,
                "Ogretim elemani puani"
        );

        boolean dahaOnceTamamlanmisMi =
                cevapRepository.existsByOgrenciNoAndAnketId(
                        ogrenciNo,
                        anketId
                );

        if (dahaOnceTamamlanmisMi) {
            throw new IllegalStateException(
                    "Bu anket daha once tamamlanmis."
            );
        }

        String temizlenmisGorus =
                gorusuTemizle(gorus);

        OgrenciAnketCevabi yeniCevap =
                new OgrenciAnketCevabi();

        yeniCevap.setOgrenciNo(ogrenciNo);
        yeniCevap.setAnketId(anketId);
        yeniCevap.setDersPuani(dersPuani);
        yeniCevap.setHocaPuani(hocaPuani);
        yeniCevap.setGorus(temizlenmisGorus);

        return cevapRepository.save(yeniCevap);
    }

    /*
     * Ogrencinin tamamladigi anket cevaplarini getirir.
     */
    public List<OgrenciAnketCevabi>
    ogrencininCevaplariniGetir(
            String ogrenciNo
    ) {
        ogrenciyiKontrolEt(ogrenciNo);

        return cevapRepository.findByOgrenciNo(
                ogrenciNo
        );
    }

    private void ogrenciyiKontrolEt(
            String ogrenciNo
    ) {
        if (ogrenciNo == null ||
                ogrenciNo.isBlank()) {
            throw new IllegalArgumentException(
                    "Ogrenci numarasi bos olamaz."
            );
        }

        ogrenciRepository
                .findByOgrenciNo(ogrenciNo.trim())
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Ogrenci bulunamadi: "
                                        + ogrenciNo
                        )
                );
    }

    private Anket anketiKontrolEt(
            Long anketId
    ) {
        if (anketId == null || anketId <= 0) {
            throw new IllegalArgumentException(
                    "Gecerli bir anket ID girilmelidir."
            );
        }

        return anketRepository
                .findById(anketId)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Anket bulunamadi. Anket ID: "
                                        + anketId
                        )
                );
    }

    private void puaniKontrolEt(
            Integer puan,
            String alanAdi
    ) {
        if (puan == null ||
                puan < 1 ||
                puan > 5) {
            throw new IllegalArgumentException(
                    alanAdi
                            + " 1 ile 5 arasinda olmalidir."
            );
        }
    }

    private String gorusuTemizle(
            String gorus
    ) {
        if (gorus == null ||
                gorus.isBlank()) {
            return null;
        }

        String temizlenmisGorus =
                gorus.trim();

        if (temizlenmisGorus.length() > 1000) {
            throw new IllegalArgumentException(
                    "Gorus en fazla 1000 karakter olabilir."
            );
        }

        return temizlenmisGorus;
    }
}