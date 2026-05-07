class LansiaModel {
  final int id;
  final String nik;
  final String namaLengkap;
  final String jenisKelamin;
  final String tanggalLahir;
  final String tempatLahir;
  final String alamat;
  final String rtRw;
  final String noHp;
  final String namaWali;
  final String hubunganWali;
  final int? userId;

  LansiaModel({
    required this.id,
    required this.nik,
    required this.namaLengkap,
    required this.jenisKelamin,
    required this.tanggalLahir,
    required this.tempatLahir,
    required this.alamat,
    required this.rtRw,
    required this.noHp,
    required this.namaWali,
    required this.hubunganWali,
    this.userId,
  });

  factory LansiaModel.fromJson(Map<String, dynamic> json) => LansiaModel(
        id: json['id'] ?? 0,
        nik: json['nik'] ?? '',
        namaLengkap: json['nama_lengkap'] ?? '',
        jenisKelamin: json['jenis_kelamin'] ?? '',
        tanggalLahir: json['tanggal_lahir'] ?? '',
        tempatLahir: json['tempat_lahir'] ?? '',
        alamat: json['alamat'] ?? '',
        rtRw: json['rt_rw'] ?? '',
        noHp: json['no_hp'] ?? '',
        namaWali: json['nama_wali'] ?? '',
        hubunganWali: json['hubungan_wali'] ?? '',
        userId: json['user_id'],
      );

  String getGenderDisplay() =>
      jenisKelamin.toUpperCase() == 'L' ? 'Laki-laki' : 'Perempuan';

  int getUsia() {
    try {
      final lahir = DateTime.parse(tanggalLahir);
      final now = DateTime.now();
      int usia = now.year - lahir.year;
      if (now.month < lahir.month ||
          (now.month == lahir.month && now.day < lahir.day)) {
        usia--;
      }
      return usia;
    } catch (_) {
      return 0;
    }
  }
}
