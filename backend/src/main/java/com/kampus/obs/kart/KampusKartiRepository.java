package com.kampus.obs.kart;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface KampusKartiRepository
        extends JpaRepository<KampusKarti, Long> {

    Optional<KampusKarti> findByOgrenciNo(
            String ogrenciNo
    );

    boolean existsByOgrenciNo(
            String ogrenciNo
    );
}