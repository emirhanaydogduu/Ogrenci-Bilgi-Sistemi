package com.kampus.obs.mezuniyet;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/mezuniyet-durumlari")
@CrossOrigin(origins = "*")
public class MezuniyetDurumuController {

    private final MezuniyetDurumuService mezuniyetDurumuService;

    public MezuniyetDurumuController(
            MezuniyetDurumuService mezuniyetDurumuService
    ) {
        this.mezuniyetDurumuService = mezuniyetDurumuService;
    }

    /**
     * Öğrencinin ilerlemesini not, ders ve staj tablolarından anlık hesaplar.
     * Ayrı bir mezuniyet kaydı oluşturulmaz.
     */
    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<MezuniyetDurumu> mezuniyetDurumunuGetir(
            @PathVariable String ogrenciNo
    ) {
        return ResponseEntity.ok(
                mezuniyetDurumuService.mezuniyetDurumunuGetir(ogrenciNo)
        );
    }
}
