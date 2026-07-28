package com.kampus.obs.sinav;

import java.util.List;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/ogrenciler")
@CrossOrigin(origins = "*")
public class SinavController {

    private final SinavService sinavService;

    public SinavController(SinavService sinavService) {
        this.sinavService = sinavService;
    }

    @GetMapping("/{ogrenciNo}/sinavlar")
    public List<SinavCevabi> sinavlariGetir(
        @PathVariable String ogrenciNo
    ) {
        return sinavService.sinavlariGetir(ogrenciNo);
    }
}
