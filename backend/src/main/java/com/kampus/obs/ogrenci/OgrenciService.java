package com.kampus.obs.ogrenci;

import com.kampus.obs.common.DanismanBulunamadiException;
import com.kampus.obs.common.OgrenciBulunamadiException;
import org.springframework.stereotype.Service;

@Service
public class OgrenciService {
    private final OgrenciRepository ogrenciRepository;

    public OgrenciService(OgrenciRepository ogrenciRepository) {
        this.ogrenciRepository = ogrenciRepository;
    }

    public DanismanCevabi danismanGetir(String ogrenciNo) {
        Ogrenci ogrenci = ogrenciRepository.findByOgrenciNo(ogrenciNo)
            .orElseThrow(() -> new OgrenciBulunamadiException(ogrenciNo));
        Akademisyen danisman = ogrenci.getDanisman();
        if (danisman == null) {
            throw new DanismanBulunamadiException(ogrenciNo);
        }
        return new DanismanCevabi(danisman);
    }

    public OgrenciProfilCevabi profilGetir(String ogrenciNo) {
        Ogrenci ogrenci = ogrenciRepository.findByOgrenciNo(ogrenciNo)
            .orElseThrow(() -> new OgrenciBulunamadiException(ogrenciNo));
        return new OgrenciProfilCevabi(ogrenci);
    }
}
