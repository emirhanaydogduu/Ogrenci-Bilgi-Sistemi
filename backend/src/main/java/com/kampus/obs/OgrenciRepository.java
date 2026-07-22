package com.kampus.obs;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OgrenciRepository extends JpaRepository<Ogrenci, Long> {

    Optional<Ogrenci> findByOgrenciNo(String ogrenciNo);
}
