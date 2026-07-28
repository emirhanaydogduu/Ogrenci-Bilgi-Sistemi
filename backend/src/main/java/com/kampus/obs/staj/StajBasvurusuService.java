package com.kampus.obs.staj;

import com.kampus.obs.ogrenci.OgrenciRepository;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;

@Service
public class StajBasvurusuService {

    private static final String BEKLIYOR = "BEKLIYOR";
    private static final String IPTAL_EDILDI = "IPTAL_EDILDI";

    private static final Set<String> GECERLI_STAJ_TURLERI = Set.of(
            "YAZ_STAJI_1",
            "YAZ_STAJI_2",
            "ISYERI_EGITIMI"
    );

    private final StajBasvurusuRepository stajBasvurusuRepository;
    private final OgrenciRepository ogrenciRepository;

    public StajBasvurusuService(
            StajBasvurusuRepository stajBasvurusuRepository,
            OgrenciRepository ogrenciRepository
    ) {
        this.stajBasvurusuRepository = stajBasvurusuRepository;
        this.ogrenciRepository = ogrenciRepository;
    }

    public List<StajBasvurusu> ogrencininBasvurulariniGetir(
            String ogrenciNo
    ) {
        String temizOgrenciNo = ogrenciyiKontrolEt(ogrenciNo);

        return stajBasvurusuRepository
                .findByOgrenciNoOrderByBasvuruTarihiDesc(
                        temizOgrenciNo
                );
    }

    @Transactional
    public StajBasvurusu stajBasvurusuOlustur(
            String ogrenciNo,
            StajBasvurusu yeniBasvuru
    ) {
        String temizOgrenciNo = ogrenciyiKontrolEt(ogrenciNo);

        if (yeniBasvuru == null) {
            throw new IllegalArgumentException(
                    "Staj başvurusu bilgileri boş olamaz."
            );
        }

        String temizStajTuru =
                stajTurunuKontrolEt(yeniBasvuru.getStajTuru());

        String temizKurumAdi =
                kurumAdiniKontrolEt(yeniBasvuru.getKurumAdi());

        tarihleriKontrolEt(
                yeniBasvuru.getBaslangicTarihi(),
                yeniBasvuru.getBitisTarihi()
        );

        isGununuKontrolEt(
                yeniBasvuru.getIsGunu()
        );

        boolean bekleyenBasvuruVarMi =
                stajBasvurusuRepository
                        .existsByOgrenciNoAndStajTuruAndDurum(
                                temizOgrenciNo,
                                temizStajTuru,
                                BEKLIYOR
                        );

        if (bekleyenBasvuruVarMi) {
            throw new IllegalStateException(
                    "Bu staj türü için bekleyen bir başvurunuz zaten bulunuyor."
            );
        }

        yeniBasvuru.setId(null);
        yeniBasvuru.setOgrenciNo(temizOgrenciNo);
        yeniBasvuru.setStajTuru(temizStajTuru);
        yeniBasvuru.setKurumAdi(temizKurumAdi);
        yeniBasvuru.setDurum(BEKLIYOR);
        yeniBasvuru.setBasvuruTarihi(LocalDateTime.now());
        yeniBasvuru.setAciklama(
                aciklamayiTemizle(yeniBasvuru.getAciklama())
        );

        return stajBasvurusuRepository.save(yeniBasvuru);
    }

    @Transactional
    public StajBasvurusu stajBasvurusunuIptalEt(
            Long basvuruId,
            String ogrenciNo
    ) {
        if (basvuruId == null) {
            throw new IllegalArgumentException(
                    "Staj başvurusu kimliği boş olamaz."
            );
        }

        String temizOgrenciNo = ogrenciyiKontrolEt(ogrenciNo);

        StajBasvurusu basvuru =
                stajBasvurusuRepository
                        .findByIdAndOgrenciNo(
                                basvuruId,
                                temizOgrenciNo
                        )
                        .orElseThrow(() ->
                                new IllegalArgumentException(
                                        "Staj başvurusu bulunamadı."
                                )
                        );

        if (!BEKLIYOR.equals(basvuru.getDurum())) {
            throw new IllegalStateException(
                    "Yalnızca bekleyen staj başvuruları iptal edilebilir."
            );
        }

        basvuru.setDurum(IPTAL_EDILDI);

        return stajBasvurusuRepository.save(basvuru);
    }

    private String ogrenciyiKontrolEt(
            String ogrenciNo
    ) {
        if (ogrenciNo == null || ogrenciNo.isBlank()) {
            throw new IllegalArgumentException(
                    "Öğrenci numarası boş olamaz."
            );
        }

        String temizOgrenciNo = ogrenciNo.trim();

        ogrenciRepository
                .findByOgrenciNo(temizOgrenciNo)
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Öğrenci bulunamadı: "
                                        + temizOgrenciNo
                        )
                );

        return temizOgrenciNo;
    }

    private String stajTurunuKontrolEt(
            String stajTuru
    ) {
        if (stajTuru == null || stajTuru.isBlank()) {
            throw new IllegalArgumentException(
                    "Staj türü boş olamaz."
            );
        }

        String temizStajTuru =
                stajTuru.trim().toUpperCase();

        if (!GECERLI_STAJ_TURLERI.contains(temizStajTuru)) {
            throw new IllegalArgumentException(
                    "Geçersiz staj türü."
            );
        }

        return temizStajTuru;
    }

    private String kurumAdiniKontrolEt(
            String kurumAdi
    ) {
        if (kurumAdi == null || kurumAdi.isBlank()) {
            throw new IllegalArgumentException(
                    "Kurum adı boş olamaz."
            );
        }

        String temizKurumAdi = kurumAdi.trim();

        if (temizKurumAdi.length() > 200) {
            throw new IllegalArgumentException(
                    "Kurum adı en fazla 200 karakter olabilir."
            );
        }

        return temizKurumAdi;
    }

    private void tarihleriKontrolEt(
            java.time.LocalDate baslangicTarihi,
            java.time.LocalDate bitisTarihi
    ) {
        if (baslangicTarihi == null || bitisTarihi == null) {
            throw new IllegalArgumentException(
                    "Başlangıç ve bitiş tarihleri boş olamaz."
            );
        }

        if (bitisTarihi.isBefore(baslangicTarihi)) {
            throw new IllegalArgumentException(
                    "Bitiş tarihi başlangıç tarihinden önce olamaz."
            );
        }
    }

    private void isGununuKontrolEt(
            Integer isGunu
    ) {
        if (isGunu == null) {
            throw new IllegalArgumentException(
                    "İş günü sayısı boş olamaz."
            );
        }

        if (isGunu < 1 || isGunu > 120) {
            throw new IllegalArgumentException(
                    "İş günü sayısı 1 ile 120 arasında olmalıdır."
            );
        }
    }

    private String aciklamayiTemizle(
            String aciklama
    ) {
        if (aciklama == null || aciklama.isBlank()) {
            return null;
        }

        String temizAciklama = aciklama.trim();

        if (temizAciklama.length() > 500) {
            throw new IllegalArgumentException(
                    "Açıklama en fazla 500 karakter olabilir."
            );
        }

        return temizAciklama;
    }
}