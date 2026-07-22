package com.kampus.obs;

import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class SinavService {

    private final SinavRepository sinavRepository;
    private final OgrenciService ogrenciService;

    public SinavService(
        SinavRepository sinavRepository,
        OgrenciService ogrenciService
    ) {
        this.sinavRepository = sinavRepository;
        this.ogrenciService = ogrenciService;
    }

    public List<SinavCevabi> sinavlariGetir(String ogrenciNo) {
        // Öğrencinin gerçekten var olup olmadığını kontrol eder.
        ogrenciService.profilGetir(ogrenciNo);

        return sinavRepository
            .findByOgrenciNoOrderByTarihAscBaslangicSaatiAsc(
                ogrenciNo
            )
            .stream()
            .map(SinavCevabi::new)
            .toList();
    }
}