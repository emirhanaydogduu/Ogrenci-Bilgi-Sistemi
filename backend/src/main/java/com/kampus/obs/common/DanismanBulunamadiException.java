package com.kampus.obs.common;
public class DanismanBulunamadiException extends RuntimeException {
    public DanismanBulunamadiException(String ogrenciNo) {
        super(ogrenciNo + " numaralı öğrenci için danışman atanmamış.");
    }
}
