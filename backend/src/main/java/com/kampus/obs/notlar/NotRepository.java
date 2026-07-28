package com.kampus.obs.notlar;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface NotRepository extends JpaRepository<NotKaydi, Long> {
    List<NotKaydi> findByOgrenciNoOrderByDonemAdiAscDersKoduAsc(String ogrenciNo);
}
