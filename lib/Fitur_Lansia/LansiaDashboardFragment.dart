import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import 'LansiaModel.dart';
import 'LansiaListResponse.dart';
import 'KunjunganLansia.dart';
import 'KunjunganListResponse.dart';
import 'LansiaColors.dart';
import 'LansiaDetailActivity.dart';
import '../Fitur_Jadwal/ScheduleModel.dart';
import '../Fitur_Jadwal/ScheduleListResponse.dart';
import '../Fitur_Jadwal/ScheduleAdapter.dart';

class LansiaDashboardFragment extends StatefulWidget {
  final Widget? switchWidget;
  const LansiaDashboardFragment({super.key, this.switchWidget});

  @override
  State<LansiaDashboardFragment> createState() =>
      _LansiaDashboardFragmentState();
}

class _LansiaDashboardFragmentState extends State<LansiaDashboardFragment> {
  final _api = ApiService();
  final _session = SessionManager.getInstance();

  List<LansiaModel> _lansiaList = [];
  List<ScheduleModel> _jadwalList = [];
  bool _loading = true;

  // Statistik
  int _totalLansia = 0;
  int _lakiLaki = 0;
  int _perempuan = 0;
  int _kunjunganBulanIni = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final lansiaRes = await _api.getLansiaList();
      final lansiaBody = LansiaListResponse.fromJson(lansiaRes.data);
      if (lansiaBody.success) {
        _lansiaList = lansiaBody.data;
        _totalLansia = _lansiaList.length;
        _lakiLaki = _lansiaList
            .where((l) => l.jenisKelamin.toUpperCase() == 'L')
            .length;
        _perempuan = _lansiaList
            .where((l) => l.jenisKelamin.toUpperCase() == 'P')
            .length;
      }

      // Jadwal lansia
      final jadwalRes = await _api.getPosyanduSchedule();
      final jadwalBody = ScheduleListResponse.fromJson(jadwalRes.data);
      if (jadwalBody.success) {
        _jadwalList = jadwalBody.schedules
            .where((j) => j.namaKegiatan.toLowerCase().contains('lansia'))
            .toList();
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LansiaColors.light,
      body: RefreshIndicator(
        onRefresh: _fetchData,
        color: LansiaColors.primary,
        child: CustomScrollView(
          slivers: [
            // Header
            SliverAppBar(
              expandedHeight: 130,
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: LansiaColors.primary,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _fetchData,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                      gradient: LansiaColors.headerGradient),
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
                          padding: const EdgeInsets.fromLTRB(20, 52, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Selamat Datang 👋',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(_session.getNamaLengkap(),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              const Text('PosCare — Posyandu Lansia Digital',
                                  style: TextStyle(
                                      color: Colors.white60, fontSize: 11)),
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
                    // Statistik cards
                    _sectionTitle('📊 Ringkasan'),
                    const SizedBox(height: 10),
                    _loading
                        ? const Center(
                            child: CircularProgressIndicator(
                                color: LansiaColors.primary))
                        : GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.6,
                            children: [
                              _statCard('Total Lansia', '$_totalLansia',
                                  Icons.people, LansiaColors.primary),
                              _statCard('Laki-laki', '$_lakiLaki', Icons.male,
                                  Colors.blue),
                              _statCard('Perempuan', '$_perempuan',
                                  Icons.female, Colors.pink),
                              _statCard(
                                  'Rata-rata Usia',
                                  _lansiaList.isEmpty
                                      ? '-'
                                      : '${(_lansiaList.map((l) => l.getUsia()).reduce((a, b) => a + b) / _lansiaList.length).toStringAsFixed(0)} th',
                                  Icons.cake,
                                  Colors.orange),
                            ],
                          ),

                    const SizedBox(height: 20),

                    // Jadwal lansia
                    _sectionTitle('📅 Jadwal Posyandu Lansia'),
                    const SizedBox(height: 10),
                    if (_jadwalList.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(children: [
                          Icon(Icons.info_outline, color: Colors.grey),
                          SizedBox(width: 8),
                          Text('Belum ada jadwal posyandu lansia.',
                              style: TextStyle(color: Colors.grey)),
                        ]),
                      )
                    else
                      SizedBox(
                        height: 160,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          itemCount: _jadwalList.length,
                          itemBuilder: (ctx, i) =>
                              ScheduleAdapter(schedule: _jadwalList[i]),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Daftar lansia terbaru
                    if (_lansiaList.isNotEmpty) ...[
                      _sectionTitle('👴 Data Lansia'),
                      const SizedBox(height: 10),
                      ..._lansiaList
                          .take(3)
                          .map((lansia) => _lansiaCard(lansia)),
                      if (_lansiaList.length > 3)
                        TextButton(
                          onPressed: () {},
                          child: Text(
                              'Lihat semua ${_lansiaList.length} lansia →',
                              style:
                                  const TextStyle(color: LansiaColors.primary)),
                        ),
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
      style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.bold, color: LansiaColors.dark));

  Widget _statCard(String label, String value, IconData icon, Color color) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)
          ],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          )),
        ]),
      );

  Widget _lansiaCard(LansiaModel lansia) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)
          ],
        ),
        child: InkWell(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => LansiaDetailActivity(lansia: lansia))),
          child: Row(children: [
            CircleAvatar(
              backgroundColor: LansiaColors.primary.withValues(alpha: 0.15),
              child: Text(lansia.namaLengkap[0].toUpperCase(),
                  style: const TextStyle(
                      color: LansiaColors.primary,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lansia.namaLengkap,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${lansia.getGenderDisplay()} • ${lansia.getUsia()} tahun',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            )),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ]),
        ),
      );
}
