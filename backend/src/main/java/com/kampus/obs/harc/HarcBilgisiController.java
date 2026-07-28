package com.kampus.obs.harc;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PathVariable;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/harc-bilgileri")
@CrossOrigin(origins = "*")
public class HarcBilgisiController {

    private final HarcBilgisiService
            harcBilgisiService;

    public HarcBilgisiController(
            HarcBilgisiService harcBilgisiService
    ) {
        this.harcBilgisiService =
                harcBilgisiService;
    }

    /*
     * Öğrencinin bütün harç kayıtlarını getirir.
     *
     * GET:
     * /api/harc-bilgileri/20231024050
     */
    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<List<HarcBilgisi>>
    ogrencininHarcBilgileriniGetir(
            @PathVariable String ogrenciNo
    ) {
        List<HarcBilgisi> harcBilgileri =
                harcBilgisiService
                        .ogrencininHarcBilgileriniGetir(
                                ogrenciNo
                        );

        return ResponseEntity.ok(
                harcBilgileri
        );
    }

    /*
     * Öğrencinin belirli döneme ait
     * harç kaydını getirir.
     *
     * GET:
     * /api/harc-bilgileri/20231024050/donem
     * ?donem=2026-2027 Guz
     */
    @GetMapping("/{ogrenciNo}/donem")
    public ResponseEntity<HarcBilgisi>
    donemHarcBilgisiniGetir(
            @PathVariable String ogrenciNo,
            @RequestParam String donem
    ) {
        HarcBilgisi harcBilgisi =
                harcBilgisiService
                        .donemHarcBilgisiniGetir(
                                ogrenciNo,
                                donem
                        );

        return ResponseEntity.ok(
                harcBilgisi
        );
    }

    /*
     * Yeni harç kaydı oluşturur.
     *
     * POST:
     * /api/harc-bilgileri
     * ?ogrenciNo=20231024050
     *
     * JSON:
     * {
     *   "donem": "2026-2027 Guz",
     *   "toplamBorc": 1250.00,
     *   "odenenTutar": 0.00,
     *   "sonOdemeTarihi": "2026-10-15"
     * }
     */
    @PostMapping
    public ResponseEntity<HarcBilgisi>
    harcBilgisiOlustur(
            @RequestParam String ogrenciNo,
            @RequestBody HarcBilgisiIstegi istek
    ) {
        if (istek == null) {
            throw new IllegalArgumentException(
                    "Harç bilgisi boş olamaz."
            );
        }

        HarcBilgisi yeniHarcBilgisi =
                harcBilgisiService
                        .harcBilgisiOlustur(
                                ogrenciNo,
                                istek.getDonem(),
                                istek.getToplamBorc(),
                                istek.getOdenenTutar(),
                                istek.getSonOdemeTarihi()
                        );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(yeniHarcBilgisi);
    }

    /*
     * Geçersiz öğrenci, dönem veya
     * tutar hatalarını yakalar.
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
     * Aynı dönem için tekrar kayıt
     * oluşturulması gibi durumları yakalar.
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

    /*
     * POST isteğinde gönderilecek JSON modeli.
     */
    public static class HarcBilgisiIstegi {

        private String donem;
        private BigDecimal toplamBorc;
        private BigDecimal odenenTutar;
        private LocalDate sonOdemeTarihi;

        public HarcBilgisiIstegi() {
        }

        public String getDonem() {
            return donem;
        }

        public void setDonem(
                String donem
        ) {
            this.donem = donem;
        }

        public BigDecimal getToplamBorc() {
            return toplamBorc;
        }

        public void setToplamBorc(
                BigDecimal toplamBorc
        ) {
            this.toplamBorc =
                    toplamBorc;
        }

        public BigDecimal getOdenenTutar() {
            return odenenTutar;
        }

        public void setOdenenTutar(
                BigDecimal odenenTutar
        ) {
            this.odenenTutar =
                    odenenTutar;
        }

        public LocalDate getSonOdemeTarihi() {
            return sonOdemeTarihi;
        }

        public void setSonOdemeTarihi(
                LocalDate sonOdemeTarihi
        ) {
            this.sonOdemeTarihi =
                    sonOdemeTarihi;
        }
    }
}