class EdukasiModel {
  final int idArticle;
  final String judul;
  final String kontenSingkat;
  final String tanggalPublikasi;
  final String urlGambar;
  final String platform;
  final String contentUrl;

  EdukasiModel({
    required this.idArticle,
    required this.judul,
    required this.kontenSingkat,
    required this.tanggalPublikasi,
    required this.urlGambar,
    required this.platform,
    required this.contentUrl,
  });

  factory EdukasiModel.fromJson(Map<String, dynamic> json) => EdukasiModel(
        idArticle: int.tryParse((json['id'] ?? json['id_edukasi'])?.toString() ?? '0') ?? 0,
        judul: json['title'] ?? json['judul'] ?? '',
        kontenSingkat: json['konten_singkat'] ?? json['deskripsi'] ?? '',
        tanggalPublikasi: json['tanggal_publikasi'] ?? json['created_at'] ?? '',
        urlGambar: json['thumbnail'] ?? json['url_gambar'] ?? '',
        platform: json['platform'] ?? '',
        contentUrl: json['url'] ?? json['tautan'] ?? '',
      );
}
