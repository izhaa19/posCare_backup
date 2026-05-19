import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../utils/SessionManager.dart';
import '../Fitur_Notifikasi/NotifikasiActivity.dart';
import 'LansiaModel.dart';
import 'LansiaListResponse.dart';
import 'LansiaColors.dart';
import 'LansiaDetailActivity.dart';
import '../Fitur_Jadwal/ScheduleModel.dart';
import '../Fitur_Jadwal/ScheduleListResponse.dart';
import '../Fitur_Jadwal/ScheduleAdapter.dart';

class LansiaDashboardFragment extends StatefulWidget {
  final Widget? switchWidget;
  const LansiaDashboardFragment({super.key, this.switchWidget});

  @override
  State<LansiaDashboardFragment> createState() => _LansiaDashboardFragmentState();
}

class _LansiaDashboardFragmentState extends State<LansiaDashboardFragment> {
  final _api     = ApiService();
  final _session = SessionManager.getInstance();

  List<LansiaModel>   _lansiaList = [];
  List<ScheduleModel> _jadwalList = [];
  bool _loading = true;
  bool _isError = false;
  int  _unreadCount = 0;

  // Statistik dari API stats
  int    _totalLansia       = 0;
  int    _lakiLaki          = 0;
  int    _perempuan         = 0;
  double _rataUsia          = 0;
  int    _kunjunganBulanIni = 0;
  int    _tidakNormal       = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _fetchUnreadCount();
  }

  Future<void> _fetchUnreadCount() async {
    try {
      final response = await _api.countUnreadNotifikasi();
      if (response.data['success'] == true) {
        if (mounted) setState(() => _unreadCount = response.data['unread'] ?? 0);
      }
    } catch (_) {}
  }

  Future<void> _fetchData() async {
    setState(() { _loading = true; _isError = false; });
    try {
      final results = await Future.wait([
        _api.getLansiaByUser(_session.getUserId()),
        _api.getJadwalLansia(),
        _api.getLansiaDashboardStats(),
      ]);

      // Lansia list
      final lansiaRes = results[0];
      if (lansiaRes.data['success'] == true) {
        final list = (lansiaRes.data['data'] as List)
            .map((e) => LansiaModel.fromJson(e))
            .toList();
        _lansiaList = list;
      }

      // Jadwal
      final jadwalBody = ScheduleListResponse.fromJson(results[1].data);
      if (jadwalBody.success) {
        final now   = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        final hariIni   = <ScheduleModel>[];
        final mendatang = <ScheduleModel>[];
        final lewat     = <ScheduleModel>[];

        for (final j in jadwalBody.schedules) {
          try {
            final tgl = DateTime.parse(j.tanggal);
            final tglOnly = DateTime(tgl.year, tgl.month, tgl.day);
            if (tglOnly.isAtSameMomentAs(today)) {
              hariIni.add(j);
            } else if (tglOnly.isAfter(today)) {
              mendatang.add(j);
            } else {
              lewat.add(j);
            }
          } catch (_) {
            mendatang.add(j);
          }
        }

        // Urutkan mendatang dari yang paling dekat, lewat dari yang paling baru
        mendatang.sort((a, b) => a.tanggal.compareTo(b.tanggal));
        lewat.sort((a, b) => b.tanggal.compareTo(a.tanggal));

        _jadwalList = [...hariIni, ...mendatang, ...lewat];
      }

      // Stats
      final statsData = results[2].data['data'];
      if (statsData != null) {
        _totalLansia       = statsData['total_lansia']        ?? 0;
        _lakiLaki          = statsData['total_laki']          ?? 0;
        _perempuan         = statsData['total_perempuan']     ?? 0;
        _rataUsia          = (statsData['rata_rata_usia'] ?? 0).toDouble();
        _kunjunganBulanIni = statsData['kunjungan_bulan_ini'] ?? 0;
        _tidakNormal       = statsData['tidak_normal']        ?? 0;
      }
    } catch (_) {
      if (mounted) setState(() => _isError = true);
    }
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
            // ── Header ──────────────────────────────────────────
            SliverAppBar(
              expandedHeight: MediaQuery.of(context).size.height * 0.20,
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: LansiaColors.primary,
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                      onPressed: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const NotifikasiActivity(isLansiaMode: true)));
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
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Text(
                            _unreadCount > 99 ? '99+' : '$_unreadCount',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _fetchData,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(gradient: LansiaColors.headerGradient),
                  child: SafeArea(
                    child: Stack(
                      children: [
                        if (widget.switchWidget != null)
                          Positioned(
                            top: 8, left: 0, right: 0,
                            child: Center(child: widget.switchWidget!),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 52, 100, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Selamat Datang 👋',
                                  style: TextStyle(color: Colors.white70, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(_session.getNamaLengkap(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              const Text('posCare — Posyandu Lansia Digital',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.white60, fontSize: 11)),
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
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(child: CircularProgressIndicator(color: LansiaColors.primary)),
                    )
                  : _isError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const SizedBox(height: 40),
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
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.wifi_off_outlined,
                                      color: Colors.orange, size: 40),
                                ),
                                const SizedBox(height: 16),
                                const Text('Gagal Memuat Data',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: LansiaColors.dark)),
                                const SizedBox(height: 8),
                                const Text(
                                  'Tidak dapat terhubung ke server.\nPeriksa koneksi internet Anda.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: _fetchData,
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text('Coba Lagi'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: LansiaColors.primary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Ringkasan ──────────────────────────
                          _sectionTitle('📊 Ringkasan'),
                          const SizedBox(height: 10),
                          // Baris 1: Total & Kunjungan bulan ini
                          Row(children: [
                            Expanded(child: _statCard('Total Lansia', '$_totalLansia',
                                Icons.people, LansiaColors.primary)),
                            const SizedBox(width: 10),
                            Expanded(child: _statCard('Kunjungan Bulan Ini', '$_kunjunganBulanIni',
                                Icons.event_available, Colors.teal)),
                          ]),
                          const SizedBox(height: 10),
                          // Baris 2: Laki-laki & Perempuan
                          Row(children: [
                            Expanded(child: _statCard('Laki-laki', '$_lakiLaki',
                                Icons.male, Colors.blue)),
                            const SizedBox(width: 10),
                            Expanded(child: _statCard('Perempuan', '$_perempuan',
                                Icons.female, Colors.pink)),
                          ]),
                          const SizedBox(height: 10),
                          // Baris 3: Rata-rata usia & Perlu perhatian
                          Row(children: [
                            Expanded(child: _statCard(
                                'Rata-rata Usia',
                                _totalLansia == 0 ? '-' : '${_rataUsia.toStringAsFixed(0)} th',
                                Icons.cake, Colors.orange)),
                            const SizedBox(width: 10),
                            Expanded(child: _statCardAlert(
                                'Perlu Perhatian', '$_tidakNormal',
                                Icons.warning_amber_rounded,
                                _tidakNormal > 0 ? Colors.red : Colors.green)),
                          ]),

                          const SizedBox(height: 20),

                          // ── Jadwal ─────────────────────────────
                          _sectionTitle('📅 Jadwal Posyandu Lansia'),
                          const SizedBox(height: 10),
                          if (_jadwalList.isEmpty)
                            _emptyCard('Belum ada jadwal posyandu lansia.')
                          else
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 140, maxHeight: 160),
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                itemCount: _jadwalList.length,
                                itemBuilder: (ctx, i) => SizedBox(
                                  width: MediaQuery.of(ctx).size.width * 0.70,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: ScheduleAdapter(schedule: _jadwalList[i]),
                                  ),
                                ),
                              ),
                            ),

                          const SizedBox(height: 20),

                          // ── Data Lansia ────────────────────────
                          if (_lansiaList.isNotEmpty) ...[
                            _sectionTitle('👴 Data Lansia'),
                            const SizedBox(height: 10),
                            ..._lansiaList.take(3).map((l) => _lansiaCard(l)),
                            if (_lansiaList.length > 3)
                              TextButton(
                                onPressed: () {},
                                child: Text('Lihat semua ${_lansiaList.length} lansia →',
                                    style: const TextStyle(color: LansiaColors.primary)),
                              ),
                          ] else ...[
                            _sectionTitle('👴 Data Lansia'),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 8)],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: LansiaColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.elderly_outlined,
                                        color: LansiaColors.primary, size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Belum Ada Data Lansia',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: LansiaColors.dark)),
                                        const SizedBox(height: 4),
                                        Text(
                                          SessionManager.getInstance().getHasBalita()
                                              ? 'Anda terdaftar sebagai orang tua balita. Data lansia akan muncul jika kader mendaftarkan anggota keluarga lansia Anda.'
                                              : 'Data lansia yang terdaftar akan muncul di sini. Hubungi kader posyandu untuk mendaftarkan anggota keluarga lansia Anda.',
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

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widgets ──────────────────────────────────────────────────

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: LansiaColors.dark));

  Widget _emptyCard(String msg) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: LansiaColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.info_outline,
                  color: LansiaColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(msg,
                  style: const TextStyle(
                      fontSize: 13, color: Colors.black87, height: 1.4)),
            ),
          ],
        ),
      );

  Widget _statCard(String label, String value, IconData icon, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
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
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          )),
        ]),
      );

  // Card dengan badge warna berbeda tergantung kondisi
  Widget _statCardAlert(String label, String value, IconData icon, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: TextStyle(fontSize: 11, color: color.withValues(alpha: 0.8))),
            ],
          )),
        ]),
      );

  Widget _lansiaCard(LansiaModel lansia) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => LansiaDetailActivity(lansia: lansia))),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: LansiaColors.primary.withValues(alpha: 0.15),
                child: Text(lansia.namaLengkap[0].toUpperCase(),
                    style: const TextStyle(
                        color: LansiaColors.primary, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lansia.namaLengkap,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text('${lansia.getGenderDisplay()} • ${lansia.getUsia()} tahun',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  if (lansia.alamat.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(lansia.alamat,
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  ],
                ],
              )),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ]),
          ),
        ),
      );
}
