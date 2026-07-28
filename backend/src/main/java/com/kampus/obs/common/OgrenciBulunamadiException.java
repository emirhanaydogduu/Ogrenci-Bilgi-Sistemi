package com.kampus.obs.common;

public class OgrenciBulunamadiException extends RuntimeException {
    public OgrenciBulunamadiException(String ogrenciNo) {
        super(ogrenciNo + " numaralı öğrenci bulunamadı.");
    }
}
