package com.kampus.obs.duyuru;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DuyuruRepository extends JpaRepository<Duyuru, Long> {
    List<Duyuru> findByOgrenciNoOrOgrenciNoIsNullOrderByTarihDesc(String ogrenciNo);
    Optional<Duyuru> findByIdAndOgrenciNo(Long id, String ogrenciNo);
}
