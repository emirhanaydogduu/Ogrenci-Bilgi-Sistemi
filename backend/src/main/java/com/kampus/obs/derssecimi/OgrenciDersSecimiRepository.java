package com.kampus.obs.derssecimi;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface OgrenciDersSecimiRepository
        extends JpaRepository<OgrenciDersSecimi, Long> {

    List<OgrenciDersSecimi> findByOgrenciNo(String ogrenciNo);

    Optional<OgrenciDersSecimi> findByOgrenciNoAndDersId(
            String ogrenciNo,
            Long dersId
    );

    boolean existsByOgrenciNoAndDersId(
            String ogrenciNo,
            Long dersId
    );

    void deleteByOgrenciNoAndDersId(
            String ogrenciNo,
            Long dersId
    );
}