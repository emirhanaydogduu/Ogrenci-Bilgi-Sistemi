package com.kampus.obs.ders;

import java.util.List;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/dersler")
@CrossOrigin(origins = "*")
public class DersController {

    private final DersService dersService;

    public DersController(DersService dersService) {
        this.dersService = dersService;
    }

    @GetMapping
    public List<Ders> dersleriGetir() {
        return dersService.tumunuGetir();
    }

    @GetMapping("/{dersKodu}")
    public Ders dersiGetir(@PathVariable String dersKodu) {
        return dersService.kodlaGetir(dersKodu);
    }
}
