package com.kampus.obs.acilanders;

import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class AcilanDersService {

    private final AcilanDersRepository repository;

    public AcilanDersService(AcilanDersRepository repository) {
        this.repository = repository;
    }

    public List<AcilanDers> acilanDersleriGetir(String donem) {
        return repository.findByDonemOrderByDers_KodAsc(donem);
    }
}