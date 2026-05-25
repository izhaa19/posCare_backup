import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import 'VaccineHistoryResponse.dart';
import 'VaccineHistoryAdapter.dart';

/// ImunisasiFragment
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

  // Daftar anak untuk selector
  List<Map<String, dynamic>> _children = [];
  String? _selectedChildId;
  String? _selectedChildName;

  @override
  void initState() {
    super.initState();
    _selectedChildId = widget.childId ?? _session.getActiveChildId();
    _loadChildrenThenHistory();
  }

  @override
  void didUpdateWidget(ImunisasiFragment oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newChildId = widget.childId ?? _session.getActiveChildId();
    if (newChildId != _selectedChildId && newChildId != null) {
      setState(() => _selectedChildId = newChildId);
      _fetchVaccineHistory(_selectedChildId!);
    }
  }

  Future<void> _loadChildrenThenHistory() async {
    setState(() { _loading = true; _message = null; });
    try {
      final userId = _session.getUserId().toString();
      final res = await _api.getChildrenByUser(userId);
      final body = res.data;
      if (body['success'] == true && body['data'] != null) {
        final list = (body['data'] as List)
            .map((e) => {'id': e['id'].toString(), 'nama': e['nama_anak'] ?? 'Anak'})
            .toList();
        setState(() => _children = list.cast<Map<String, dynamic>>());

        if (list.isEmpty) {
          // Tidak punya data balita — tampilkan empty state, bukan error
          setState(() { _loading = false; _message = 'Tidak ada data balita terdaftar.'; });
          return;
        }

        // Set child aktif
        if (_selectedChildId == null || _selectedChildId!.isEmpty) {
          _selectedChildId = list.first['id'];
          await _session.setActiveChildId(_selectedChildId);
        }

        final selected = _children.firstWhere(
          (c) => c['id'] == _selectedChildId,
          orElse: () => _children.first,
        );
        _selectedChildName = selected['nama'];
        _selectedChildId = selected['id'];

        await _fetchVaccineHistory(_selectedChildId!);
      } else {
        // Response gagal — cek apakah unauthorized atau error lain
        final msg = (body['message'] ?? '').toString().toLowerCase();
        if (msg.contains('unauthorized') || msg.contains('role')) {
          // Tidak punya akses — tampilkan empty state
          setState(() { _loading = false; _message = 'Tidak ada data balita terdaftar.'; });
        } else {
          setState(() { _loading = false; _message = 'Koneksi gagal. Cek internet Anda.'; });
        }
      }
    } catch (_) {
      setState(() { _loading = false; _message = 'Koneksi gagal. Cek internet Anda.'; });
    }
  }

  Future<void> _fetchVaccineHistory(String childId) async {
    setState(() {
      _loading = true;
      _message = null;
    });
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

  void _onChildChanged(String? newId) async {
    if (newId == null || newId == _selectedChildId) return;
    final selected = _children.firstWhere((c) => c['id'] == newId, orElse: () => {'id': newId, 'nama': ''});
    setState(() {
      _selectedChildId = newId;
      _selectedChildName = selected['nama'];
    });
    await _session.setActiveChildId(newId);
    await _fetchVaccineHistory(newId);
  }

  Widget _buildChildSelector() {
    if (_children.length <= 1) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1565C0).withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.child_care, color: Color(0xFF1565C0), size: 20),
          const SizedBox(width: 8),
          const Text('Balita:', style: TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedChildId,
                isExpanded: true,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A237E)),
                items: _children.map((c) => DropdownMenuItem<String>(
                  value: c['id'] as String,
                  child: Text(c['nama'] as String, overflow: TextOverflow.ellipsis),
                )).toList(),
                onChanged: _onChildChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isNoChild = _message != null &&
        (_message!.contains('terdaftar') || _message!.contains('aktif') || _message!.contains('ID Balita'));
    final isError = _message != null &&
        (_message!.contains('Koneksi') || _message!.contains('Gagal') || _message!.contains('gagal'));
    final isNoHistory = !isNoChild && !isError;

    if (isError) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.wifi_off_outlined, size: 40, color: Colors.orange),
              ),
              const SizedBox(height: 16),
              const Text('Gagal Memuat Data',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'Tidak dapat terhubung ke server. Periksa koneksi internet Anda dan tarik ke bawah untuk mencoba lagi.',
                style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _fetchVaccineHistory(_selectedChildId ?? ''),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isNoChild ? Icons.child_care_outlined : Icons.vaccines_outlined,
                color: const Color(0xFF1565C0),
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isNoChild ? 'Belum Ada Data Balita' : 'Belum Ada Riwayat Imunisasi',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF1E3A5F)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isNoChild
                        ? 'Data balita yang terdaftar akan muncul di sini. Hubungi kader posyandu untuk mendaftarkan balita Anda.'
                        : 'Riwayat imunisasi balita ini belum tercatat. Hubungi petugas posyandu untuk mencatat imunisasi.',
                    style: const TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
                  ),
                ],
              ),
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
            onPressed: () => _loadChildrenThenHistory(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildChildSelector(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _message != null
                    ? RefreshIndicator(
                        onRefresh: _loadChildrenThenHistory,
                        child: ListView(children: [
                          _buildEmptyState(),
                        ]),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadChildrenThenHistory,
                        child: ListView.builder(
                          itemCount: _historyList.length,
                          itemBuilder: (ctx, i) => VaccineHistoryAdapter(record: _historyList[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
