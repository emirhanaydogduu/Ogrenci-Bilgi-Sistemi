package com.kampus.obs.belge;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/belge-talepleri")
@CrossOrigin(origins = "*")
public class BelgeTalebiController {

    private final BelgeTalebiService belgeTalebiService;

    public BelgeTalebiController(
            BelgeTalebiService belgeTalebiService
    ) {
        this.belgeTalebiService = belgeTalebiService;
    }

    /*
     * Öğrencinin bütün belge taleplerini getirir.
     *
     * GET:
     * /api/belge-talepleri/20231024050
     */
    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<List<BelgeTalebi>>
    ogrencininTalepleriniGetir(
            @PathVariable String ogrenciNo
    ) {
        List<BelgeTalebi> talepler =
                belgeTalebiService
                        .ogrencininTalepleriniGetir(
                                ogrenciNo
                        );

        return ResponseEntity.ok(talepler);
    }

    /*
     * Yeni belge talebi oluşturur.
     *
     * POST:
     * /api/belge-talepleri
     * ?ogrenciNo=20231024050
     *
     * JSON:
     * {
     *   "belgeTuru": "OGRENCI_BELGESI",
     *   "aciklama": "Staj başvurusu için"
     * }
     */
    @PostMapping
    public ResponseEntity<BelgeTalebi>
    belgeTalebiOlustur(
            @RequestParam String ogrenciNo,
            @RequestBody BelgeTalebiIstegi istek
    ) {
        BelgeTalebi yeniTalep =
                belgeTalebiService
                        .belgeTalebiOlustur(
                                ogrenciNo,
                                istek.getBelgeTuru(),
                                istek.getAciklama()
                        );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(yeniTalep);
    }

    /*
     * Öğrencinin bekleyen belge talebini
     * iptal eder.
     *
     * PUT:
     * /api/belge-talepleri/1/iptal
     * ?ogrenciNo=20231024050
     */
    @PutMapping("/{talepId}/iptal")
    public ResponseEntity<BelgeTalebi>
    belgeTalebiniIptalEt(
            @PathVariable Long talepId,
            @RequestParam String ogrenciNo
    ) {
        BelgeTalebi guncellenenTalep =
                belgeTalebiService
                        .belgeTalebiniIptalEt(
                                talepId,
                                ogrenciNo
                        );

        return ResponseEntity.ok(
                guncellenenTalep
        );
    }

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

    /*
     * POST isteğinin JSON gövdesi.
     */
    public static class BelgeTalebiIstegi {

        private String belgeTuru;
        private String aciklama;

        public BelgeTalebiIstegi() {
        }

        public String getBelgeTuru() {
            return belgeTuru;
        }

        public void setBelgeTuru(
                String belgeTuru
        ) {
            this.belgeTuru = belgeTuru;
        }

        public String getAciklama() {
            return aciklama;
        }

        public void setAciklama(
                String aciklama
        ) {
            this.aciklama = aciklama;
        }
    }
}