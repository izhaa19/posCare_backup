import 'package:flutter/material.dart';
import 'LansiaModel.dart';
import 'LansiaListResponse.dart';
import 'LansiaAdapter.dart';
import 'LansiaDetailActivity.dart';
import 'LansiaColors.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../utils/SkeletonWidget.dart';

class LansiaFragment extends StatefulWidget {
  const LansiaFragment({super.key});

  @override
  State<LansiaFragment> createState() => _LansiaFragmentState();
}

class _LansiaFragmentState extends State<LansiaFragment> {
  final _api     = ApiService();
  final _session = SessionManager.getInstance();
  List<LansiaModel> _lansiaList = [];
  bool _loading = true;
  bool _isError = false;
  bool _isEmpty = false;

  @override
  void initState() {
    super.initState();
    _fetchLansia();
  }

  Future<void> _fetchLansia() async {
    setState(() { _loading = true; _isError = false; _isEmpty = false; });
    try {
      final userId = _session.getUserId();
      final response = await _api.getLansiaByUser(userId);
      final body = LansiaListResponse.fromJson(response.data);
      if (body.success) {
        if (body.data.isEmpty) {
          setState(() { _lansiaList = []; _isEmpty = true; });
        } else {
          setState(() => _lansiaList = body.data);
        }
      } else {
        // Unauthorized atau tidak punya data — bukan error koneksi
        final msg = body.message.toLowerCase();
        if (msg.contains('unauthorized') || msg.contains('role') || msg.contains('tidak ditemukan')) {
          setState(() => _isEmpty = true);
        } else {
          setState(() => _isError = true);
        }
      }
    } catch (_) {
      setState(() => _isError = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LansiaColors.light,
      appBar: AppBar(
        title: const Text('Data Lansia'),
        backgroundColor: LansiaColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchLansia,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: 4,
              itemBuilder: (_, __) => const SkeletonChildCard(),
            )
          : _isError
              ? RefreshIndicator(
                  onRefresh: _fetchLansia,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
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
                                    color: LansiaColors.dark)),
                            const SizedBox(height: 6),
                            const Text(
                              'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey, height: 1.4),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: _fetchLansia,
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
              : _isEmpty
                  ? RefreshIndicator(
                      onRefresh: _fetchLansia,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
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
                                    color: LansiaColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.elderly_outlined,
                                      color: LansiaColors.primary, size: 28),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Belum Ada Data Lansia',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                              color: LansiaColors.dark)),
                                      const SizedBox(height: 4),
                                      Text(
                                        _session.getHasBalita()
                                            ? 'Anda terdaftar sebagai orang tua balita. Data lansia akan muncul jika kader mendaftarkan anggota keluarga lansia Anda.'
                                            : 'Data lansia yang terdaftar akan muncul di sini. Hubungi kader posyandu untuk mendaftarkan anggota keluarga lansia Anda.',
                                        style: const TextStyle(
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
                      onRefresh: _fetchLansia,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _lansiaList.length,
                        itemBuilder: (ctx, i) => LansiaAdapter(
                          lansia: _lansiaList[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LansiaDetailActivity(
                                  lansia: _lansiaList[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
    );
  }
}
