class NextVaccine {
  final String idVaksin;
  final String namaVaksin;
  final int usiaMinimalBulan;
  final int usiaMaksimalBulan;
  final String keteranganVaksin;

  NextVaccine({
    required this.idVaksin,
    required this.namaVaksin,
    required this.usiaMinimalBulan,
    required this.usiaMaksimalBulan,
    required this.keteranganVaksin,
  });

  factory NextVaccine.fromJson(Map<String, dynamic> json) => NextVaccine(
        idVaksin: json['id_vaksin']?.toString() ?? '',
        namaVaksin: json['nama_vaksin'] ?? '',
        usiaMinimalBulan: json['usia_minimal_bulan'] ?? 0,
        usiaMaksimalBulan: json['usia_maksimal_bulan'] ?? 0,
        keteranganVaksin: json['keterangan_vaksin'] ?? '',
      );
}

class VaccineResponse {
  final bool success;
  final String message;
  final NextVaccine? nextVaccine;

  VaccineResponse({required this.success, required this.message, this.nextVaccine});

  factory VaccineResponse.fromJson(Map<String, dynamic> json) => VaccineResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        nextVaccine: json['next_vaccine'] != null
            ? NextVaccine.fromJson(json['next_vaccine'])
            : null,
      );
}
