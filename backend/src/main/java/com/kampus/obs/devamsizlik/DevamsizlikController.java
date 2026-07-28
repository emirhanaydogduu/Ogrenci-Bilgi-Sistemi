package com.kampus.obs.devamsizlik;

import java.util.List;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/ogrenciler")
@CrossOrigin(origins = "*")
public class DevamsizlikController {

    private final DevamsizlikService devamsizlikService;

    public DevamsizlikController(
        DevamsizlikService devamsizlikService
    ) {
        this.devamsizlikService = devamsizlikService;
    }

    @GetMapping("/{ogrenciNo}/devamsizliklar")
    public List<DevamsizlikCevabi> devamsizliklariGetir(
        @PathVariable String ogrenciNo
    ) {
        return devamsizlikService
            .devamsizliklariGetir(ogrenciNo);
    }
}
