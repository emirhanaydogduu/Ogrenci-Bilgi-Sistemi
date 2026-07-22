package com.kampus.obs;

import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class DevamsizlikService {

    private final DevamsizlikRepository devamsizlikRepository;
    private final OgrenciService ogrenciService;

    public DevamsizlikService(
        DevamsizlikRepository devamsizlikRepository,
        OgrenciService ogrenciService
    ) {
        this.devamsizlikRepository = devamsizlikRepository;
        this.ogrenciService = ogrenciService;
    }

    public List<DevamsizlikCevabi> devamsizliklariGetir(
        String ogrenciNo
    ) {
        ogrenciService.profilGetir(ogrenciNo);

        return devamsizlikRepository
            .findByOgrenciNoOrderByDersKoduAsc(ogrenciNo)
            .stream()
            .map(DevamsizlikCevabi::new)
            .toList();
    }
}
