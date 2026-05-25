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
  final double? tinggiBadan;
  final double? beratBadan;
  final String? tekananDarah;
  final double? gulaDarah;
  final double? kolesterol;
  final double? asamUrat;
  final String? statusKesehatan;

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
    this.tinggiBadan,
    this.beratBadan,
    this.tekananDarah,
    this.gulaDarah,
    this.kolesterol,
    this.asamUrat,
    this.statusKesehatan,
  });

  factory LansiaModel.fromJson(Map<String, dynamic> json) => LansiaModel(
        id: json['id'] ?? 0,
        nik: json['nik_lansia'] ?? json['nik'] ?? '',
        namaLengkap: json['nama_lengkap'] ?? json['nama_lansia'] ?? '',
        jenisKelamin: json['jenis_kelamin'] ?? '',
        tanggalLahir: json['tgl_lahir'] ?? json['tanggal_lahir'] ?? '',
        tempatLahir: json['tempat_lahir'] ?? '',
        alamat: json['alamat_domisili'] ?? json['alamat'] ?? '',
        rtRw: json['rt_rw'] ?? '',
        noHp: json['hp_kontak_wali'] ?? json['no_hp'] ?? '',
        namaWali: json['nama_wali'] ?? '',
        hubunganWali: json['hubungan_wali'] ?? '',
        userId: json['user_id'],
        tinggiBadan: json['tinggi_badan'] != null
            ? double.tryParse(json['tinggi_badan'].toString())
            : null,
        beratBadan: json['berat_badan'] != null
            ? double.tryParse(json['berat_badan'].toString())
            : null,
        tekananDarah: json['tekanan_darah'],
        gulaDarah: json['gula_darah'] != null
            ? double.tryParse(json['gula_darah'].toString())
            : null,
        kolesterol: json['kolesterol'] != null
            ? double.tryParse(json['kolesterol'].toString())
            : null,
        asamUrat: json['asam_urat'] != null
            ? double.tryParse(json['asam_urat'].toString())
            : null,
        statusKesehatan: json['status_kesehatan'],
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
