class VaccineItem {
  final String id;
  final String namaVaksin;
  final int usiaMinimalBulan;
  final int usiaMaksimalBulan;
  final String keterangan;

  VaccineItem({
    required this.id,
    required this.namaVaksin,
    required this.usiaMinimalBulan,
    required this.usiaMaksimalBulan,
    required this.keterangan,
  });

  factory VaccineItem.fromJson(Map<String, dynamic> json) => VaccineItem(
        id: json['id']?.toString() ?? '',
        namaVaksin: json['nama_vaksin'] ?? '',
        usiaMinimalBulan: json['usia_minimal_bulan'] ?? 0,
        usiaMaksimalBulan: json['usia_maksimal_bulan'] ?? 0,
        keterangan: json['keterangan'] ?? '',
      );
}
