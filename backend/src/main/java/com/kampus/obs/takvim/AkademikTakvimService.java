package com.kampus.obs.takvim;

import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class AkademikTakvimService {

    private final AkademikTakvimRepository repository;

    public AkademikTakvimService(
            AkademikTakvimRepository repository
    ) {
        this.repository = repository;
    }

    public List<AkademikTakvim> akademikTakvimiGetir() {
        return repository.findAllByOrderByTarihAsc();
    }
}