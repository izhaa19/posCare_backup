class PertumbuhanStandardData {
  final int ageInMonths;
  final double weightKg;

  PertumbuhanStandardData({required this.ageInMonths, required this.weightKg});

  factory PertumbuhanStandardData.fromJson(Map<String, dynamic> json) =>
      PertumbuhanStandardData(
        ageInMonths: json['usia_bulan'] ?? 0,
        weightKg: double.tryParse(json['berat_badan_kg']?.toString() ?? '0') ?? 0.0,
      );
}
