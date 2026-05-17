import 'package:flutter/material.dart';
import 'LansiaModel.dart';
import 'LansiaListResponse.dart';
import 'LansiaAdapter.dart';
import 'LansiaDetailActivity.dart';
import 'LansiaColors.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../utils/SkeletonWidget.dart';
import '../utils/EmptyStateWidget.dart';

class LansiaFragment extends StatefulWidget {
  const LansiaFragment({super.key});

  @override
  State<LansiaFragment> createState() => _LansiaFragmentState();
}

class _LansiaFragmentState extends State<LansiaFragment> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();
  List<LansiaModel> _lansiaList = [];
  bool _loading = true;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _fetchLansia();
  }

  Future<void> _fetchLansia() async {
    setState(() { _loading = true; _isError = false; });
    try {
      final userId = _session.getUserId();
      final response = await _api.getLansiaByUser(userId);
      final body = LansiaListResponse.fromJson(response.data);
      if (body.success) {
        setState(() => _lansiaList = body.data);
      } else {
        setState(() => _isError = true);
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
                  child: ListView(children: [
                    const SizedBox(height: 80),
                    EmptyStateWidget(
                      icon: Icons.wifi_off_outlined,
                      title: 'Gagal Memuat Data',
                      subtitle: 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda dan tarik ke bawah untuk mencoba lagi.',
                      iconColor: Colors.orange,
                      buttonLabel: 'Coba Lagi',
                      onButtonTap: _fetchLansia,
                    ),
                  ]),
                )
              : _lansiaList.isEmpty
                  ? RefreshIndicator(
                      onRefresh: _fetchLansia,
                      child: ListView(children: [
                        const SizedBox(height: 80),
                        EmptyStateWidget(
                          icon: Icons.elderly_outlined,
                          title: 'Belum Ada Data Lansia',
                          subtitle: _session.getHasBalita()
                              ? 'Akun Anda terdaftar sebagai orang tua balita.\nData lansia akan muncul di sini jika kader posyandu mendaftarkan anggota keluarga lansia Anda.'
                              : 'Data lansia yang terdaftar akan muncul di sini.\nHubungi kader posyandu untuk mendaftarkan anggota keluarga lansia Anda.',
                          iconColor: LansiaColors.primary,
                          titleColor: LansiaColors.dark,
                        ),
                      ]),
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
