package com.kampus.obs.takvim;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface AkademikTakvimRepository
        extends JpaRepository<AkademikTakvim, Long> {

    List<AkademikTakvim> findAllByOrderByTarihAsc();
}