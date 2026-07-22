package com.kampus.obs;

import org.springframework.stereotype.Service;

@Service
public class OgrenciService {
    private final OgrenciRepository ogrenciRepository;

    public OgrenciService(OgrenciRepository ogrenciRepository) {
        this.ogrenciRepository = ogrenciRepository;
    }

    public OgrenciProfilCevabi profilGetir(String ogrenciNo) {
        Ogrenci ogrenci = ogrenciRepository.findByOgrenciNo(ogrenciNo)
            .orElseThrow(() -> new OgrenciBulunamadiException(ogrenciNo));
        return new OgrenciProfilCevabi(ogrenci);
    }
}
