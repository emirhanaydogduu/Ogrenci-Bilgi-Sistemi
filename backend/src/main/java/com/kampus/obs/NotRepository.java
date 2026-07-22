package com.kampus.obs;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface NotRepository extends JpaRepository<NotKaydi, Long> {
    // SQL yazmamıza gerek yok! Spring bu isme bakıp arka planda sorguyu kendi oluşturur:
    // "SELECT * FROM notlar WHERE ogrenci_no = ?"
    List<NotKaydi> findByOgrenciNo(String ogrenciNo);
}