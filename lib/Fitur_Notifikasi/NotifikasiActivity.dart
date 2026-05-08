import 'package:flutter/material.dart';
import '../ApiService.dart';

class NotifikasiActivity extends StatefulWidget {
  const NotifikasiActivity({super.key});

  @override
  State<NotifikasiActivity> createState() => _NotifikasiActivityState();
}

class _NotifikasiActivityState extends State<NotifikasiActivity> {
  final _api = ApiService();
  List<Map<String, dynamic>> _notifList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifikasi();
    // Tandai semua sudah dibaca saat halaman dibuka
    _api.markReadNotifikasi();
  }

  Future<void> _fetchNotifikasi() async {
    setState(() => _loading = true);
    try {
      final response = await _api.getNotifikasi();
      final data = response.data;
      if (data['success'] == true) {
        setState(() {
          _notifList = List<Map<String, dynamic>>.from(data['data'] ?? []);
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  IconData _getIcon(String tipe) {
    if (tipe == 'imunisasi') return Icons.vaccines;
    return Icons.calendar_today;
  }

  Color _getColor(String tipe) {
    if (tipe == 'imunisasi') return const Color(0xFF1565C0);
    return const Color(0xFF43A047);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchNotifikasi,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text('Belum ada notifikasi',
                          style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchNotifikasi,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _notifList.length,
                    itemBuilder: (ctx, i) {
                      final notif = _notifList[i];
                      final tipe  = notif['tipe'] ?? 'jadwal';
                      final color = _getColor(tipe);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(_getIcon(tipe), color: color, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(notif['judul'] ?? '',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(notif['pesan'] ?? '',
                                        style: const TextStyle(
                                            fontSize: 13, color: Colors.black87, height: 1.4)),
                                    const SizedBox(height: 6),
                                    Text(notif['created_at'] ?? '',
                                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
