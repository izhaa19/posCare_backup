class ScheduleModel {
  final String id;
  final String namaKegiatan;
  final String jenisKegiatan;
  final String tanggal;
  final String waktuMulai;
  final String lokasi;
  final String status;
  final String keterangan;

  ScheduleModel({
    required this.id,
    required this.namaKegiatan,
    required this.jenisKegiatan,
    required this.tanggal,
    required this.waktuMulai,
    required this.lokasi,
    required this.status,
    required this.keterangan,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) => ScheduleModel(
        id: json['id']?.toString() ?? '',
        namaKegiatan: json['judul_kegiatan'] ?? json['nama_kegiatan'] ?? '',
        jenisKegiatan: json['jenis_kegiatan'] ?? '',
        tanggal: json['tanggal'] ?? json['tanggal_kegiatan'] ?? '',
        waktuMulai: json['waktu_mulai'] ?? '',
        lokasi: json['lokasi'] ?? '',
        status: json['status'] ?? '',
        keterangan: json['keterangan'] ?? '',
      );
}
