package com.kampus.obs.yemekhane;

import org.springframework.format.annotation.DateTimeFormat;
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

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/yemekhane-menuleri")
@CrossOrigin(origins = "*")
public class YemekhaneMenusuController {

    private final YemekhaneMenusuService
            yemekhaneMenusuService;

    public YemekhaneMenusuController(
            YemekhaneMenusuService yemekhaneMenusuService
    ) {
        this.yemekhaneMenusuService =
                yemekhaneMenusuService;
    }

    /*
     * Bugünün aktif yemek menüsünü getirir.
     *
     * GET:
     * /api/yemekhane-menuleri/bugun
     */
    @GetMapping("/bugun")
    public ResponseEntity<YemekhaneMenusu>
    bugununMenusunuGetir() {

        YemekhaneMenusu menu =
                yemekhaneMenusuService
                        .bugununMenusunuGetir();

        return ResponseEntity.ok(
                menu
        );
    }

    /*
     * Belirtilen tarihin aktif menüsünü getirir.
     *
     * GET:
     * /api/yemekhane-menuleri/tarih?tarih=2026-07-27
     */
    @GetMapping("/tarih")
    public ResponseEntity<YemekhaneMenusu>
    tariheGoreMenuGetir(
            @RequestParam
            @DateTimeFormat(
                    iso = DateTimeFormat.ISO.DATE
            )
            LocalDate tarih
    ) {
        YemekhaneMenusu menu =
                yemekhaneMenusuService
                        .tariheGoreMenuGetir(
                                tarih
                        );

        return ResponseEntity.ok(
                menu
        );
    }

    /*
     * Tarih aralığındaki aktif menüleri getirir.
     *
     * GET:
     * /api/yemekhane-menuleri/aralik
     * ?baslangicTarihi=2026-07-27
     * &bitisTarihi=2026-07-31
     */
    @GetMapping("/aralik")
    public ResponseEntity<List<YemekhaneMenusu>>
    tarihAraligindakiMenuleriGetir(
            @RequestParam
            @DateTimeFormat(
                    iso = DateTimeFormat.ISO.DATE
            )
            LocalDate baslangicTarihi,

            @RequestParam
            @DateTimeFormat(
                    iso = DateTimeFormat.ISO.DATE
            )
            LocalDate bitisTarihi
    ) {
        List<YemekhaneMenusu> menuler =
                yemekhaneMenusuService
                        .tarihAraligindakiMenuleriGetir(
                                baslangicTarihi,
                                bitisTarihi
                        );

        return ResponseEntity.ok(
                menuler
        );
    }

    /*
     * Yeni yemek menüsü oluşturur.
     *
     * POST:
     * /api/yemekhane-menuleri
     */
    @PostMapping
    public ResponseEntity<YemekhaneMenusu>
    menuOlustur(
            @RequestBody YemekhaneMenusu yeniMenu
    ) {
        YemekhaneMenusu kaydedilenMenu =
                yemekhaneMenusuService
                        .menuOlustur(
                                yeniMenu
                        );

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(kaydedilenMenu);
    }

    /*
     * Mevcut yemek menüsünü günceller.
     *
     * PUT:
     * /api/yemekhane-menuleri/1
     */
    @PutMapping("/{menuId}")
    public ResponseEntity<YemekhaneMenusu>
    menuGuncelle(
            @PathVariable Long menuId,
            @RequestBody YemekhaneMenusu yeniBilgiler
    ) {
        YemekhaneMenusu guncellenenMenu =
                yemekhaneMenusuService
                        .menuGuncelle(
                                menuId,
                                yeniBilgiler
                        );

        return ResponseEntity.ok(
                guncellenenMenu
        );
    }

    /*
     * Menüyü aktif veya pasif hale getirir.
     *
     * PUT:
     * /api/yemekhane-menuleri/1/durum
     *
     * JSON:
     * {
     *   "aktifMi": false
     * }
     */
    @PutMapping("/{menuId}/durum")
    public ResponseEntity<YemekhaneMenusu>
    menuDurumunuGuncelle(
            @PathVariable Long menuId,
            @RequestBody MenuDurumuIstegi istek
    ) {
        if (istek == null) {
            throw new IllegalArgumentException(
                    "Menü durumu bilgisi boş olamaz."
            );
        }

        YemekhaneMenusu guncellenenMenu =
                yemekhaneMenusuService
                        .menuDurumunuGuncelle(
                                menuId,
                                istek.getAktifMi()
                        );

        return ResponseEntity.ok(
                guncellenenMenu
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

    public static class MenuDurumuIstegi {

        private Boolean aktifMi;

        public MenuDurumuIstegi() {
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