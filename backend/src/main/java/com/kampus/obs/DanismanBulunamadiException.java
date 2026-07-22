package com.kampus.obs;
public class DanismanBulunamadiException extends RuntimeException {
    public DanismanBulunamadiException(String ogrenciNo) {
        super(ogrenciNo + " numaralı öğrenci için danışman atanmamış.");
    }
}
