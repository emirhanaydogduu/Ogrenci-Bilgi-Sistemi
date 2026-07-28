package com.kampus.obs.mufredat;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MufredatDersiRepository extends JpaRepository<MufredatDersi, Long> {

    boolean existsByBolumIgnoreCaseAndMufredatYili(
            String bolum,
            Integer mufredatYili
    );

    List<MufredatDersi>
    findByBolumIgnoreCaseAndMufredatYiliOrderByYariyilAscDers_KodAsc(
            String bolum,
            Integer mufredatYili
    );

    Optional<MufredatDersi>
    findByBolumIgnoreCaseAndMufredatYiliAndDers_Id(
            String bolum,
            Integer mufredatYili,
            Long dersId
    );

    Optional<MufredatDersi>
    findFirstByDers_IdOrderByMufredatYiliDesc(Long dersId);

    Optional<MufredatDersi>
    findFirstByBolumIgnoreCaseOrderByMufredatYiliDesc(
            String bolum
    );

    Optional<MufredatDersi> findFirstByOrderByMufredatYiliDesc();
}
