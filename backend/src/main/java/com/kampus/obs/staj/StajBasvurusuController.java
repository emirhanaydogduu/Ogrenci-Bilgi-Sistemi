package com.kampus.obs.staj;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/staj-basvurulari")
@CrossOrigin(origins = "*")
public class StajBasvurusuController {

    private final StajBasvurusuService stajBasvurusuService;

    public StajBasvurusuController(
            StajBasvurusuService stajBasvurusuService
    ) {
        this.stajBasvurusuService = stajBasvurusuService;
    }

    /*
     * Öğrencinin bütün staj başvurularını getirir.
     *
     * GET:
     * /api/staj-basvurulari/20231024050
     */
    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<List<StajBasvurusu>>
    ogrencininBasvurulariniGetir(
            @PathVariable String ogrenciNo
    ) {
        List<StajBasvurusu> basvurular =
                stajBasvurusuService
                        .ogrencininBasvurulariniGetir(
                                ogrenciNo
                        );

        return ResponseEntity.ok(basvurular);
    }

    /*
     * Yeni staj başvurusu oluşturur.
     *
     * POST:
     * /api/staj-basvurulari?ogrenciNo=20231024050
     *
     * JSON:
     * {
     *   "stajTuru": "YAZ_STAJI_1",
     *   "kurumAdi": "Metro Istanbul",
     *   "baslangicTarihi": "2026-07-13",
     *   "bitisTarihi": "2026-08-10",
     *   "isGunu": 20,
     *   "aciklama": "Yaz staji basvurusu"
     * }
     */
    @PostMapping
    public ResponseEntity<StajBasvurusu>
    stajBasvurusuOlustur(
            @RequestParam String ogrenciNo,
            @RequestBody StajBasvurusu yeniBasvuru
    ) {
        StajBasvurusu kaydedilenBasvuru =
                stajBasvurusuService
                        .stajBasvurusuOlustur(
                                ogrenciNo,
                                yeniBasvuru
                        );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(kaydedilenBasvuru);
    }

    /*
     * Bekleyen staj başvurusunu iptal eder.
     *
     * PUT:
     * /api/staj-basvurulari/1/iptal
     * ?ogrenciNo=20231024050
     */
    @PutMapping("/{basvuruId}/iptal")
    public ResponseEntity<StajBasvurusu>
    stajBasvurusunuIptalEt(
            @PathVariable Long basvuruId,
            @RequestParam String ogrenciNo
    ) {
        StajBasvurusu iptalEdilenBasvuru =
                stajBasvurusuService
                        .stajBasvurusunuIptalEt(
                                basvuruId,
                                ogrenciNo
                        );

        return ResponseEntity.ok(
                iptalEdilenBasvuru
        );
    }

    /*
     * Geçersiz veri hatalarını 400 olarak döndürür.
     */
    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>>
    illegalArgumentHatasiniYakala(
            IllegalArgumentException exception
    ) {
        return ResponseEntity
                .badRequest()
                .body(
                        Map.of(
                                "hata",
                                exception.getMessage()
                        )
                );
    }

    /*
     * İşlem durumuyla ilgili hataları 409 olarak döndürür.
     */
    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<Map<String, String>>
    illegalStateHatasiniYakala(
            IllegalStateException exception
    ) {
        return ResponseEntity
                .status(HttpStatus.CONFLICT)
                .body(
                        Map.of(
                                "hata",
                                exception.getMessage()
                        )
                );
    }
}