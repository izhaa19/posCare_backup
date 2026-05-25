class KunjunganLansia {
  final int id;
  final int lansiaId;
  final String tanggalKunjungan;
  final double? beratBadan;
  final double? tinggiBadan;
  final String? tekananDarah;
  final String? statusTensi;
  final double? gulaDarah;
  final String? statusGula;
  final double? kolesterol;
  final String? statusKolesterol;
  final double? asamUrat;
  final String? statusAsamUrat;
  final bool adaKeluhan;
  final String? keluhan;
  final String? catatanBidan;
  final List<String> obatDiberikan;
  final List<String> vitaminDiberikan;

  KunjunganLansia({
    required this.id,
    required this.lansiaId,
    required this.tanggalKunjungan,
    this.beratBadan,
    this.tinggiBadan,
    this.tekananDarah,
    this.statusTensi,
    this.gulaDarah,
    this.statusGula,
    this.kolesterol,
    this.statusKolesterol,
    this.asamUrat,
    this.statusAsamUrat,
    required this.adaKeluhan,
    this.keluhan,
    this.catatanBidan,
    this.obatDiberikan = const [],
    this.vitaminDiberikan = const [],
  });

  factory KunjunganLansia.fromJson(Map<String, dynamic> json) => KunjunganLansia(
        id: json['id'] ?? 0,
        lansiaId: json['lansia_id'] ?? 0,
        tanggalKunjungan: json['tanggal_kunjungan'] ?? '',
        beratBadan: json['berat_badan'] != null
            ? double.tryParse(json['berat_badan'].toString())
            : null,
        tinggiBadan: json['tinggi_badan'] != null
            ? double.tryParse(json['tinggi_badan'].toString())
            : null,
        tekananDarah: json['tekanan_darah'],
        statusTensi: json['status_tensi'],
        gulaDarah: json['gula_darah'] != null
            ? double.tryParse(json['gula_darah'].toString())
            : null,
        statusGula: json['status_gula'],
        kolesterol: json['kolesterol'] != null
            ? double.tryParse(json['kolesterol'].toString())
            : null,
        statusKolesterol: json['status_kolesterol'],
        asamUrat: json['asam_urat'] != null
            ? double.tryParse(json['asam_urat'].toString())
            : null,
        statusAsamUrat: json['status_asam_urat'],
        adaKeluhan: (json['ada_keluhan'] ?? 0) == 1,
        keluhan: json['keluhan'],
        catatanBidan: json['catatan_bidan'],
        obatDiberikan: json['obat_diberikan'] != null
            ? List<String>.from(json['obat_diberikan'])
            : [],
        vitaminDiberikan: json['vitamin_diberikan'] != null
            ? List<String>.from(json['vitamin_diberikan'])
            : [],
      );

  String getStatusTensiDisplay() {
    switch (statusTensi) {
      case 'normal': return 'Normal';
      case 'prehipertensi': return 'Prehipertensi';
      case 'hipertensi1': return 'Hipertensi Tk.1';
      case 'hipertensi2': return 'Hipertensi Tk.2';
      default: return '-';
    }
  }

  String getStatusGulaDisplay() {
    switch (statusGula) {
      case 'normal': return 'Normal';
      case 'rendah': return 'Rendah';
      case 'tinggi': return 'Tinggi';
      case 'sangat_tinggi': return 'Sangat Tinggi';
      default: return '-';
    }
  }

  String getStatusKolesterolDisplay() {
    switch (statusKolesterol) {
      case 'normal': return 'Normal';
      case 'batas': return 'Batas';
      case 'tinggi': return 'Tinggi';
      default: return statusKolesterol ?? '-';
    }
  }

  String getStatusAsamUratDisplay() {
    switch (statusAsamUrat) {
      case 'normal': return 'Normal';
      case 'tinggi': return 'Tinggi';
      default: return statusAsamUrat ?? '-';
    }
  }
}
