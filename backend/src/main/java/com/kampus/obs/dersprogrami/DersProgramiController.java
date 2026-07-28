package com.kampus.obs.dersprogrami;

import java.util.List;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/ogrenciler")
@CrossOrigin(origins = "*")
public class DersProgramiController {

    private final DersProgramiService dersProgramiService;

    public DersProgramiController(
        DersProgramiService dersProgramiService
    ) {
        this.dersProgramiService = dersProgramiService;
    }

    @GetMapping("/{ogrenciNo}/ders-programi")
    public List<DersProgramiCevabi> dersPrograminiGetir(
        @PathVariable String ogrenciNo
    ) {
        return dersProgramiService
            .dersPrograminiGetir(ogrenciNo);
    }
}
