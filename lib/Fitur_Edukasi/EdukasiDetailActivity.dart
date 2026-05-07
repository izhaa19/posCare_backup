import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../ApiService.dart';
import 'EdukasiDetailModel.dart';
import 'EdukasiDetailResponse.dart';

class EdukasiDetailActivity extends StatefulWidget {
  final int articleId;
  const EdukasiDetailActivity({super.key, required this.articleId});

  @override
  State<EdukasiDetailActivity> createState() => _EdukasiDetailActivityState();
}

class _EdukasiDetailActivityState extends State<EdukasiDetailActivity> {
  final _api = ApiService();
  EdukasiDetailModel? _article;
  bool _loading = true;
  WebViewController? _webController;

  @override
  void initState() {
    super.initState();
    _fetchArticleDetail();
  }

  Future<void> _fetchArticleDetail() async {
    try {
      final response = await _api.getArticleDetail(widget.articleId);
      final body = EdukasiDetailResponse.fromJson(response.data);
      if (body.success && body.article != null) {
        final article = body.article!;
        final platform = article.platform.toLowerCase();

        if (platform == 'youtube' || platform == 'tiktok') {
          final uri = Uri.parse(article.contentUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
          if (mounted) Navigator.pop(context);
          return;
        }

        if (platform == 'article' && article.contentUrl.isNotEmpty) {
          _webController = WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..loadRequest(Uri.parse(article.contentUrl));
        }

        setState(() => _article = article);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat artikel: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Edukasi'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _article == null
              ? const Center(child: Text('Artikel tidak ditemukan.'))
              : _webController != null
                  ? WebViewWidget(controller: _webController!)
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_article!.judul,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Dipublikasikan: ${_article!.tanggalPublikasi}',
                              style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 12),
                          if (_article!.urlGambar.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: _article!.urlGambar,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => const SizedBox.shrink(),
                              ),
                            ),
                          const SizedBox(height: 12),
                          Text(_article!.kontenLengkap,
                              style: const TextStyle(fontSize: 14, height: 1.6)),
                        ],
                      ),
                    ),
    );
  }
}
