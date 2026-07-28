package com.kampus.obs.notlar;

import com.kampus.obs.common.DersKatalogu;
import com.kampus.obs.ogrenci.OgrenciProfilCevabi;
import com.kampus.obs.ogrenci.OgrenciService;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class NotService {
    private final NotRepository notRepository;
    private final OgrenciService ogrenciService;

    public NotService(NotRepository notRepository, OgrenciService ogrenciService) {
        this.notRepository = notRepository;
        this.ogrenciService = ogrenciService;
    }

    @Transactional(readOnly = true)
    public NotlarCevabi notlariGetir(String ogrenciNo) {
        OgrenciProfilCevabi profil = ogrenciService.profilGetir(ogrenciNo);
        List<NotKaydi> kayitlar = notRepository
            .findByOgrenciNoOrderByDonemAdiAscDersKoduAsc(ogrenciNo);

        Map<String, List<NotKaydi>> donemGruplari = new LinkedHashMap<>();
        for (NotKaydi kayit : kayitlar) {
            donemGruplari
                .computeIfAbsent(kayit.getDonemAdi(), anahtar -> new ArrayList<>())
                .add(kayit);
        }

        List<DonemNotCevabi> donemler = donemGruplari.entrySet().stream()
            .map(entry -> {
                List<NotKaydi> donemKayitlari = entry.getValue();
                boolean aktifMi = donemKayitlari.stream().anyMatch(NotKaydi::isAktifDonem);
                List<DersNotCevabi> dersler = donemKayitlari.stream()
                    .map(DersNotCevabi::new)
                    .toList();
                return new DonemNotCevabi(entry.getKey(), aktifMi, dersler);
            })
            .toList();

        return new NotlarCevabi(profil, donemler);
    }

    @Transactional
    public NotKaydi notEkle(String ogrenciNo, NotKaydi yeniNot) {
        ogrenciService.profilGetir(ogrenciNo);

        if (yeniNot == null) {
            throw new IllegalArgumentException("Not bilgisi boş olamaz.");
        }

        String dersKodu = yeniNot.getDersKodu();
        DersKatalogu.DersTanimi dersTanimi = DersKatalogu
            .dersBul(dersKodu)
            .orElseThrow(() -> new IllegalArgumentException(
                "Müfredatta bulunmayan ders kodu: " + dersKodu
            ));

        notAraliginiKontrolEt(yeniNot.getVize(), "Vize");
        notAraliginiKontrolEt(yeniNot.getFinalNotu(), "Final");

        if (yeniNot.getDonemAdi() == null
                || yeniNot.getDonemAdi().isBlank()) {
            yeniNot.setDonemAdi(
                DersKatalogu.donemAdi(dersTanimi.yariyil())
            );
        }

        yeniNot.setId(null);
        yeniNot.setOgrenciNo(ogrenciNo.trim());
        yeniNot.setDersKodu(dersTanimi.dersKodu());
        yeniNot.setDersAdi(dersTanimi.dersAdi());
        yeniNot.setKredi(dersTanimi.kredi());

        if (yeniNot.getHarfKesen() != null
                && !yeniNot.getHarfKesen().isBlank()) {
            yeniNot.setHarfKesen(
                yeniNot.getHarfKesen().trim().toUpperCase(Locale.ROOT)
            );
        }

        return notRepository.save(yeniNot);
    }

    private void notAraliginiKontrolEt(double not, String alanAdi) {
        if (not < 0 || not > 100) {
            throw new IllegalArgumentException(
                alanAdi + " notu 0 ile 100 arasında olmalıdır."
            );
        }
    }
}
