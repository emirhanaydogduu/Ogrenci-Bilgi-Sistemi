package com.kampus.obs.sinav;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SinavRepository extends JpaRepository<Sinav, Long> {

    List<Sinav> findByOgrenciNoOrderByTarihAscBaslangicSaatiAsc(
        String ogrenciNo
    );
}
