package com.kampus.obs.anket;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface OgrenciAnketCevabiRepository
        extends JpaRepository<OgrenciAnketCevabi, Long> {

    // Öğrencinin tamamladığı bütün anketleri getirir.
    List<OgrenciAnketCevabi> findByOgrenciNo(
            String ogrenciNo
    );

    // Öğrencinin belirli bir ankete verdiği cevabı getirir.
    Optional<OgrenciAnketCevabi>
    findByOgrenciNoAndAnketId(
            String ogrenciNo,
            Long anketId
    );

    // Öğrenci bu anketi daha önce tamamlamış mı?
    boolean existsByOgrenciNoAndAnketId(
            String ogrenciNo,
            Long anketId
    );
}