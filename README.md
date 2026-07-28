
# Kampüs OBS

Flutter, Spring Boot ve PostgreSQL kullanılarak geliştirilen mobil öğrenci bilgi sistemi uygulamasıdır.

Projenin amacı; öğrencilerin not, müfredat, transkript, devamsızlık, sınav ve ders programı gibi akademik bilgilerine mobil uygulama üzerinden erişebilmesini sağlamaktır.

> Proje geliştirme aşamasındadır.

---

## Kullanılan Teknolojiler

### Mobil Uygulama

- Flutter
- Dart
- Provider
- HTTP
- Shared Preferences
- Material Design

### Backend

- Java
- Spring Boot
- Spring Web
- Spring Data JPA
- Hibernate
- Maven

### Veritabanı

- PostgreSQL

---

## Özellikler

- Öğrenci giriş ekranı
- Öğrenci profil bilgileri
- Dönem bazlı not listesi
- Dönem ortalaması hesaplama
- Genel not ortalaması hesaplama
- Müfredat görüntüleme
- Transkript görüntüleme
- Devamsızlık bilgileri
- Sınav takvimi
- Haftalık ders programı
- Akademik takvim
- Duyurular
- Ders değerlendirme anketleri
- Belge talepleri
- Staj başvuruları
- Kampüs kartı bilgileri
- Harç bilgileri
- Mezuniyet ilerleme durumu
- Açık ve koyu tema desteği

---

## Veritabanı Yapısı

Projede ders bilgileri tek bir `dersler` tablosunda tutulmaktadır.

Not, müfredat, sınav, devamsızlık ve ders programı kayıtları derslerle `ders_id` üzerinden ilişkilendirilmiştir.

Bu yapı sayesinde ders adı, ders kodu, kredi ve AKTS bilgilerinin farklı ekranlarda birbiriyle çelişmesi engellenmiştir.

Başlıca tablolar:

```text
dersler
ogrenciler
notlar
mufredat_dersleri
sinavlar
devamsizliklar
ders_programi
acilan_dersler
duyurular
anketler
akademik_takvim
staj_basvurulari
belge_talepleri
kampus_kartlari
