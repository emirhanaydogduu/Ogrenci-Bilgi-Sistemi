package com.kampus.obs.ders;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DersRepository extends JpaRepository<Ders, Long> {
    Optional<Ders> findByKodIgnoreCase(String kod);
    List<Ders> findAllByOrderByKodAsc();
}
