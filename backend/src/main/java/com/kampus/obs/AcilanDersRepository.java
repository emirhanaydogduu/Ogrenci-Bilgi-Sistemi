package com.kampus.obs;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface AcilanDersRepository
        extends JpaRepository<AcilanDers, Long> {

    List<AcilanDers> findByDonemOrderByDersKoduAsc(String donem);
}
