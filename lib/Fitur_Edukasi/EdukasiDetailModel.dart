class EdukasiDetailModel {
  final int idArticle;
  final String judul;
  final String platform;
  final String contentUrl;
  final String kontenLengkap;
  final String tanggalPublikasi;
  final String urlGambar;

  EdukasiDetailModel({
    required this.idArticle,
    required this.judul,
    required this.platform,
    required this.contentUrl,
    required this.kontenLengkap,
    required this.tanggalPublikasi,
    required this.urlGambar,
  });

  factory EdukasiDetailModel.fromJson(Map<String, dynamic> json) => EdukasiDetailModel(
        idArticle: json['id_edukasi'] ?? 0,
        judul: json['judul'] ?? '',
        platform: json['platform'] ?? '',
        contentUrl: json['url'] ?? '',
        kontenLengkap: json['konten_lengkap'] ?? '',
        tanggalPublikasi: json['tanggal_publikasi'] ?? '',
        urlGambar: json['url_gambar'] ?? '',
      );
}
