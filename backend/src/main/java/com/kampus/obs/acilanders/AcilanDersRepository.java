package com.kampus.obs.acilanders;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AcilanDersRepository
        extends JpaRepository<AcilanDers, Long> {

    List<AcilanDers> findByDonemOrderByDersKoduAsc(String donem);

    /**
     * Mezuniyet hesabında ders koduna ait AKTS ve zorunlu/seçmeli
     * bilgisini bulmak için bütün ders açılışlarını en yeniden getirir.
     */
    List<AcilanDers> findAllByOrderByIdDesc();
}
