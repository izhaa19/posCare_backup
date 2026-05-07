import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import 'VaccineHistoryResponse.dart';
import 'VaccineHistoryAdapter.dart';

/// ImunisasiFragment — versi tanpa tombol back, digunakan sebagai tab di HomeActivity.
/// Berbeda dengan VaccineHistoryFragment yang punya tombol back ke DataAnak.
class ImunisasiFragment extends StatefulWidget {
  final String? childId;
  const ImunisasiFragment({super.key, this.childId});

  @override
  State<ImunisasiFragment> createState() => _ImunisasiFragmentState();
}

class _ImunisasiFragmentState extends State<ImunisasiFragment> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();
  List<VaccineRecord> _historyList = [];
  bool _loading = true;
  String? _message;

  String? _currentChildId;

  @override
  void initState() {
    super.initState();
    _currentChildId = widget.childId ?? _session.getActiveChildId();
    _fetchVaccineHistory();
  }

  @override
  void didUpdateWidget(ImunisasiFragment oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newChildId = widget.childId ?? _session.getActiveChildId();
    // Fetch ulang kalau childId berubah
    if (newChildId != _currentChildId && newChildId != null) {
      _currentChildId = newChildId;
      _fetchVaccineHistory();
    }
  }

  Future<void> _fetchVaccineHistory() async {
    final childId = _currentChildId ?? _session.getActiveChildId();

    if (childId == null || childId.isEmpty) {
      setState(() {
        _loading = false;
        _message = 'ID Balita tidak ditemukan. Mohon pilih balita aktif.';
      });
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await _api.getVaccineHistory(childId);
      final body = VaccineHistoryResponse.fromJson(response.data);
      if (body.success) {
        setState(() {
          _historyList = body.data;
          _message = body.data.isEmpty
              ? 'Balita ini belum memiliki riwayat imunisasi tercatat.'
              : null;
        });
      } else {
        setState(() => _message = 'Gagal memuat data: ${body.message}');
      }
    } catch (e) {
      setState(() => _message = 'Koneksi gagal. Cek internet Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildEmptyState() {
    final isNoChild = _message != null &&
        (_message!.contains('aktif') || _message!.contains('ID Balita'));
    final isError = _message != null &&
        (_message!.contains('Koneksi') || _message!.contains('Gagal'));

    if (isError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.wifi_off_outlined, size: 64, color: Colors.orange),
              ),
              const SizedBox(height: 20),
              const Text('Gagal Memuat Data',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'Tidak dapat terhubung ke server. Periksa koneksi internet Anda dan tarik ke bawah untuk mencoba lagi.',
                style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _fetchVaccineHistory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isNoChild ? Icons.child_care : Icons.vaccines_outlined,
                size: 64,
                color: const Color(0xFF1565C0),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isNoChild ? 'Belum Ada Balita Aktif' : 'Belum Ada Riwayat Imunisasi',
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isNoChild
                  ? 'Pilih balita terlebih dahulu di menu Data Balita untuk melihat riwayat imunisasi.'
                  : 'Riwayat imunisasi balita ini belum tercatat. Hubungi petugas posyandu untuk mencatat imunisasi.',
              style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Imunisasi'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchVaccineHistory,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _message != null
              ? RefreshIndicator(
                  onRefresh: _fetchVaccineHistory,
                  child: ListView(
                    children: [
                      const SizedBox(height: 80),
                      _buildEmptyState(),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchVaccineHistory,
                  child: ListView.builder(
                    itemCount: _historyList.length,
                    itemBuilder: (ctx, i) =>
                        VaccineHistoryAdapter(record: _historyList[i]),
                  ),
                ),
    );
  }
}
