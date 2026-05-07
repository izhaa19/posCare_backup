import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../utils/DateUtils.dart';
import 'ChildModel.dart';
import 'ChildDetailResponse.dart';
import 'PengukuranHistory.dart';
import 'PengukuranHistoryResponse.dart';
import 'PertumbuhanStandardData.dart';
import 'PertumbuhanStandardResponse.dart';
import 'HistoryAdapter.dart';

class ChildDetailActivity extends StatefulWidget {
  final String childId;
  const ChildDetailActivity({super.key, required this.childId});

  @override
  State<ChildDetailActivity> createState() => _ChildDetailActivityState();
}

class _ChildDetailActivityState extends State<ChildDetailActivity> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();

  ChildModel? _child;
  List<PengukuranHistory> _historyList = [];
  bool _loadingDetail = true;
  bool _loadingHistory = false;

  // KMS data
  List<FlSpot> _kmsNeg2 = [],
      _kmsMedian = [],
      _kmsPos2 = [],
      _childBbSpots = [];
  List<FlSpot> _tbSpots = [];
  List<String> _tbLabels = [];

  static const _colorGiziBaik = Color(0xFF81C784);
  static const _colorGiziKurang = Color(0xFFFFB74D);
  static const _colorGiziBuruk = Color(0xFFE53935);

  @override
  void initState() {
    super.initState();
    _loadChildDetails();
  }

  Future<void> _loadChildDetails() async {
    setState(() => _loadingDetail = true);
    try {
      final response = await _api.getChildDetails(widget.childId);
      final body = ChildDetailResponse.fromJson(response.data);
      if (body.success && body.data != null) {
        setState(() => _child = body.data);
        await _loadMeasurementHistory(body.data!.gender);
      } else {
        _showSnack(body.message);
      }
    } catch (e) {
      _showSnack('Koneksi gagal: $e');
    } finally {
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  Future<void> _loadMeasurementHistory(String gender) async {
    setState(() => _loadingHistory = true);
    try {
      final response = await _api.getMeasurementHistory(widget.childId);
      final body = PengukuranHistoryResponse.fromJson(response.data);
      if (body.success && body.data.isNotEmpty) {
        final dob = _child?.dob ?? '';
        for (final item in body.data) {
          item.ageInMonths =
              AppDateUtils.calculateAgeInMonths(dob, item.tanggalUkur);
        }
        body.data.sort((a, b) => a.ageInMonths.compareTo(b.ageInMonths));
        setState(() => _historyList = body.data);
        _buildChartData(body.data, gender);
        await _loadKMSCurves(gender);
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingHistory = false);
  }

  void _buildChartData(List<PengukuranHistory> history, String gender) {
    _childBbSpots = history.map((h) => FlSpot(h.ageInMonths, h.bb)).toList();

    _tbLabels = history.map((h) {
      // Format: dd/MM dari tanggal yyyy-MM-dd
      final parts = h.tanggalUkur.split('-');
      if (parts.length == 3) return '${parts[2]}/${parts[1]}';
      return h.tanggalUkur.substring(5).replaceAll('-', '/');
    }).toList();
    _tbSpots = List.generate(
        history.length, (i) => FlSpot(i.toDouble(), history[i].tb));
  }

  Future<void> _loadKMSCurves(String gender) async {
    final genderCode = gender.toUpperCase().startsWith('L') ? 'L' : 'P';
    final results = await Future.wait([
      _fetchKMSCurve(genderCode, '-2.0'),
      _fetchKMSCurve(genderCode, '0.0'),
      _fetchKMSCurve(genderCode, '2.0'),
    ]);
    if (mounted) {
      setState(() {
        _kmsNeg2 = results[0];
        _kmsMedian = results[1];
        _kmsPos2 = results[2];
      });
    }
  }

  Future<List<FlSpot>> _fetchKMSCurve(String gender, String zScore) async {
    try {
      final response = await _api.getBBUStandardData(gender, zScore);
      final body = PertumbuhanStandardResponse.fromJson(response.data);
      if (!body.success || body.data.length < 2) return [];

      final sorted = List<PertumbuhanStandardData>.from(body.data)
        ..sort((a, b) => a.ageInMonths.compareTo(b.ageInMonths));

      final spots = <FlSpot>[];
      for (int month = 0; month <= 60; month++) {
        PertumbuhanStandardData? p1, p2;
        for (int i = 0; i < sorted.length - 1; i++) {
          if (sorted[i].ageInMonths <= month &&
              sorted[i + 1].ageInMonths >= month) {
            p1 = sorted[i];
            p2 = sorted[i + 1];
            break;
          }
        }
        if (p1 != null && p2 != null && p1.ageInMonths != p2.ageInMonths) {
          final weight = p1.weightKg +
              ((month - p1.ageInMonths) *
                  (p2.weightKg - p1.weightKg) /
                  (p2.ageInMonths - p1.ageInMonths));
          spots.add(FlSpot(month.toDouble(), weight));
        } else if (p1 != null && p1.ageInMonths == month) {
          spots.add(FlSpot(month.toDouble(), p1.weightKg));
        }
      }
      return spots;
    } catch (_) {
      return [];
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Data Balita'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadChildDetails,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loadingDetail
          ? const Center(child: CircularProgressIndicator())
          : _child == null
              ? const Center(child: Text('Data tidak ditemukan.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailCard(),
                      const SizedBox(height: 16),
                      const Text('Riwayat Pengukuran',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (_loadingHistory)
                        const Center(child: CircularProgressIndicator())
                      else if (_historyList.isEmpty)
                        const Text('Tidak ada riwayat pengukuran.',
                            style: TextStyle(color: Colors.grey))
                      else
                        SizedBox(
                          height: 160,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _historyList.length,
                            itemBuilder: (ctx, i) =>
                                HistoryAdapter(history: _historyList[i]),
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (_childBbSpots.isNotEmpty) ...[
                        const Text('Grafik BB/U (KMS)',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _buildBBChart(),
                        const SizedBox(height: 8),
                        _buildBBChartExplanation(),
                        const SizedBox(height: 16),
                        const Text('Grafik Tinggi Badan',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _buildTBChart(),
                        const SizedBox(height: 8),
                        _buildTBChartExplanation(),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildDetailCard() {
    final c = _child!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.name,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            _detailRow('Tanggal Lahir', AppDateUtils.formatDate(c.dob)),
            _detailRow('Jenis Kelamin', c.getGenderDisplay()),
            _detailRow('NIK Anak', c.nikAnak),
            _detailRow('Nama Ibu', c.namaIbu),
            const Divider(),
            _detailRow('BB Terakhir', '${c.bbFormatted} kg'),
            _detailRow('TB Terakhir', '${c.tbFormatted} cm'),
            _detailRow('Lingkar Kepala', '${c.lkFormatted} cm'),
            _detailRow('Status Gizi', c.nutritionStatus),
            _detailRow(
                'Diukur pada', AppDateUtils.formatDate(c.tglUkurTerakhir)),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 130,
              child: Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );

  Widget _buildBBChart() {
    final allSpots = [
      ..._kmsNeg2,
      ..._kmsMedian,
      ..._kmsPos2,
      ..._childBbSpots
    ];
    final maxX = allSpots.isEmpty
        ? 60.0
        : allSpots.map((s) => s.x).reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Legend
        Wrap(
          spacing: 12,
          children: [
            _chartLegend(_colorGiziBuruk, '-2 SD (Gizi Kurang)'),
            _chartLegend(_colorGiziBaik, 'Median (Gizi Normal)'),
            _chartLegend(_colorGiziKurang, '+2 SD (Gizi Lebih)'),
            _chartLegend(Colors.blue, 'Riwayat BB Anak'),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 250,
          child: LineChart(LineChartData(
            minX: 0,
            maxX: maxX < 60 ? 60 : maxX + 5,
            minY: 0,
            maxY: 20,
            lineBarsData: [
              if (_kmsNeg2.isNotEmpty) _kmsLine(_kmsNeg2, _colorGiziBuruk),
              if (_kmsMedian.isNotEmpty) _kmsLine(_kmsMedian, _colorGiziBaik),
              if (_kmsPos2.isNotEmpty) _kmsLine(_kmsPos2, _colorGiziKurang),
              if (_childBbSpots.isNotEmpty)
                LineChartBarData(
                  spots: _childBbSpots,
                  isCurved: false,
                  color: Colors.blue,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                      show: true, color: Colors.blue.withValues(alpha: 0.1)),
                ),
            ],
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                axisNameWidget:
                    const Text('Usia (bulan)', style: TextStyle(fontSize: 11)),
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) =>
                      Text('${v.toInt()}', style: const TextStyle(fontSize: 9)),
                  interval: 12,
                ),
              ),
              leftTitles: AxisTitles(
                axisNameWidget:
                    const Text('BB (kg)', style: TextStyle(fontSize: 11)),
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (v, _) =>
                      Text('${v.toInt()}', style: const TextStyle(fontSize: 9)),
                  interval: 2,
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: const FlGridData(show: true),
            borderData: FlBorderData(show: true),
          )),
        ),
      ],
    );
  }

  Widget _chartLegend(Color color, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 16, height: 3, color: color),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 10)),
        ],
      );

  LineChartBarData _kmsLine(List<FlSpot> spots, Color color) =>
      LineChartBarData(
        spots: spots,
        isCurved: true,
        color: color,
        barWidth: 1.5,
        dotData: const FlDotData(show: false),
      );

  Widget _buildTBChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 200,
          child: LineChart(LineChartData(
            lineBarsData: [
              LineChartBarData(
                spots: _tbSpots,
                isCurved: true,
                color: Colors.red,
                barWidth: 2,
                dotData: const FlDotData(show: true),
              ),
            ],
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                axisNameWidget:
                    const Text('Tanggal Ukur', style: TextStyle(fontSize: 11)),
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i >= 0 && i < _tbLabels.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(_tbLabels[i],
                            style: const TextStyle(fontSize: 8)),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                axisNameWidget:
                    const Text('TB (cm)', style: TextStyle(fontSize: 11)),
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (v, _) =>
                      Text('${v.toInt()}', style: const TextStyle(fontSize: 9)),
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: const FlGridData(show: true),
            borderData: FlBorderData(show: true),
          )),
        ),
      ],
    );
  }

  Widget _buildBBChartExplanation() {
    final status = _child?.nutritionStatus ?? '';
    final s = status.toLowerCase();

    Color color;
    String icon;
    String judul;
    String penjelasan;

    if (s.contains('baik') || s.contains('normal')) {
      color = const Color(0xFF43A047);
      icon = '✅';
      judul = 'Gizi Baik';
      penjelasan =
          'Titik biru anak berada di antara garis -2 SD dan +2 SD. Berat badan anak normal sesuai usianya. Pertahankan pola makan dan gizi yang baik.';
    } else if (s.contains('kurang')) {
      color = const Color(0xFFFFA726);
      icon = '⚠️';
      judul = 'Gizi Kurang';
      penjelasan =
          'Titik biru anak berada di bawah garis -2 SD (merah). Berat badan anak kurang dari standar. Segera konsultasikan ke petugas posyandu atau dokter.';
    } else if (s.contains('buruk') || s.contains('stunting')) {
      color = const Color(0xFFE53935);
      icon = '🚨';
      judul = 'Gizi Buruk / Stunting';
      penjelasan =
          'Berat badan anak jauh di bawah standar. Diperlukan penanganan segera. Hubungi petugas kesehatan atau dokter anak.';
    } else if (s.contains('lebih') || s.contains('obesitas')) {
      color = const Color(0xFFE53935);
      icon = '⚠️';
      judul = 'Gizi Lebih / Obesitas';
      penjelasan =
          'Titik biru anak berada di atas garis +2 SD (kuning). Berat badan anak melebihi standar. Perhatikan pola makan dan aktivitas fisik anak.';
    } else {
      color = const Color(0xFF9E9E9E);
      icon = 'ℹ️';
      judul = 'Belum Terukur';
      penjelasan =
          'Data pengukuran belum cukup untuk menentukan status gizi. Lakukan pengukuran rutin setiap bulan di posyandu.';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text('Status: $judul',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: color, fontSize: 14)),
          ]),
          const SizedBox(height: 6),
          Text(penjelasan,
              style: const TextStyle(
                  fontSize: 13, height: 1.5, color: Colors.black87)),
          const SizedBox(height: 8),
          const Divider(),
          const Text('Cara membaca grafik:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          _keteranganRow('🔴', '-2 SD',
              'Batas bawah normal. Di bawah garis ini = Gizi Kurang'),
          _keteranganRow('🟢', 'Median', 'Berat badan ideal untuk usia anak'),
          _keteranganRow('🟡', '+2 SD',
              'Batas atas normal. Di atas garis ini = Gizi Lebih'),
          _keteranganRow(
              '🔵', 'Titik Biru', 'Posisi berat badan anak saat ini'),
        ],
      ),
    );
  }

  Widget _buildTBChartExplanation() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFF1565C0).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Text('📏', style: TextStyle(fontSize: 18)),
            SizedBox(width: 8),
            Text('Grafik Pertumbuhan Tinggi Badan',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1565C0),
                    fontSize: 14)),
          ]),
          const SizedBox(height: 6),
          const Text(
            'Grafik ini menunjukkan perkembangan tinggi badan anak dari waktu ke waktu. '
            'Garis merah menghubungkan hasil pengukuran tinggi badan di setiap kunjungan posyandu. '
            'Idealnya garis terus naik seiring bertambahnya usia.',
            style: TextStyle(fontSize: 13, height: 1.5, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          const Text('Tips:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          const Text('• Garis naik = tinggi badan bertambah (normal)',
              style: TextStyle(fontSize: 12, color: Colors.black87)),
          const Text(
              '• Garis datar = tinggi badan tidak bertambah (perlu perhatian)',
              style: TextStyle(fontSize: 12, color: Colors.black87)),
          const Text(
              '• Garis turun = kemungkinan kesalahan pengukuran, ulangi pengukuran',
              style: TextStyle(fontSize: 12, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _keteranganRow(String emoji, String label, String desc) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 6),
            Text('$label: ',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            Expanded(
                child: Text(desc,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black87))),
          ],
        ),
      );
}
