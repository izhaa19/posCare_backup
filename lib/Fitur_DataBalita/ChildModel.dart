class ChildModel {
  final int childId;
  final String noRegistrasi;
  final String nikAnak;
  String name;
  final String dob;
  final String gender;
  final String namaIbu;
  final String nikIbu;
  final int umurBulan;
  final String bb;
  final String tb;
  final String headCircumference;
  final String nutritionStatus;
  final String tglUkurTerakhir;

  ChildModel({
    required this.childId,
    required this.noRegistrasi,
    required this.nikAnak,
    required this.name,
    required this.dob,
    required this.gender,
    required this.namaIbu,
    required this.nikIbu,
    required this.umurBulan,
    required this.bb,
    required this.tb,
    required this.headCircumference,
    required this.nutritionStatus,
    required this.tglUkurTerakhir,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) => ChildModel(
        childId: json['id'] ?? 0,
        noRegistrasi: json['no_registrasi'] ?? '',
        nikAnak: json['nik_anak'] ?? '',
        name: json['nama_anak'] ?? '',
        dob: json['tanggal_lahir'] ?? '',
        gender: json['jenis_kelamin'] ?? '',
        namaIbu: json['nama_ibu'] ?? '',
        nikIbu: json['nik_ibu'] ?? '',
        umurBulan: json['umur_bulan'] ?? 0,
        // Laravel kirim 'berat_badan', PHP lama kirim 'bb'
        bb: (json['berat_badan'] ?? json['bb'])?.toString() ?? '0',
        // Laravel kirim 'tinggi_badan', PHP lama kirim 'tb'
        tb: (json['tinggi_badan'] ?? json['tb'])?.toString() ?? '0',
        headCircumference: (json['lingkar_kepala'])?.toString() ?? '0',
        nutritionStatus: json['status_gizi'] ?? 'Belum diukur',
        // Laravel kirim 'tanggal_penimbangan_terakhir', PHP lama kirim 'tgl_ukur_terakhir'
        tglUkurTerakhir: json['tanggal_penimbangan_terakhir'] ?? json['tgl_ukur_terakhir'] ?? '',
      );

  String getGenderDisplay() {
    if (gender.toUpperCase() == 'L') return 'Laki-laki';
    if (gender.toUpperCase() == 'P') return 'Perempuan';
    return gender;
  }

  double get bbValue => double.tryParse(bb) ?? 0.0;
  double get tbValue => double.tryParse(tb) ?? 0.0;
  double get lkValue => double.tryParse(headCircumference) ?? 0.0;

  String get bbFormatted => bbValue.toStringAsFixed(1);
  String get tbFormatted => tbValue.toStringAsFixed(1);
  String get lkFormatted => lkValue.toStringAsFixed(1);
}
