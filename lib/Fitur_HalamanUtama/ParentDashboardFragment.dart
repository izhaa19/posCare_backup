import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../Fitur_DataBalita/ChildModel.dart';
import '../Fitur_DataBalita/ChildListResponse.dart';
import '../Fitur_DataBalita/ChildDetailActivity.dart';
import '../Fitur_Imunisasi/VaccineHistoryResponse.dart';
import '../Fitur_Imunisasi/AllVaccinesResponse.dart';
import '../Fitur_Notifikasi/NotifikasiActivity.dart';
import '../Fitur_Jadwal/ScheduleFragment.dart';
import '../utils/EmptyStateWidget.dart';
import 'package:fl_chart/fl_chart.dart';

class ParentDashboardFragment extends StatefulWidget {
  final String username;
  final Widget? switchWidget;
  const ParentDashboardFragment({super.key, required this.username, this.switchWidget});
  @override
  State<ParentDashboardFragment> createState() => _ParentDashboardFragmentState();
}

class _ParentDashboardFragmentState extends State<ParentDashboardFragment> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();

  List<ChildModel> _allChildren = [];
  List<ChildModel> _filteredChildren = [];
  String _searchQuery = '';
  bool _loadingChildren = true;
  bool _isErrorChildren = false;
  bool _isEmpty = false; // message tidak punya balita, bukan error koneksi

  // Child selector untuk progress imunisasi
  String? _selectedChildId;
  String? _selectedChildName;

  int _baikCount = 0, _kurangCount = 0, _burukCount = 0, _belumCount = 0;

  String _vaccineProgressText = '';
  List<String> _pendingVaccines = [];
  bool _loadingVaccine = false;

  static const _colorBaik = Color(0xFF43A047);
  static const _colorKurang = Color(0xFFFFA726);
  static const _colorBuruk = Color(0xFFE53935);
  static const _colorBelum = Color(0xFF9E9E9E);

  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchChildrenData();
    _fetchUnreadCount();
  }

  Future<void> _fetchUnreadCount() async {
    try {
      final response = await _api.countUnreadNotifikasi();
      if (response.data['success'] == true) {
        setState(() => _unreadCount = response.data['unread'] ?? 0);
      }
    } catch (_) {}
  }

  Future<void> _fetchChildrenData() async {
    setState(() { _loadingChildren = true; _isErrorChildren = false; _isEmpty = false; });
    try {
      final response = await _api.getChildrenByUser(_session.getUserId().toString());
      final body = ChildListResponse.fromJson(response.data);
      if (body.success) {
        _allChildren = body.data;
        _computeNutritionStats();
        if (_allChildren.isEmpty) {
          setState(() => _isEmpty = true);
        } else {
          final savedId = _session.getActiveChildId();
          final validSaved = savedId != null && _allChildren.any((c) => c.childId.toString() == savedId);
          final activeId = validSaved ? savedId! : _allChildren.first.childId.toString();
          final activeChild = _allChildren.firstWhere((c) => c.childId.toString() == activeId);
          setState(() {
            _selectedChildId = activeId;
            _selectedChildName = activeChild.name;
          });
          await _session.setActiveChildId(activeId);
          _fetchVaccineProgress(activeId);
        }
      } else {
        // Response gagal tapi bukan error koneksi — kemungkinan tidak punya data
        setState(() => _isEmpty = true);
      }
    } catch (_) {
      // Response Error koneksi
      setState(() => _isErrorChildren = true);
    }
    if (mounted) setState(() => _loadingChildren = false);
  }

  void _computeNutritionStats() {
    _baikCount = _kurangCount = _burukCount = _belumCount = 0;
    for (final child in _allChildren) {
      final s = child.nutritionStatus.toLowerCase().trim();
      if (s.isEmpty || s == 'belum terukur') _belumCount++;
      else if (s.contains('baik') || s.contains('normal')) _baikCount++;
      else if (s.contains('kurang')) _kurangCount++;
      else if (s.contains('buruk') || s.contains('obesitas') || s.contains('gemuk') || s.contains('stunting') || s.contains('lebih')) _burukCount++;
      else _belumCount++;
    }
  }

  Future<void> _fetchVaccineProgress(String childId) async {
    setState(() => _loadingVaccine = true);
    try {
      final histRes = await _api.getVaccineHistory(childId);
      final histBody = VaccineHistoryResponse.fromJson(histRes.data);
      final givenNames = <String>{};
      if (histBody.success) {
        for (final r in histBody.data) givenNames.add(r.namaVaksin.trim().toLowerCase());
      }
      final allRes = await _api.getAllVaccines();
      final allBody = AllVaccinesResponse.fromJson(allRes.data);
      final pending = <String>[];
      if (allBody.success) {
        for (final v in allBody.data) {
          if (!givenNames.contains(v.namaVaksin.trim().toLowerCase())) pending.add(v.namaVaksin);
        }
        final total = allBody.data.length;
        final given = total - pending.length;
        setState(() {
          _vaccineProgressText = '$given dari $total vaksin lengkap';
          _pendingVaccines = pending;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingVaccine = false);
  }

  void _filterChildren(String query) {
    setState(() {
      _searchQuery = query;
      _filteredChildren = query.trim().isEmpty
          ? []
          : _allChildren.where((c) => c.name.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: RefreshIndicator(
        onRefresh: _fetchChildrenData,
        child: CustomScrollView(
          slivers: [
            // App Bar dengan gradient
            SliverAppBar(
              expandedHeight: MediaQuery.of(context).size.height * 0.20,
              floating: false,
              pinned: true,
              automaticallyImplyLeading: false,
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                      onPressed: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const NotifikasiActivity()));
                        _fetchUnreadCount();
                      },
                    ),
                    if (_unreadCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          child: Text(
                            _unreadCount > 99 ? '99+' : '$_unreadCount',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _fetchChildrenData,
                  tooltip: 'Refresh',
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Stack(
                      children: [
                        // Switch center absolut
                        if (widget.switchWidget != null)
                          Positioned(
                            top: 8,
                            left: 0,
                            right: 0,
                            child: Center(child: widget.switchWidget!),
                          ),
                        // Teks nama di bawah switch
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 52, 100, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Selamat Datang 👋', style: TextStyle(color: Colors.white70, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(widget.username,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              const Text('posCare — Posyandu Digital',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.white60, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search — hanya tampil jika punya balita
                    if (_allChildren.isNotEmpty) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: TextField(
                          onChanged: _filterChildren,
                          decoration: InputDecoration(
                            hintText: 'Cari nama balita...',
                            hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                            prefixIcon: const Icon(Icons.search, color: Color(0xFF1565C0)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],

                    // Hasil search
                    if (_searchQuery.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      if (_filteredChildren.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: Row(children: [
                            const Icon(Icons.info_outline, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text("Tidak ditemukan '$_searchQuery'", style: const TextStyle(color: Colors.grey)),
                          ]),
                        )
                      else
                        ..._filteredChildren.map((child) => _buildSearchResultCard(child)),
                    ],

                    const SizedBox(height: 20),

                    // Jadwal Posyandu — tampil untuk semua user
                    _sectionTitle('📅 Jadwal Posyandu'),
                    const SizedBox(height: 10),
                    ScheduleFragment(),

                    const SizedBox(height: 20),

                    // Empty state — tidak punya balita (di bawah jadwal)
                    if (_isEmpty && !_isErrorChildren) ...[
                      _sectionTitle('👶 Data Balita'),
                      const SizedBox(height: 10),
                      Container(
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
                                    style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Error state saat koneksi gagal (di bawah jadwal)
                    if (_isErrorChildren) ...[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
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
                            const Text('Gagal Memuat Data Balita',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Color(0xFF1E3A5F))),
                            const SizedBox(height: 6),
                            const Text(
                              'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: _fetchChildrenData,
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
                      const SizedBox(height: 20),
                    ],

                    // Status Gizi
                    if (!_loadingChildren && _allChildren.isNotEmpty) ...[
                      _sectionTitle('📊 Status Gizi Balita'),
                      const SizedBox(height: 10),
                      _buildNutritionCard(),
                      const SizedBox(height: 20),
                    ],

                    // Progress Imunisasi
                    if (_allChildren.isNotEmpty) ...[
                      _sectionTitle('💉 Progress Imunisasi'),
                      const SizedBox(height: 6),
                      // Child selector untuk imunisasi
                      if (_allChildren.length > 1)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF1565C0).withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.child_care, color: Color(0xFF1565C0), size: 18),
                              const SizedBox(width: 8),
                              const Text('Balita:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedChildId,
                                    isExpanded: true,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A237E)),
                                    items: _allChildren.map((c) => DropdownMenuItem<String>(
                                      value: c.childId.toString(),
                                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                                    )).toList(),
                                    onChanged: (newId) async {
                                      if (newId == null || newId == _selectedChildId) return;
                                      final child = _allChildren.firstWhere((c) => c.childId.toString() == newId);
                                      setState(() {
                                        _selectedChildId = newId;
                                        _selectedChildName = child.name;
                                      });
                                      await _session.setActiveChildId(newId);
                                      _fetchVaccineProgress(newId);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 4),
                      _loadingVaccine
                          ? Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
                              ),
                              child: const Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                                    SizedBox(width: 12),
                                    Text('Memuat data imunisasi...', style: TextStyle(color: Colors.grey, fontSize: 13)),
                                  ],
                                ),
                              ),
                            )
                          : _vaccineProgressText.isNotEmpty
                              ? _buildVaccineCard()
                              : const SizedBox.shrink(),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)));

  Widget _buildSearchResultCard(ChildModel child) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFE3F2FD),
            child: Text(child.name[0].toUpperCase(), style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
          ),
          title: Text(child.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Status Gizi: ${child.nutritionStatus}'),
          trailing: const Icon(Icons.chevron_right, color: Color(0xFF1565C0)),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChildDetailActivity(childId: child.childId.toString()))),
        ),
      );

  Widget _buildNutritionCard() {
    final total = _allChildren.length;
    final sections = <PieChartSectionData>[];
    if (_baikCount > 0) sections.add(PieChartSectionData(value: _baikCount.toDouble(), color: _colorBaik, title: '$_baikCount', radius: 55, titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)));
    if (_kurangCount > 0) sections.add(PieChartSectionData(value: _kurangCount.toDouble(), color: _colorKurang, title: '$_kurangCount', radius: 55, titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)));
    if (_burukCount > 0) sections.add(PieChartSectionData(value: _burukCount.toDouble(), color: _colorBuruk, title: '$_burukCount', radius: 55, titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)));
    if (_belumCount > 0) sections.add(PieChartSectionData(value: _belumCount.toDouble(), color: _colorBelum, title: '$_belumCount', radius: 55, titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)));
    if (sections.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(PieChartData(
              sections: sections,
              centerSpaceRadius: 45,
              sectionsSpace: 3,
            )),
          ),
          const SizedBox(height: 12),
          Text('Total: $total Balita', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16, runSpacing: 6,
            children: [
              _legend(_colorBaik, 'Gizi Baik: $_baikCount'),
              _legend(_colorKurang, 'Gizi Kurang: $_kurangCount'),
              _legend(_colorBuruk, 'Gizi Buruk: $_burukCount'),
              _legend(_colorBelum, 'Belum Terukur: $_belumCount'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVaccineCard() {
    final isDone = _pendingVaccines.isEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
        border: Border.all(color: isDone ? const Color(0xFF43A047) : const Color(0xFFE53935), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(isDone ? Icons.check_circle : Icons.warning_amber_rounded,
                color: isDone ? const Color(0xFF43A047) : const Color(0xFFE53935)),
            const SizedBox(width: 8),
            Expanded(child: Text('✅ $_vaccineProgressText',
                style: TextStyle(fontWeight: FontWeight.bold, color: isDone ? const Color(0xFF2E7D32) : const Color(0xFFD32F2F)))),
          ]),
          if (!isDone) ...[
            const SizedBox(height: 8),
            const Divider(),
            const Text('Vaksin belum diberikan:', style: TextStyle(color: Color(0xFFD32F2F), fontSize: 13)),
            const SizedBox(height: 4),
            ..._pendingVaccines.map((v) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                const Icon(Icons.circle, size: 6, color: Colors.grey),
                const SizedBox(width: 8),
                Text(v, style: const TextStyle(fontSize: 13)),
              ]),
            )),
          ],
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );
}
