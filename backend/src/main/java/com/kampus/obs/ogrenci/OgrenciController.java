package com.kampus.obs.ogrenci;

import com.kampus.obs.duyuru.Duyuru;
import com.kampus.obs.duyuru.DuyuruCevabi;
import com.kampus.obs.duyuru.DuyuruRepository;
import com.kampus.obs.notlar.NotKaydi;
import com.kampus.obs.notlar.NotService;
import com.kampus.obs.notlar.NotlarCevabi;
import java.util.*;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/ogrenciler")
@CrossOrigin(origins = "*")
public class OgrenciController {

    private final NotService notService;
    private final OgrenciService ogrenciService;
    private final DuyuruRepository duyuruRepository;

    public OgrenciController(
        NotService notService,
        OgrenciService ogrenciService,
        DuyuruRepository duyuruRepository
    ) {
        this.notService = notService;
        this.ogrenciService = ogrenciService;
        this.duyuruRepository = duyuruRepository;
    }

    @GetMapping("/{ogrenciNo}/profil")
    public OgrenciProfilCevabi profilGetir(
        @PathVariable String ogrenciNo
    ) {
        return ogrenciService.profilGetir(ogrenciNo);
    }

    @GetMapping("/{ogrenciNo}/danisman")
    public DanismanCevabi danismanGetir(@PathVariable String ogrenciNo) {
        return ogrenciService.danismanGetir(ogrenciNo);
    }

    @GetMapping("/{ogrenciNo}/duyurular")
    public List<DuyuruCevabi> duyurulariGetir(@PathVariable String ogrenciNo) {
        ogrenciService.profilGetir(ogrenciNo);
        return duyuruRepository
            .findByOgrenciNoOrOgrenciNoIsNullOrderByTarihDesc(ogrenciNo)
            .stream()
            .map(DuyuruCevabi::new)
            .toList();
    }

    @PatchMapping("/{ogrenciNo}/duyurular/{duyuruId}/okundu")
    public ResponseEntity<Void> duyuruyuOkunduIsaretle(
        @PathVariable String ogrenciNo,
        @PathVariable Long duyuruId
    ) {
        Duyuru duyuru = duyuruRepository.findByIdAndOgrenciNo(duyuruId, ogrenciNo)
            .orElseThrow(() -> new IllegalArgumentException("Duyuru bulunamadı."));
        duyuru.setOkunduMu(true);
        duyuruRepository.save(duyuru);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/{ogrenciNo}/notlar")
    public NotlarCevabi notlariGetir(@PathVariable String ogrenciNo) {
        return notService.notlariGetir(ogrenciNo);
    }

    @PostMapping("/{ogrenciNo}/notlar")
    public ResponseEntity<NotKaydi> notEkle(
        @PathVariable String ogrenciNo,
        @RequestBody NotKaydi yeniNot
    ) {
        return ResponseEntity.ok(notService.notEkle(ogrenciNo, yeniNot));
    }

}
