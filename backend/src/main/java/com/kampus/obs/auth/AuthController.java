package com.kampus.obs.auth;

import com.kampus.obs.ogrenci.Ogrenci;
import com.kampus.obs.ogrenci.OgrenciRepository;
import java.util.Optional;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    private final OgrenciRepository ogrenciRepository;

    public AuthController(OgrenciRepository ogrenciRepository) {
        this.ogrenciRepository = ogrenciRepository;
    }

    @PostMapping("/giris")
    public ResponseEntity<GirisCevabi> girisYap(
        @RequestBody GirisIstegi istek
    ) {
        Optional<Ogrenci> ogrenciSonucu =
            ogrenciRepository.findByOgrenciNo(istek.getOgrenciNo());

        if (ogrenciSonucu.isEmpty()) {
            return ResponseEntity.status(401).body(
                new GirisCevabi(
                    false,
                    "Öğrenci numarası veya şifre hatalı.",
                    null,
                    null,
                    null
                )
            );
        }

        Ogrenci ogrenci = ogrenciSonucu.get();

        if (!ogrenci.getSifre().equals(istek.getSifre())) {
            return ResponseEntity.status(401).body(
                new GirisCevabi(
                    false,
                    "Öğrenci numarası veya şifre hatalı.",
                    null,
                    null,
                    null
                )
            );
        }

        return ResponseEntity.ok(
            new GirisCevabi(
                true,
                "Giriş başarılı.",
                ogrenci.getId(),
                ogrenci.getOgrenciNo(),
                ogrenci.getAd() + " " + ogrenci.getSoyad()
            )
        );
    }
}
