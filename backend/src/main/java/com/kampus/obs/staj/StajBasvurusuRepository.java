package com.kampus.obs.staj;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface StajBasvurusuRepository
        extends JpaRepository<StajBasvurusu, Long> {

    /*
     * Öğrencinin bütün staj başvurularını
     * en yeni başvurudan eskiye getirir.
     */
    List<StajBasvurusu>
    findByOgrenciNoOrderByBasvuruTarihiDesc(
            String ogrenciNo
    );

    /*
     * Belirli bir başvurunun ilgili
     * öğrenciye ait olup olmadığını kontrol eder.
     */
    Optional<StajBasvurusu>
    findByIdAndOgrenciNo(
            Long id,
            String ogrenciNo
    );

    /*
     * Öğrencinin aynı staj türü için
     * bekleyen bir başvurusu var mı?
     */
    boolean existsByOgrenciNoAndStajTuruAndDurum(
            String ogrenciNo,
            String stajTuru,
            String durum
    );

    /**
     * Mezuniyet hesabı için öğrencinin tamamlanan stajlarını getirir.
     */
    List<StajBasvurusu> findByOgrenciNoAndDurum(
            String ogrenciNo,
            String durum
    );
} 