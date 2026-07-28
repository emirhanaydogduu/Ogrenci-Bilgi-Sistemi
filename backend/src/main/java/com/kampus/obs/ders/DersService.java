package com.kampus.obs.ders;

import java.util.List;
import java.util.Locale;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class DersService {

    private final DersRepository dersRepository;

    public DersService(DersRepository dersRepository) {
        this.dersRepository = dersRepository;
    }

    @Transactional(readOnly = true)
    public List<Ders> tumunuGetir() {
        return dersRepository.findAllByOrderByKodAsc();
    }

    @Transactional(readOnly = true)
    public Ders kodlaGetir(String dersKodu) {
        if (dersKodu == null || dersKodu.isBlank()) {
            throw new IllegalArgumentException("Ders kodu boş olamaz.");
        }

        String normalizeKod = dersKodu.trim().toUpperCase(Locale.ROOT);
        return dersRepository.findByKodIgnoreCase(normalizeKod)
                .orElseThrow(() -> new IllegalArgumentException(
                        "Ders bulunamadı: " + normalizeKod
                ));
    }
}
