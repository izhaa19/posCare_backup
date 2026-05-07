import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = widget.isLansiaMode
          ? await _api.getLansiaEdukasi()
          : await _api.getArticleList();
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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Link tidak valid.')));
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
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  EdukasiDetailActivity(articleId: article.idArticle)));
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
                  child: ListView(children: [
                    const SizedBox(height: 80),
                    EmptyStateWidget(
                      icon: Icons.wifi_off_outlined,
                      title: 'Gagal Memuat Data',
                      subtitle:
                          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda dan tarik ke bawah untuk mencoba lagi.',
                      iconColor: Colors.orange,
                      buttonLabel: 'Coba Lagi',
                      onButtonTap: _loadArticleData,
                    ),
                  ]),
                )
              : _articles.isEmpty
                  ? RefreshIndicator(
                      onRefresh: _loadArticleData,
                      child: ListView(children: [
                        const SizedBox(height: 80),
                        const EmptyStateWidget(
                          icon: Icons.menu_book_outlined,
                          title: 'Belum Ada Artikel',
                          subtitle:
                              'Artikel edukasi akan muncul di sini setelah admin menambahkan konten.',
                        ),
                      ]),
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
