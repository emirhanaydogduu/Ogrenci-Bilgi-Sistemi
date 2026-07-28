package com.kampus.obs.devamsizlik;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DevamsizlikRepository
    extends JpaRepository<Devamsizlik, Long> {

    List<Devamsizlik> findByOgrenciNoOrderByDersKoduAsc(
        String ogrenciNo
    );
}