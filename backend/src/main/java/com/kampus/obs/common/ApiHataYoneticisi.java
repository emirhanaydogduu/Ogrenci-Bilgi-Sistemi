package com.kampus.obs.common;

import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class ApiHataYoneticisi {

    @ExceptionHandler(OgrenciBulunamadiException.class)
    public ResponseEntity<Map<String, String>> ogrenciBulunamadi(
            OgrenciBulunamadiException hata
    ) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(Map.of("mesaj", hata.getMessage()));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> gecersizIstek(
            IllegalArgumentException hata
    ) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(Map.of("mesaj", hata.getMessage()));
    }

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<Map<String, String>> sistemDurumuHatasi(
            IllegalStateException hata
    ) {
        return ResponseEntity.status(HttpStatus.CONFLICT)
                .body(Map.of("mesaj", hata.getMessage()));
    }
}
