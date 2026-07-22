package com.kampus.obs;

import java.util.*;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/ogrenciler")
@CrossOrigin(origins = "*")
public class OgrenciController {

    private final NotRepository notRepository;
    private final OgrenciService ogrenciService;

    public OgrenciController(
        NotRepository notRepository,
        OgrenciService ogrenciService
    ) {
        this.notRepository = notRepository;
        this.ogrenciService = ogrenciService;
    }

    @GetMapping("/{ogrenciNo}/profil")
    public OgrenciProfilCevabi profilGetir(
        @PathVariable String ogrenciNo
    ) {
        return ogrenciService.profilGetir(ogrenciNo);
    }

    @GetMapping("/{ogrenciNo}/notlar")
    public Map<String, Object> notlariGetir(
        @PathVariable String ogrenciNo
    ) {
        OgrenciProfilCevabi profil = ogrenciService.profilGetir(ogrenciNo);
        List<NotKaydi> notlar = notRepository.findByOgrenciNo(ogrenciNo);

        Map<String, Object> response = new LinkedHashMap<>();
        response.put("ogrenci", Map.of(
            "ad", profil.getAdSoyad(),
            "no", profil.getOgrenciNo()
        ));

        Map<String, List<Map<String, Object>>> donemHaritasi = new LinkedHashMap<>();
        Map<String, Boolean> donemAktiflik = new HashMap<>();

        for (NotKaydi kayit : notlar) {
            String donem = kayit.getDonemAdi();
            donemHaritasi.putIfAbsent(donem, new ArrayList<>());
            donemAktiflik.put(donem, kayit.isAktifDonem());

            Map<String, Object> ders = new LinkedHashMap<>();
            ders.put("kod", kayit.getDersKodu());
            ders.put("ad", kayit.getDersAdi());
            ders.put("kredi", kayit.getKredi());
            ders.put("vize", kayit.getVize());
            ders.put("finalNotu", kayit.getFinalNotu());
            ders.put("harfKesen", kayit.getHarfKesen());
            donemHaritasi.get(donem).add(ders);
        }

        List<Map<String, Object>> donemler = new ArrayList<>();
        for (String donemAdi : donemHaritasi.keySet()) {
            Map<String, Object> donem = new LinkedHashMap<>();
            donem.put("ad", donemAdi);
            donem.put("aktifMi", donemAktiflik.get(donemAdi));
            donem.put("dersler", donemHaritasi.get(donemAdi));
            donemler.add(donem);
        }

        response.put("donemler", donemler);
        return response;
    }

    @PostMapping("/{ogrenciNo}/notlar")
    public ResponseEntity<String> notEkle(
        @PathVariable String ogrenciNo,
        @RequestBody NotKaydi yeniNot
    ) {
        ogrenciService.profilGetir(ogrenciNo);
        yeniNot.setId(null);
        yeniNot.setOgrenciNo(ogrenciNo);
        notRepository.save(yeniNot);
        return ResponseEntity.ok("Ders başarıyla veritabanına eklendi.");
    }
}
