import 'package:flutter/material.dart';
import '../ApiService.dart';

class NotifikasiActivity extends StatefulWidget {
  final bool isLansiaMode;
  const NotifikasiActivity({super.key, this.isLansiaMode = false});

  @override
  State<NotifikasiActivity> createState() => _NotifikasiActivityState();
}

class _NotifikasiActivityState extends State<NotifikasiActivity>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  late TabController _tabController;

  // Data per tab
  List<Map<String, dynamic>> _semuaList  = [];
  List<Map<String, dynamic>> _balitaList = [];
  List<Map<String, dynamic>> _lansiaList = [];

  bool _loading = true;

  // Warna tema
  Color get _themeColor =>
      widget.isLansiaMode ? const Color(0xFF10B981) : const Color(0xFF1565C0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Set tab awal sesuai mode
    _tabController.index = widget.isLansiaMode ? 2 : 0;
    _fetchAll();
    // Tandai semua sudah dibaca saat halaman dibuka
    _api.markReadNotifikasi();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.getNotifikasi(layanan: 'semua'),
        _api.getNotifikasi(layanan: 'balita'),
        _api.getNotifikasi(layanan: 'lansia'),
      ]);

      setState(() {
        _semuaList  = _parseList(results[0].data);
        _balitaList = _parseList(results[1].data);
        _lansiaList = _parseList(results[2].data);
      });
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  List<Map<String, dynamic>> _parseList(dynamic data) {
    if (data['success'] == true && data['data'] != null) {
      return List<Map<String, dynamic>>.from(data['data']);
    }
    return [];
  }

  IconData _getIcon(String tipe) {
    if (tipe == 'imunisasi') return Icons.vaccines;
    if (tipe == 'jadwal_lansia') return Icons.elderly;
    return Icons.calendar_today;
  }

  Color _getColor(String tipe) {
    if (tipe == 'imunisasi') return const Color(0xFF1565C0);
    if (tipe == 'jadwal_lansia') return const Color(0xFF10B981);
    return const Color(0xFF1565C0);
  }

  Widget _buildList(List<Map<String, dynamic>> list) {
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: _themeColor));
    }
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('Belum ada notifikasi',
                style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchAll,
      color: _themeColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: list.length,
        itemBuilder: (ctx, i) {
          final notif = list[i];
          final tipe  = notif['tipe'] ?? 'jadwal';
          final color = _getColor(tipe);
          final isRead = (notif['is_read'] ?? 1) == 1;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isRead ? Colors.white : color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: isRead
                  ? null
                  : Border.all(color: color.withValues(alpha: 0.3)),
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
                  // Icon dengan dot merah jika belum dibaca
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_getIcon(tipe), color: color, size: 22),
                      ),
                      if (!isRead)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notif['judul'] ?? '',
                            style: TextStyle(
                                fontWeight: isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                                fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(notif['pesan'] ?? '',
                            style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                                height: 1.4)),
                        const SizedBox(height: 6),
                        Text(notif['created_at'] ?? '',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: _themeColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAll,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.all_inbox, size: 16),
                  const SizedBox(width: 4),
                  Text('Semua (${_semuaList.length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.child_care, size: 16),
                  const SizedBox(width: 4),
                  Text('Balita (${_balitaList.length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.elderly, size: 16),
                  const SizedBox(width: 4),
                  Text('Lansia (${_lansiaList.length})'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(_semuaList),
          _buildList(_balitaList),
          _buildList(_lansiaList),
        ],
      ),
    );
  }
}
