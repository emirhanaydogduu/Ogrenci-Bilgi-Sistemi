package com.kampus.obs.anket;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AnketRepository
        extends JpaRepository<Anket, Long> {

    // Bütün aktif anketleri getirir.
    List<Anket> findByAktifMiTrueOrderByIdAsc();

    // Belirli döneme ait aktif anketleri getirir.
    List<Anket> findByDonemAndAktifMiTrueOrderByIdAsc(
            String donem
    );
}