package com.kampus.obs;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DersProgramiRepository
    extends JpaRepository<DersProgrami, Long> {

    List<DersProgrami> findByOgrenciNo(String ogrenciNo);
}
