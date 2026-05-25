import 'package:flutter/material.dart';
import '../utils/EmptyStateWidget.dart';
import '../utils/SkeletonWidget.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import 'VaccineHistoryResponse.dart';
import 'VaccineHistoryAdapter.dart';

class VaccineHistoryFragment extends StatefulWidget {
  final String? childId;
  const VaccineHistoryFragment({super.key, this.childId});

  @override
  State<VaccineHistoryFragment> createState() => _VaccineHistoryFragmentState();
}

class _VaccineHistoryFragmentState extends State<VaccineHistoryFragment> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();
  List<VaccineRecord> _historyList = [];
  bool _loading = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    _fetchVaccineHistory();
  }

  Future<void> _fetchVaccineHistory() async {
    String? childId = widget.childId ?? _session.getActiveChildId();

    // Kalau belum ada active child, ambil anak pertama dari API
    if (childId == null || childId.isEmpty) {
      try {
        final userId = _session.getUserId().toString();
        final res = await _api.getChildrenByUser(userId);
        final body = res.data;
        if (body['success'] == true && body['data'] != null && (body['data'] as List).isNotEmpty) {
          childId = body['data'][0]['id'].toString();
          await _session.setActiveChildId(childId);
        }
      } catch (_) {}
    }

    if (childId == null || childId.isEmpty) {
      setState(() {
        _loading = false;
        _message = 'no_child'; // flag khusus: tidak punya balita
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
          _message = body.data.isEmpty ? 'Balita ini belum memiliki riwayat imunisasi tercatat.' : null;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Imunisasi'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? ListView.builder(
              itemCount: 5,
              itemBuilder: (_, __) => const SkeletonListCard(),
            )
          : _message != null
              ? RefreshIndicator(
                  onRefresh: _fetchVaccineHistory,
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
                        child: _message == 'no_child'
                            // Tidak punya balita — card info biru
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.child_care_outlined,
                                        color: Color(0xFF1565C0), size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Belum Ada Data Balita',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: Color(0xFF1E3A5F))),
                                        SizedBox(height: 4),
                                        Text(
                                          'Data balita yang terdaftar akan muncul di sini. Hubungi kader posyandu untuk mendaftarkan balita Anda.',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey,
                                              height: 1.4),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            // Error koneksi atau tidak ada riwayat
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.vaccines_outlined,
                                        color: Color(0xFF1565C0), size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Belum Ada Riwayat Imunisasi',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: Color(0xFF1E3A5F))),
                                        const SizedBox(height: 4),
                                        Text(
                                          _message!,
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
                  onRefresh: _fetchVaccineHistory,
                  child: ListView.builder(
                    itemCount: _historyList.length,
                    itemBuilder: (ctx, i) => VaccineHistoryAdapter(record: _historyList[i]),
                  ),
                ),
    );
  }
}
