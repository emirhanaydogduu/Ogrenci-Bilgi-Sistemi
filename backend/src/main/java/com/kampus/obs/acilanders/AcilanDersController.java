package com.kampus.obs.acilanders;

import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/acilan-dersler")
@CrossOrigin("*")
public class AcilanDersController {

    private final AcilanDersService service;

    public AcilanDersController(AcilanDersService service) {
        this.service = service;
    }

    @GetMapping
    public List<AcilanDers> acilanDersleriGetir(
            @RequestParam String donem
    ) {
        return service.acilanDersleriGetir(donem);
    }
}