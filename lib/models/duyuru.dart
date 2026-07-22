class Duyuru {
  String id;
  String baslik;
  String gonderen;
  String tarih;
  String icerik;
  bool okunduMu;
  Duyuru({
    required this.id,
    required this.baslik,
    required this.gonderen,
    required this.tarih,
    required this.icerik,
    this.okunduMu = false,
  });
}
