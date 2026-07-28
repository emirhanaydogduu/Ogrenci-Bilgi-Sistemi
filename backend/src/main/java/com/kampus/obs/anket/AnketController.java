package com.kampus.obs.anket;

import com.kampus.obs.ogrenci.Ogrenci;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/anketler")
@CrossOrigin(origins = "*")
public class AnketController {

    private final AnketService anketService;

    public AnketController(
            AnketService anketService
    ) {
        this.anketService = anketService;
    }

    /*
     * Ogrencinin gorebilecegi aktif anketleri getirir.
     *
     * GET:
     * /api/anketler/20231024050
     */
    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<List<Map<String, Object>>>
    ogrencininAnketleriniGetir(
            @PathVariable String ogrenciNo
    ) {
        List<Map<String, Object>> anketler =
                anketService
                        .ogrencininAnketleriniGetir(
                                ogrenciNo
                        );

        return ResponseEntity.ok(anketler);
    }

    /*
     * Ogrenci anket cevabini kaydeder.
     *
     * POST:
     * /api/anketler/1/cevapla
     * ?ogrenciNo=20231024050
     */
    @PostMapping("/{anketId}/cevapla")
    public ResponseEntity<OgrenciAnketCevabi>
    anketiTamamla(
            @PathVariable Long anketId,
            @RequestParam String ogrenciNo,
            @RequestBody AnketCevapIstegi istek
    ) {
        OgrenciAnketCevabi kaydedilenCevap =
                anketService.anketiTamamla(
                        ogrenciNo,
                        anketId,
                        istek.getDersPuani(),
                        istek.getHocaPuani(),
                        istek.getGorus()
                );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(kaydedilenCevap);
    }

    /*
     * Ogrencinin verdigi butun anket
     * cevaplarini getirir.
     *
     * GET:
     * /api/anketler/20231024050/cevaplar
     */
    @GetMapping("/{ogrenciNo}/cevaplar")
    public ResponseEntity<List<OgrenciAnketCevabi>>
    ogrencininCevaplariniGetir(
            @PathVariable String ogrenciNo
    ) {
        List<OgrenciAnketCevabi> cevaplar =
                anketService
                        .ogrencininCevaplariniGetir(
                                ogrenciNo
                        );

        return ResponseEntity.ok(cevaplar);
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
     * POST isteginin JSON govdesini temsil eder.
     */
    public static class AnketCevapIstegi {

        private Integer dersPuani;
        private Integer hocaPuani;
        private String gorus;

        public AnketCevapIstegi() {
        }

        public Integer getDersPuani() {
            return dersPuani;
        }

        public void setDersPuani(
                Integer dersPuani
        ) {
            this.dersPuani = dersPuani;
        }

        public Integer getHocaPuani() {
            return hocaPuani;
        }

        public void setHocaPuani(
                Integer hocaPuani
        ) {
            this.hocaPuani = hocaPuani;
        }

        public String getGorus() {
            return gorus;
        }

        public void setGorus(
                String gorus
        ) {
            this.gorus = gorus;
        }
    }
}