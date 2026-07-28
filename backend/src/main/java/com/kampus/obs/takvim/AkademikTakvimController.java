package com.kampus.obs.takvim;

import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/akademik-takvim")
@CrossOrigin("*")
public class AkademikTakvimController {

    private final AkademikTakvimService service;

    public AkademikTakvimController(
            AkademikTakvimService service
    ) {
        this.service = service;
    }

    @GetMapping
    public List<AkademikTakvim> akademikTakvimiGetir() {
        return service.akademikTakvimiGetir();
    }
}