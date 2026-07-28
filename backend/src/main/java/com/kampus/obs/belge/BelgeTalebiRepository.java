package com.kampus.obs.belge;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface BelgeTalebiRepository
        extends JpaRepository<BelgeTalebi, Long> {

    // Öğrencinin taleplerini en yeniden eskiye getirir.
    List<BelgeTalebi>
    findByOgrenciNoOrderByTalepTarihiDesc(
            String ogrenciNo
    );

    // Aynı belge türü için bekleyen talep var mı?
    boolean existsByOgrenciNoAndBelgeTuruAndDurum(
            String ogrenciNo,
            String belgeTuru,
            String durum
    );

    // Talebin belirtilen öğrenciye ait olduğunu kontrol eder.
    Optional<BelgeTalebi> findByIdAndOgrenciNo(
            Long id,
            String ogrenciNo
    );
}