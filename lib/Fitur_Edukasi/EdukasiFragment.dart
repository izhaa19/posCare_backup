import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import '../ApiService.dart';
import '../utils/EmptyStateWidget.dart';
import '../utils/SkeletonWidget.dart';
import 'EdukasiModel.dart';
import 'EdukasiListResponse.dart';
import 'EdukasiAdapter.dart';
import 'EdukasiDetailActivity.dart';

class EdukasiFragment extends StatefulWidget {
  final bool isLansiaMode;
  const EdukasiFragment({super.key, this.isLansiaMode = false});

  @override
  State<EdukasiFragment> createState() => _EdukasiFragmentState();
}

class _EdukasiFragmentState extends State<EdukasiFragment> {
  final _api = ApiService();
  List<EdukasiModel> _articles = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadArticleData();
  }

  Future<void> _loadArticleData() async {
    setState(() { _loading = true; _error = null; });
    try {
      final Response response;
      if (widget.isLansiaMode) {
        response = await _api.getEdukasiLansia();
      } else {
        response = await _api.getArticleList(layanan: 'balita');
      }
      final body = EdukasiListResponse.fromJson(response.data);
      if (body.success) {
        setState(() => _articles = body.articles);
      } else {
        setState(() => _error = 'Gagal memuat artikel: ${body.message}');
      }
    } catch (e) {
      debugPrint('EDUKASI ERROR: $e');
      setState(() => _error = 'Koneksi gagal: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onArticleClick(EdukasiModel article) async {
    final platform = article.platform.toLowerCase();
    final url = article.contentUrl;

    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link tidak valid.')));
      return;
    }

    if (platform == 'youtube' || platform == 'tiktok') {
      final uri = Uri.parse(url);
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        // fallback ke browser
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } else {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => EdukasiDetailActivity(articleId: article.idArticle)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edukasi'),
        backgroundColor: widget.isLansiaMode
            ? const Color(0xFF10B981)
            : const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadArticleData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? ListView.builder(
              itemCount: 4,
              itemBuilder: (_, __) => const SkeletonArticleCard(),
            )
          : _error != null
              ? RefreshIndicator(
                  onRefresh: _loadArticleData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8)],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.wifi_off_outlined,
                                  color: Colors.orange, size: 36),
                            ),
                            const SizedBox(height: 14),
                            const Text('Gagal Memuat Data',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF1E3A5F))),
                            const SizedBox(height: 6),
                            const Text(
                              'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey, height: 1.4),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: _loadArticleData,
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Coba Lagi'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : _articles.isEmpty
                  ? RefreshIndicator(
                      onRefresh: _loadArticleData,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 8)],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: (widget.isLansiaMode
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFF1565C0))
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.menu_book_outlined,
                                      color: widget.isLansiaMode
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFF1565C0),
                                      size: 28),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Belum Ada Artikel',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                              color: Color(0xFF1E3A5F))),
                                      SizedBox(height: 4),
                                      Text(
                                        'Artikel edukasi akan muncul di sini setelah admin menambahkan konten.',
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                            height: 1.4),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadArticleData,
                      child: ListView.builder(
                        itemCount: _articles.length,
                        itemBuilder: (ctx, i) => EdukasiAdapter(
                          article: _articles[i],
                          onTap: () => _onArticleClick(_articles[i]),
                        ),
                      ),
                    ),
    );
  }
}
