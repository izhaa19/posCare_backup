class PengukuranHistory {
  final String idPengukuran;
  final String tanggalUkur;
  final String tanggalFormat;
  final String bbString;
  final String tbString;
  final String lkString;
  final String statusGizi;
  double ageInMonths;

  PengukuranHistory({
    required this.idPengukuran,
    required this.tanggalUkur,
    required this.tanggalFormat,
    required this.bbString,
    required this.tbString,
    required this.lkString,
    required this.statusGizi,
    this.ageInMonths = 0.0,
  });

  factory PengukuranHistory.fromJson(Map<String, dynamic> json) => PengukuranHistory(
        idPengukuran: json['id_pengukuran']?.toString() ?? '',
        tanggalUkur: json['tanggal_ukur'] ?? '',
        tanggalFormat: json['tanggal_format'] ?? '',
        bbString: json['bb']?.toString() ?? '0',
        tbString: json['tb']?.toString() ?? '0',
        lkString: json['lingkar_kepala']?.toString() ?? '0',
        statusGizi: json['status_gizi'] ?? '',
      );

  double get bb => double.tryParse(bbString) ?? 0.0;
  double get tb => double.tryParse(tbString) ?? 0.0;
  double get lk => double.tryParse(lkString) ?? 0.0;
}
