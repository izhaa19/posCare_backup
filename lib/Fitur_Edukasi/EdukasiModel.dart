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
        // Laravel kirim 'id', PHP lama kirim 'id_edukasi'
        idArticle: int.tryParse((json['id'] ?? json['id_edukasi'])?.toString() ?? '0') ?? 0,
        // Laravel kirim 'title', PHP lama kirim 'judul'
        judul: json['title'] ?? json['judul'] ?? '',
        kontenSingkat: json['konten_singkat'] ?? '',
        tanggalPublikasi: json['tanggal_publikasi'] ?? '',
        // Laravel kirim 'thumbnail', PHP lama kirim 'url_gambar'
        urlGambar: json['thumbnail'] ?? json['url_gambar'] ?? '',
        platform: json['platform'] ?? '',
        // Laravel kirim 'url' atau 'tautan'
        contentUrl: json['url'] ?? json['tautan'] ?? '',
      );
}
