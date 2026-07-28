package com.kampus.obs.yemekhane;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface YemekhaneMenusuRepository
        extends JpaRepository<YemekhaneMenusu, Long> {

    Optional<YemekhaneMenusu> findByTarih(
            LocalDate tarih
    );

    Optional<YemekhaneMenusu> findByTarihAndAktifMiTrue(
            LocalDate tarih
    );

    List<YemekhaneMenusu>
    findByTarihBetweenAndAktifMiTrueOrderByTarihAsc(
            LocalDate baslangicTarihi,
            LocalDate bitisTarihi
    );

    boolean existsByTarih(
            LocalDate tarih
    );
}