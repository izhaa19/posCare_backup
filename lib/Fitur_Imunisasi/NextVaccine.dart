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
        // Laravel kirim 'id', PHP lama kirim 'id_vaksin'
        idVaksin: (json['id'] ?? json['id_vaksin'])?.toString() ?? '',
        namaVaksin: json['nama_vaksin'] ?? '',
        usiaMinimalBulan: json['usia_minimal_bulan'] ?? 0,
        usiaMaksimalBulan: json['usia_maksimal_bulan'] ?? 0,
        // Laravel kirim 'keterangan', PHP lama kirim 'keterangan_vaksin'
        keteranganVaksin: json['keterangan'] ?? json['keterangan_vaksin'] ?? '',
      );
}

class VaccineResponse {
  final bool success;
  final String message;
  final NextVaccine? nextVaccine;

  VaccineResponse({required this.success, required this.message, this.nextVaccine});

  factory VaccineResponse.fromJson(Map<String, dynamic> json) {
    // Data bisa di root atau di dalam 'data'
    final data = json['data'] as Map<String, dynamic>?;

    // Laravel kirim 'nextVaccine' di dalam data, PHP lama kirim 'next_vaccine' di root
    final vaccineJson = data?['nextVaccine'] ?? json['nextVaccine'] ?? json['next_vaccine'];

    return VaccineResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      nextVaccine: vaccineJson != null ? NextVaccine.fromJson(vaccineJson) : null,
    );
  }
}
