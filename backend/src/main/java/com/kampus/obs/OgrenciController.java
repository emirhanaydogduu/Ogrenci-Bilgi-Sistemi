package com.kampus.obs;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.*;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;

@RestController
@CrossOrigin(origins = "*")
public class OgrenciController {

    @Autowired
    private NotRepository notRepository;

    // 1. GERÇEK VERİTABANINDAN ÇEKEN API
    @GetMapping("/api/ogrenci/notlar")
    public Map<String, Object> getOgrenciNotlari() {
        Map<String, Object> response = new HashMap<>();
        
        // Veritabanından 20231024050 numaralı öğrencinin tüm notlarını çek
        List<NotKaydi> veritabanindakiNotlar = notRepository.findByOgrenciNo("20231024050");

        Map<String, String> ogrenci = new HashMap<>();
        ogrenci.put("ad", "Ahmet Yılmaz");
        ogrenci.put("no", "20231024050");
        response.put("ogrenci", ogrenci);

        // Veritabanından gelen satırları Dönem/Ders formatına grupluyoruz
        Map<String, List<Map<String, Object>>> donemHaritasi = new LinkedHashMap<>();
        Map<String, Boolean> donemAktiflik = new HashMap<>();

        for (NotKaydi kayit : veritabanindakiNotlar) {
            String donem = kayit.getDonemAdi();
            donemHaritasi.putIfAbsent(donem, new ArrayList<>());
            donemAktiflik.put(donem, kayit.isAktifDonem());

            Map<String, Object> ders = new HashMap<>();
            ders.put("kod", kayit.getDersKodu());
            ders.put("ad", kayit.getDersAdi());
            ders.put("kredi", kayit.getKredi());
            ders.put("vize", kayit.getVize());
            ders.put("finalNotu", kayit.getFinalNotu());
            ders.put("harfKesen", kayit.getHarfKesen());
            
            donemHaritasi.get(donem).add(ders);
        }

        List<Map<String, Object>> donemlerListesi = new ArrayList<>();
        for (String donemAdi : donemHaritasi.keySet()) {
            Map<String, Object> donemObj = new HashMap<>();
            donemObj.put("ad", donemAdi);
            donemObj.put("aktifMi", donemAktiflik.get(donemAdi));
            donemObj.put("dersler", donemHaritasi.get(donemAdi));
            donemlerListesi.add(donemObj);
        }

        response.put("donemler", donemlerListesi);
        return response;
    }

    // 2. VERİTABANINA GERÇEK VERİ EKLEME TETİKLEYİCİSİ
    @GetMapping("/api/veritabani/doldur")
    public String veritabaniniDoldur() {
        if (notRepository.count() == 0) {
            kayitEkle("20231024050", "1. Yarıyıl (Güz)", false, "CENG101", "Programlama Temelleri", 4, 90, 95, "AA");
            kayitEkle("20231024050", "1. Yarıyıl (Güz)", false, "MATH101", "Matematik I", 4, 70, 80, "BB");
            kayitEkle("20231024050", "4. Yarıyıl (Bahar)", true, "CENG202", "Mobil Programlama", 4, 85, 90, null);
            kayitEkle("20231024050", "4. Yarıyıl (Bahar)", true, "CENG204", "Veritabanı Yönetimi", 4, 75, 85, null);
            return "✅ Veritabanı başarıyla güncellendi.";
        }
        return "⚠️ Veritabanında zaten kayıtlar mevcut.";
    }

    private void kayitEkle(String no, String donem, boolean aktif, String kod, String ad, int kredi, double vize, double fin, String harf) {
        NotKaydi kayit = new NotKaydi();
        kayit.setOgrenciNo(no);
        kayit.setDonemAdi(donem);
        kayit.setAktifDonem(aktif);
        kayit.setDersKodu(kod);
        kayit.setDersAdi(ad);
        kayit.setKredi(kredi);
        kayit.setVize(vize);
        kayit.setFinalNotu(fin);
        kayit.setHarfKesen(harf);
        notRepository.save(kayit);
    }
    // 3. YENİ DERS/NOT EKLEME API'Sİ (FLUTTER'DAN GELEN VERİYİ YAKALAR)
    @PostMapping("/api/ogrenci/not-ekle")
    public String yeniNotEkle(@RequestBody NotKaydi yeniNot) {
        
        // Güvenlik: Eğer Flutter'dan öğrenci numarası gelmezse, varsayılan Ahmet'in numarasını ata
        if (yeniNot.getOgrenciNo() == null || yeniNot.getOgrenciNo().isEmpty()) {
            yeniNot.setOgrenciNo("20231024050"); 
        }
        
        // Gelen paketi doğrudan PostgreSQL kasasına kaydet
        notRepository.save(yeniNot);
        
        return "✅ Ders başarıyla veritabanına eklendi!";
    }
}