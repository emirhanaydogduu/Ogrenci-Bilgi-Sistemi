package com.kampus.obs.mufredat;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MufredatDersiRepository
        extends JpaRepository<MufredatDersi, Long> {

    boolean existsByBolumIgnoreCaseAndMufredatYili(
            String bolum,
            Integer mufredatYili
    );

    List<MufredatDersi>
    findByBolumIgnoreCaseAndMufredatYiliOrderByYariyilAscDersKoduAsc(
            String bolum,
            Integer mufredatYili
    );

    Optional<MufredatDersi>
    findFirstByBolumIgnoreCaseOrderByMufredatYiliDesc(
            String bolum
    );

    Optional<MufredatDersi>
    findFirstByOrderByMufredatYiliDesc();
}
