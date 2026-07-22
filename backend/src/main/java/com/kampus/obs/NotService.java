package com.kampus.obs;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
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
        yeniNot.setId(null);
        yeniNot.setOgrenciNo(ogrenciNo);
        return notRepository.save(yeniNot);
    }
}
