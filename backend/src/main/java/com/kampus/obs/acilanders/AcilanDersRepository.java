package com.kampus.obs.acilanders;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AcilanDersRepository extends JpaRepository<AcilanDers, Long> {
    List<AcilanDers> findByDonemOrderByDers_KodAsc(String donem);
    List<AcilanDers> findAllByOrderByIdDesc();
}
