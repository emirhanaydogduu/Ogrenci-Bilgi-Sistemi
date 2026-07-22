package com.kampus.obs;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class TestController {

    @GetMapping("/test")
    public String ilkTestMesaji() {
        return "Tebrikler! Java Spring Boot sunucun çalışıyor ve Flutter'a veri göndermeye hazır! 🚀";
    }
}