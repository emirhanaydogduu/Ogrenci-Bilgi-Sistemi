package com.kampus.obs.ogrenci;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OgrenciRepository extends JpaRepository<Ogrenci, Long> {

    Optional<Ogrenci> findByOgrenciNo(String ogrenciNo);
}
