package com.kampus.obs.derssecimi;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/ders-secimleri")
@CrossOrigin(origins = "*")
public class OgrenciDersSecimiController {

    private final OgrenciDersSecimiService service;

    public OgrenciDersSecimiController(
            OgrenciDersSecimiService service
    ) {
        this.service = service;
    }

    // Ogrencinin secmis oldugu dersleri getirir.
    // GET /api/ders-secimleri/1231602007
    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<List<OgrenciDersSecimi>>
    ogrencininSecimleriniGetir(
            @PathVariable String ogrenciNo
    ) {
        List<OgrenciDersSecimi> secimler =
                service.ogrencininSecimleriniGetir(ogrenciNo);

        return ResponseEntity.ok(secimler);
    }

    // Bir dersi ogrencinin secimlerine ekler.
    // POST /api/ders-secimleri?ogrenciNo=1231602007&dersId=1
    @PostMapping
    public ResponseEntity<OgrenciDersSecimi> dersSec(
            @RequestParam String ogrenciNo,
            @RequestParam Long dersId
    ) {
        OgrenciDersSecimi yeniSecim =
                service.dersSec(ogrenciNo, dersId);

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(yeniSecim);
    }

    // Ogrencinin taslak ders secimini kaldirir.
    // DELETE /api/ders-secimleri?ogrenciNo=1231602007&dersId=1
    @DeleteMapping
    public ResponseEntity<Void> dersSeciminiKaldir(
            @RequestParam String ogrenciNo,
            @RequestParam Long dersId
    ) {
        service.dersSeciminiKaldir(ogrenciNo, dersId);

        return ResponseEntity.noContent().build();
    }

    // Ogrencinin butun secimlerini danisman onayina gonderir.
    // PUT /api/ders-secimleri/danismana-gonder/1231602007
    @PutMapping("/danismana-gonder/{ogrenciNo}")
    public ResponseEntity<List<OgrenciDersSecimi>>
    danismanaGonder(
            @PathVariable String ogrenciNo
    ) {
        List<OgrenciDersSecimi> guncellenenSecimler =
                service.danismanaGonder(ogrenciNo);

        return ResponseEntity.ok(guncellenenSecimler);
    }

    // Hatali ogrenci numarasi veya ders ID durumunda 400 doner.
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

    // Danisman onayindaki dersin silinmesi gibi durumlarda 409 doner.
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