class SecilebilirDers {
  String kod;
  String ad;
  int akts;
  bool zorunluMu;
  String ogretimElemani;
  bool secildiMi;
  SecilebilirDers({
    required this.kod,
    required this.ad,
    required this.akts,
    required this.zorunluMu,
    required this.ogretimElemani,
    this.secildiMi = false,
  });
}
