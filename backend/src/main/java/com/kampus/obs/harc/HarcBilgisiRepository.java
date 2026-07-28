package com.kampus.obs.harc;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface HarcBilgisiRepository
        extends JpaRepository<HarcBilgisi, Long> {

    /*
     * Öğrencinin bütün harç kayıtlarını
     * en yeni kayıttan eskiye doğru getirir.
     */
    List<HarcBilgisi>
    findByOgrenciNoOrderByIdDesc(
            String ogrenciNo
    );

    /*
     * Öğrencinin belirli bir döneme ait
     * harç kaydını getirir.
     */
    Optional<HarcBilgisi>
    findByOgrenciNoAndDonem(
            String ogrenciNo,
            String donem
    );

    /*
     * Aynı öğrenci ve dönem için
     * daha önce kayıt oluşturulmuş mu?
     */
    boolean existsByOgrenciNoAndDonem(
            String ogrenciNo,
            String donem
    );
}