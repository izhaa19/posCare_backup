class VaccineRecord {
  final String imunisasiId;
  final String tanggal;
  final int umurBulan;
  final String namaVaksin;
  final int usiaStandarBulan;
  final String keterangan;

  VaccineRecord({
    required this.imunisasiId,
    required this.tanggal,
    required this.umurBulan,
    required this.namaVaksin,
    required this.usiaStandarBulan,
    required this.keterangan,
  });

  factory VaccineRecord.fromJson(Map<String, dynamic> json) => VaccineRecord(
        imunisasiId: json['imunisasi_id']?.toString() ?? '',
        tanggal: json['tanggal'] ?? '',
        umurBulan: json['umur_bulan'] ?? 0,
        namaVaksin: json['nama_vaksin'] ?? '',
        usiaStandarBulan: json['usia_standar_bulan'] ?? 0,
        keterangan: json['keterangan'] ?? '',
      );
}

class VaccineHistoryResponse {
  final bool success;
  final String message;
  final List<VaccineRecord> data;

  VaccineHistoryResponse({required this.success, required this.message, required this.data});

  factory VaccineHistoryResponse.fromJson(Map<String, dynamic> json) =>
      VaccineHistoryResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: (json['data'] as List<dynamic>?)
                ?.map((e) => VaccineRecord.fromJson(e))
                .toList() ??
            [],
      );
}
