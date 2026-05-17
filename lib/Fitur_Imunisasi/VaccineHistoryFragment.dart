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
        _message = 'Pilih Balita aktif untuk melihat riwayat imunisasi.';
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
                  child: ListView(children: [
                    const SizedBox(height: 80),
                    EmptyStateWidget(
                      icon: Icons.vaccines_outlined,
                      title: 'Belum Ada Riwayat Imunisasi',
                      subtitle: _message!,
                      iconColor: const Color(0xFF1565C0),
                    ),
                  ]),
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
