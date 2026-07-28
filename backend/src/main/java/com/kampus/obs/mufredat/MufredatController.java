package com.kampus.obs.mufredat;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/mufredat")
@CrossOrigin(origins = "*")
public class MufredatController {

    private final MufredatService mufredatService;

    public MufredatController(
            MufredatService mufredatService
    ) {
        this.mufredatService = mufredatService;
    }

    @GetMapping("/{ogrenciNo}")
    public ResponseEntity<MufredatCevabi> mufredatDurumunuGetir(
            @PathVariable String ogrenciNo
    ) {
        return ResponseEntity.ok(
                mufredatService.mufredatDurumunuGetir(
                        ogrenciNo
                )
        );
    }
}
