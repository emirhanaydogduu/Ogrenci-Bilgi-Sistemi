package com.kampus.obs;

public class OgrenciBulunamadiException extends RuntimeException {
    public OgrenciBulunamadiException(String ogrenciNo) {
        super(ogrenciNo + " numaralı öğrenci bulunamadı.");
    }
}
