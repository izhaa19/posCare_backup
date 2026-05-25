import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'LansiaModel.dart';
import 'KunjunganLansia.dart';
import 'KunjunganAdapter.dart';
import 'LansiaColors.dart';
import '../utils/DateUtils.dart';
import '../ApiService.dart';
import 'KunjunganListResponse.dart';
import '../utils/SkeletonWidget.dart';
import '../utils/EmptyStateWidget.dart';

class LansiaDetailActivity extends StatefulWidget {
  final LansiaModel lansia;
  const LansiaDetailActivity({super.key, required this.lansia});

  @override
  State<LansiaDetailActivity> createState() => _LansiaDetailActivityState();
}

class _LansiaDetailActivityState extends State<LansiaDetailActivity>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  List<KunjunganLansia> _kunjunganList = [];
  bool _loading = true;
  bool _isError = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchKunjungan();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchKunjungan() async {
    setState(() { _loading = true; _isError = false; });
    try {
      final response = await _api.getKunjunganLansia(widget.lansia.id);
      final body = KunjunganListResponse.fromJson(response.data);
      if (body.success) {
        setState(() => _kunjunganList = body.data);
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
    final lansia = widget.lansia;
    return Scaffold(
      backgroundColor: LansiaColors.light,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: MediaQuery.of(context).size.height * 0.28,
            pinned: true,
            // Title hanya muncul saat header collapsed (di-scroll ke atas)
            title: LayoutBuilder(
              builder: (ctx, _) {
                // Cek apakah AppBar sedang collapsed dengan melihat FlexibleSpace
                final settings = ctx
                    .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
                final isCollapsed = settings != null &&
                    settings.currentExtent <= settings.minExtent + 10;
                return AnimatedOpacity(
                  opacity: isCollapsed ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: const Text('Detail Lansia'),
                );
              },
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: LansiaColors.headerGradient),
                child: SafeArea(
                  bottom: false,
                  child: LayoutBuilder(
                    builder: (ctx, constraints) {
                      const reservedBottom = 56.0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: reservedBottom),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: Colors.white,
                              child: Text(
                                lansia.namaLengkap.isNotEmpty
                                    ? lansia.namaLengkap[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: LansiaColors.primary),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 48),
                              child: Text(lansia.namaLengkap,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${lansia.getGenderDisplay()} • ${lansia.getUsia()} tahun',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            backgroundColor: LansiaColors.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchKunjungan),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              tabs: const [
                Tab(text: 'Profil & Riwayat'),
                Tab(text: 'Grafik Kesehatan'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildProfilTab(lansia),
            _buildGrafikTab(),
          ],
        ),
      ),
    );
  }

  // TAB 1: PROFIL + RIWAYAT
  Widget _buildProfilTab(LansiaModel lansia) {
    return RefreshIndicator(
      onRefresh: _fetchKunjungan,
      color: LansiaColors.primary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildInfoCard(lansia),
          const SizedBox(height: 16),
          const Text('Riwayat Kunjungan',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: LansiaColors.dark)),
          const SizedBox(height: 8),
          if (_loading)
            ...List.generate(3, (_) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: SkeletonListCard(),
            ))
          else if (_isError)
            EmptyStateWidget(
              icon: Icons.wifi_off_outlined,
              title: 'Gagal Memuat Data',
              subtitle: 'Periksa koneksi internet Anda.',
              iconColor: Colors.orange,
              buttonLabel: 'Coba Lagi',
              onButtonTap: _fetchKunjungan,
            )
          else if (_kunjunganList.isEmpty)
            const EmptyStateWidget(
              icon: Icons.medical_services_outlined,
              title: 'Belum Ada Riwayat Kunjungan',
              subtitle: 'Riwayat pemeriksaan akan muncul setelah dicatat petugas.',
              iconColor: LansiaColors.primary,
            )
          else
            ..._kunjunganList.asMap().entries.map((e) =>
                KunjunganAdapter(
                  kunjungan: e.value,
                  initiallyExpanded: e.key == 0, // kunjungan terbaru langsung terbuka
                )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // TAB 2: GRAFIK KESEHATAN
  Widget _buildGrafikTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: LansiaColors.primary));
    }
    if (_kunjunganList.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.bar_chart_outlined,
        title: 'Belum Ada Data Grafik',
        subtitle: 'Grafik akan muncul setelah ada riwayat kunjungan.',
        iconColor: LansiaColors.primary,
      );
    }

    // Ambil data terbaru (max 6 kunjungan terakhir, diurutkan dari lama ke baru)
    final sorted = [..._kunjunganList.reversed.take(6).toList().reversed];

    // Tentukan batas normal asam urat berdasarkan jenis kelamin
    final isLakiLaki = widget.lansia.jenisKelamin.toUpperCase() == 'L';
    final asamUratNormalValue = isLakiLaki ? 7.0 : 6.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildLineChart(
          title: '📊 Tekanan Darah (Sistolik)',
          color: Colors.red,
          spots: _extractSistolik(sorted),
          labels: _extractLabels(sorted),
          unit: 'mmHg',
          fixedMinY: 90,
          fixedMaxY: 180,
          referenceLines: const [
            _ReferenceLine(value: 120, label: 'Normal', color: Color(0xFF10B981)),
            _ReferenceLine(value: 140, label: 'Hipertensi', color: Colors.red),
          ],
          description: sorted.isNotEmpty && sorted.last.tekananDarah != null
              ? 'Terakhir: ${sorted.last.tekananDarah} mmHg — ${sorted.last.getStatusTensiDisplay()}'
              : null,
          descriptionColor: _statusColorFromString(sorted.isNotEmpty ? sorted.last.statusTensi : null),
        ),
        const SizedBox(height: 16),
        _buildLineChart(
          title: '💉 Gula Darah',
          color: Colors.orange,
          spots: _extractGula(sorted),
          labels: _extractLabels(sorted),
          unit: 'mg/dL',
          fixedMinY: 60,
          fixedMaxY: 160,
          referenceLines: const [
            _ReferenceLine(value: 100, label: 'Normal', color: Color(0xFF10B981)),
            _ReferenceLine(value: 126, label: 'Diabetes', color: Colors.red),
          ],
          description: sorted.isNotEmpty && sorted.last.gulaDarah != null
              ? 'Terakhir: ${sorted.last.gulaDarah} mg/dL — ${sorted.last.getStatusGulaDisplay()}'
              : null,
          descriptionColor: _statusColorFromString(sorted.isNotEmpty ? sorted.last.statusGula : null),
        ),
        const SizedBox(height: 16),
        _buildLineChart(
          title: '⚖️ Berat Badan',
          color: LansiaColors.primary,
          spots: _extractBB(sorted),
          labels: _extractLabels(sorted),
          unit: 'kg',
          referenceLines: const [
            _ReferenceLine(value: 45, label: 'Batas Bawah', color: Colors.orange),
            _ReferenceLine(value: 75, label: 'Batas Atas', color: Colors.red),
          ],
          description: _getBBDescription(sorted),
          descriptionColor: _getBBColor(sorted),
        ),
        const SizedBox(height: 16),
        _buildLineChart(
          title: '📏 Tinggi Badan',
          color: const Color(0xFF0EA5E9),
          spots: _extractTB(sorted),
          labels: _extractLabels(sorted),
          unit: 'cm',
          fixedMinY: 100,
          fixedMaxY: 180,
          referenceLines: const [
            _ReferenceLine(value: 150, label: 'Rata-rata', color: Color(0xFF10B981)),
          ],
          description: sorted.isNotEmpty && sorted.last.tinggiBadan != null
              ? 'Terakhir: ${sorted.last.tinggiBadan} cm'
              : null,
          descriptionColor: const Color(0xFF0EA5E9),
        ),
        const SizedBox(height: 16),
        _buildLineChart(
          title: '🩸 Kolesterol',
          color: Colors.purple,
          spots: _extractKolesterol(sorted),
          labels: _extractLabels(sorted),
          unit: 'mg/dL',
          fixedMinY: 80,
          fixedMaxY: 260,
          referenceLines: const [
            _ReferenceLine(value: 200, label: 'Normal', color: Color(0xFF10B981)),
            _ReferenceLine(value: 240, label: 'Tinggi', color: Colors.red),
          ],
          description: sorted.isNotEmpty && sorted.last.kolesterol != null
              ? 'Terakhir: ${sorted.last.kolesterol} mg/dL — ${sorted.last.getStatusKolesterolDisplay()}'
              : null,
          descriptionColor: _statusColorFromString(sorted.isNotEmpty ? sorted.last.statusKolesterol : null),
        ),
        const SizedBox(height: 16),
        _buildLineChart(
          title: '🔬 Asam Urat',
          color: Colors.teal,
          spots: _extractAsamUrat(sorted),
          labels: _extractLabels(sorted),
          unit: 'mg/dL',
          fixedMinY: 0,
          fixedMaxY: isLakiLaki ? 11.0 : 9.5,
          referenceLines: [
            _ReferenceLine(
              value: asamUratNormalValue,
              label: 'Normal',
              color: const Color(0xFF10B981),
            ),
            _ReferenceLine(
              value: isLakiLaki ? 9.0 : 7.5,
              label: 'Tinggi',
              color: Colors.red,
            ),
          ],
          description: sorted.isNotEmpty && sorted.last.asamUrat != null
              ? 'Terakhir: ${sorted.last.asamUrat} mg/dL — ${sorted.last.getStatusAsamUratDisplay()}'
              : null,
          descriptionColor: _statusColorFromString(sorted.isNotEmpty ? sorted.last.statusAsamUrat : null),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  List<FlSpot> _extractSistolik(List<KunjunganLansia> list) {
    return list.asMap().entries
        .where((e) => e.value.tekananDarah != null)
        .map((e) {
          final parts = e.value.tekananDarah!.split('/');
          final sistolik = double.tryParse(parts[0].trim()) ?? 0;
          return FlSpot(e.key.toDouble(), sistolik);
        }).toList();
  }

  List<FlSpot> _extractGula(List<KunjunganLansia> list) {
    return list.asMap().entries
        .where((e) => e.value.gulaDarah != null)
        .map((e) => FlSpot(e.key.toDouble(), e.value.gulaDarah!))
        .toList();
  }

  List<FlSpot> _extractBB(List<KunjunganLansia> list) {
    return list.asMap().entries
        .where((e) => e.value.beratBadan != null)
        .map((e) => FlSpot(e.key.toDouble(), e.value.beratBadan!))
        .toList();
  }

  List<FlSpot> _extractTB(List<KunjunganLansia> list) {
    return list.asMap().entries
        .where((e) => e.value.tinggiBadan != null)
        .map((e) => FlSpot(e.key.toDouble(), e.value.tinggiBadan!))
        .toList();
  }

  List<FlSpot> _extractKolesterol(List<KunjunganLansia> list) {
    return list.asMap().entries
        .where((e) => e.value.kolesterol != null)
        .map((e) => FlSpot(e.key.toDouble(), e.value.kolesterol!))
        .toList();
  }

  List<FlSpot> _extractAsamUrat(List<KunjunganLansia> list) {
    return list.asMap().entries
        .where((e) => e.value.asamUrat != null)
        .map((e) => FlSpot(e.key.toDouble(), e.value.asamUrat!))
        .toList();
  }

  List<String> _extractLabels(List<KunjunganLansia> list) {
    return list.map((k) {
      try {
        final d = DateTime.parse(k.tanggalKunjungan);
        return '${d.day}/${d.month}';
      } catch (_) {
        return '';
      }
    }).toList();
  }

  String? _getBBDescription(List<KunjunganLansia> list) {    final withBB = list.where((k) => k.beratBadan != null).toList();
    if (withBB.isEmpty) return null;
    final last = withBB.last.beratBadan!;
    if (withBB.length == 1) return 'Terakhir: $last kg';
    final prev = withBB[withBB.length - 2].beratBadan!;
    final diff = last - prev;
    if (diff > 0) return 'Terakhir: $last kg — Naik ${diff.toStringAsFixed(1)} kg dari kunjungan sebelumnya';
    if (diff < 0) return 'Terakhir: $last kg — Turun ${diff.abs().toStringAsFixed(1)} kg dari kunjungan sebelumnya';
    return 'Terakhir: $last kg — Stabil';
  }

  Color _getBBColor(List<KunjunganLansia> list) {
    final withBB = list.where((k) => k.beratBadan != null).toList();
    if (withBB.length < 2) return LansiaColors.primary;
    final diff = withBB.last.beratBadan! - withBB[withBB.length - 2].beratBadan!;
    if (diff == 0) return LansiaColors.primary;
    return diff > 0 ? Colors.orange : const Color(0xFF10B981);
  }

  Color _statusColorFromString(String? status) {    if (status == null) return Colors.grey;
    if (status.contains('normal')) return const Color(0xFF10B981);
    if (status.contains('tinggi') || status.contains('hipertensi2')) return Colors.red;
    if (status.contains('pre') || status.contains('batas') || status.contains('hipertensi1')) return Colors.orange;
    return Colors.grey;
  }

  Widget _buildLineChart({
    required String title,
    required Color color,
    required List<FlSpot> spots,
    required List<String> labels,
    required String unit,
    List<_ReferenceLine> referenceLines = const [],
    String? description,
    Color? descriptionColor,
    double? fixedMinY,
    double? fixedMaxY,
  }) {
    if (spots.isEmpty) return const SizedBox.shrink();

    // Range grafik: gunakan fixed range jika disediakan, otherwise hitung otomatis
    final dataMin = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final dataMax = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);

    double minY;
    double maxY;

    if (fixedMinY != null && fixedMaxY != null) {
      // Gunakan range tetap yang sudah mencakup semua reference line
      minY = fixedMinY;
      maxY = fixedMaxY;
    } else {
      // Hitung otomatis: range data + padding, sertakan semua reference line
      final allValues = [
        dataMin, dataMax,
        ...referenceLines.map((r) => r.value),
      ];
      final rawMin = allValues.reduce((a, b) => a < b ? a : b);
      final rawMax = allValues.reduce((a, b) => a > b ? a : b);
      final totalRange = (rawMax - rawMin).clamp(5.0, double.infinity);
      final pad = totalRange * 0.15;
      minY = (rawMin - pad).clamp(0.0, double.infinity);
      maxY = rawMax + pad;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: LansiaColors.dark)),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: Colors.grey.withValues(alpha: 0.2), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (v, _) => Text(
                        v.toInt().toString(),
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx < 0 || idx >= labels.length) return const SizedBox();
                        return Text(labels[idx],
                            style: const TextStyle(fontSize: 9, color: Colors.grey));
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                        radius: 4,
                        color: color,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withValues(alpha: 0.08),
                    ),
                  ),
                ],
                extraLinesData: referenceLines.isEmpty ? null : ExtraLinesData(
                  horizontalLines: referenceLines.map((ref) => HorizontalLine(
                    y: ref.value,
                    color: ref.color.withValues(alpha: 0.7),
                    strokeWidth: 1.5,
                    dashArray: [6, 4],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      padding: const EdgeInsets.only(right: 4, bottom: 2),
                      style: TextStyle(
                        fontSize: 9,
                        color: ref.color,
                        fontWeight: FontWeight.bold,
                      ),
                      labelResolver: (_) => ref.label,
                    ),
                  )).toList(),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (spots) => spots
                        .map((s) => LineTooltipItem(
                              '${s.y.toStringAsFixed(1)} $unit',
                              TextStyle(
                                  color: color, fontWeight: FontWeight.bold, fontSize: 12),
                            ))
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: (descriptionColor ?? color).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 14, color: descriptionColor ?? color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      description,
                      style: TextStyle(
                          fontSize: 12,
                          color: descriptionColor ?? color,
                          fontWeight: FontWeight.w600,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // INFO CARD

  Widget _buildInfoCard(LansiaModel lansia) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          _infoTile(Icons.badge_outlined, 'NIK', lansia.nik),
          _divider(),
          _infoTile(Icons.cake_outlined, 'Tanggal Lahir',
              '${AppDateUtils.formatDate(lansia.tanggalLahir)} (${lansia.getUsia()} tahun)'),
          _divider(),
          _infoTile(Icons.location_on_outlined, 'Alamat',
              lansia.alamat.isNotEmpty
                  ? '${lansia.alamat}${lansia.rtRw.isNotEmpty ? ' RT/RW ${lansia.rtRw}' : ''}'
                  : '-'),
          _divider(),
          _infoTile(Icons.phone_outlined, 'No. HP',
              lansia.noHp.isNotEmpty ? lansia.noHp : '-'),
          if (lansia.namaWali.isNotEmpty) ...[
            _divider(),
            _infoTile(Icons.people_outline, 'Wali/Pendamping',
                lansia.hubunganWali.isNotEmpty
                    ? '${lansia.namaWali} (${lansia.hubunganWali})'
                    : lansia.namaWali),
          ],
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: LansiaColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: LansiaColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ]),
          ),
        ]),
      );

  Widget _divider() => const Divider(height: 1, indent: 56, endIndent: 16);
}

/// Model untuk garis referensi di grafik
class _ReferenceLine {
  final double value;
  final String label;
  final Color color;
  const _ReferenceLine({required this.value, required this.label, required this.color});
}
