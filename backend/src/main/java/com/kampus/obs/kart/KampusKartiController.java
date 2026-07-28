package com.kampus.obs.kart;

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

import java.math.BigDecimal;
import java.util.Map;

@RestController
@RequestMapping("/api/kampus-kartlari")
@CrossOrigin(origins = "*")
public class KampusKartiController {

    private final KampusKartiService
            kampusKartiService;

    public KampusKartiController(
            KampusKartiService kampusKartiService
    ) {
        this.kampusKartiService =
                kampusKartiService;
    }

    /*
     * Öğrencinin kampüs kartı bilgisini getirir.
     *
     * GET:
     * /api/kampus-kartlari/20231024050
     */
    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<KampusKarti>
    kampusKartiniGetir(
            @PathVariable String ogrenciNo
    ) {
        KampusKarti kampusKarti =
                kampusKartiService
                        .kampusKartiniGetir(
                                ogrenciNo
                        );

        return ResponseEntity.ok(
                kampusKarti
        );
    }

    /*
     * Öğrenci için yeni kampüs kartı oluşturur.
     *
     * POST:
     * /api/kampus-kartlari
     * ?ogrenciNo=20231024050
     *
     * JSON:
     * {
     *   "bakiye": 145.50
     * }
     */
    @PostMapping
    public ResponseEntity<KampusKarti>
    kampusKartiOlustur(
            @RequestParam String ogrenciNo,
            @RequestBody KampusKartiOlusturmaIstegi istek
    ) {
        BigDecimal baslangicBakiyesi =
                istek == null
                        ? BigDecimal.ZERO
                        : istek.getBakiye();

        KampusKarti yeniKampusKarti =
                kampusKartiService
                        .kampusKartiOlustur(
                                ogrenciNo,
                                baslangicBakiyesi
                        );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(yeniKampusKarti);
    }

    /*
     * Kart bakiyesini doğrudan günceller.
     *
     * PUT:
     * /api/kampus-kartlari/20231024050/bakiye
     *
     * JSON:
     * {
     *   "bakiye": 200.00
     * }
     */
    @PutMapping("/{ogrenciNo}/bakiye")
    public ResponseEntity<KampusKarti>
    bakiyeGuncelle(
            @PathVariable String ogrenciNo,
            @RequestBody BakiyeGuncellemeIstegi istek
    ) {
        if (istek == null) {
            throw new IllegalArgumentException(
                    "Bakiye bilgisi boş olamaz."
            );
        }

        KampusKarti guncellenenKart =
                kampusKartiService
                        .bakiyeGuncelle(
                                ogrenciNo,
                                istek.getBakiye()
                        );

        return ResponseEntity.ok(
                guncellenenKart
        );
    }

    /*
     * Mevcut bakiyenin üzerine para ekler.
     *
     * PUT:
     * /api/kampus-kartlari/20231024050/bakiye-yukle
     *
     * JSON:
     * {
     *   "tutar": 50.00
     * }
     */
    @PutMapping("/{ogrenciNo}/bakiye-yukle")
    public ResponseEntity<KampusKarti>
    bakiyeYukle(
            @PathVariable String ogrenciNo,
            @RequestBody BakiyeYuklemeIstegi istek
    ) {
        if (istek == null) {
            throw new IllegalArgumentException(
                    "Yüklenecek tutar boş olamaz."
            );
        }

        KampusKarti guncellenenKart =
                kampusKartiService
                        .bakiyeYukle(
                                ogrenciNo,
                                istek.getTutar()
                        );

        return ResponseEntity.ok(
                guncellenenKart
        );
    }

    /*
     * Kampüs kartını aktif veya pasif yapar.
     *
     * PUT:
     * /api/kampus-kartlari/20231024050/durum
     *
     * JSON:
     * {
     *   "aktifMi": false
     * }
     */
    @PutMapping("/{ogrenciNo}/durum")
    public ResponseEntity<KampusKarti>
    kartDurumunuGuncelle(
            @PathVariable String ogrenciNo,
            @RequestBody KartDurumuIstegi istek
    ) {
        if (istek == null) {
            throw new IllegalArgumentException(
                    "Kart durumu bilgisi boş olamaz."
            );
        }

        KampusKarti guncellenenKart =
                kampusKartiService
                        .kartDurumunuGuncelle(
                                ogrenciNo,
                                istek.getAktifMi()
                        );

        return ResponseEntity.ok(
                guncellenenKart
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

    public static class KampusKartiOlusturmaIstegi {

        private BigDecimal bakiye;

        public KampusKartiOlusturmaIstegi() {
        }

        public BigDecimal getBakiye() {
            return bakiye;
        }

        public void setBakiye(
                BigDecimal bakiye
        ) {
            this.bakiye = bakiye;
        }
    }

    public static class BakiyeGuncellemeIstegi {

        private BigDecimal bakiye;

        public BakiyeGuncellemeIstegi() {
        }

        public BigDecimal getBakiye() {
            return bakiye;
        }

        public void setBakiye(
                BigDecimal bakiye
        ) {
            this.bakiye = bakiye;
        }
    }

    public static class BakiyeYuklemeIstegi {

        private BigDecimal tutar;

        public BakiyeYuklemeIstegi() {
        }

        public BigDecimal getTutar() {
            return tutar;
        }

        public void setTutar(
                BigDecimal tutar
        ) {
            this.tutar = tutar;
        }
    }

    public static class KartDurumuIstegi {

        private Boolean aktifMi;

        public KartDurumuIstegi() {
        }

        public Boolean getAktifMi() {
            return aktifMi;
        }

        public void setAktifMi(
                Boolean aktifMi
        ) {
            this.aktifMi = aktifMi;
        }
    }
}