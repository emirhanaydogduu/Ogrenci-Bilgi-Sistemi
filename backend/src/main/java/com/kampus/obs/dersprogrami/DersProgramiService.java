package com.kampus.obs.dersprogrami;

import com.kampus.obs.common.OgrenciBulunamadiException;
import com.kampus.obs.ogrenci.OgrenciService;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import org.springframework.stereotype.Service;

@Service
public class DersProgramiService {

    private final DersProgramiRepository dersProgramiRepository;
    private final OgrenciService ogrenciService;

    public DersProgramiService(
        DersProgramiRepository dersProgramiRepository,
        OgrenciService ogrenciService
    ) {
        this.dersProgramiRepository = dersProgramiRepository;
        this.ogrenciService = ogrenciService;
    }

    public List<DersProgramiCevabi> dersPrograminiGetir(
        String ogrenciNo
    ) {
        // Öğrenci yoksa OgrenciBulunamadiException fırlatır.
        ogrenciService.profilGetir(ogrenciNo);

        return dersProgramiRepository
            .findByOgrenciNo(ogrenciNo)
            .stream()
            .sorted(
                Comparator
                    .comparingInt(
                        (DersProgrami ders) ->
                            gunSirasi(ders.getGun())
                    )
                    .thenComparing(
                        DersProgrami::getBaslangicSaati
                    )
            )
            .map(DersProgramiCevabi::new)
            .toList();
    }

    private int gunSirasi(String gun) {
        if (gun == null) {
            return 99;
        }

        String duzenlenmisGun = gun
            .trim()
            .toLowerCase(Locale.forLanguageTag("tr-TR"));

        return switch (duzenlenmisGun) {
            case "pazartesi" -> 1;
            case "salı" -> 2;
            case "çarşamba" -> 3;
            case "perşembe" -> 4;
            case "cuma" -> 5;
            case "cumartesi" -> 6;
            case "pazar" -> 7;
            default -> 99;
        };
    }
}