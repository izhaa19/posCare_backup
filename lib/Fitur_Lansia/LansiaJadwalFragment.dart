import 'package:flutter/material.dart';
import '../ApiService.dart';
import '../Fitur_Jadwal/ScheduleModel.dart';
import '../Fitur_Jadwal/ScheduleListResponse.dart';
import '../Fitur_Jadwal/ScheduleAdapter.dart';
import 'LansiaColors.dart';

class LansiaJadwalFragment extends StatefulWidget {
  const LansiaJadwalFragment({super.key});

  @override
  State<LansiaJadwalFragment> createState() => _LansiaJadwalFragmentState();
}

class _LansiaJadwalFragmentState extends State<LansiaJadwalFragment> {
  final _api = ApiService();
  List<ScheduleModel> _jadwalList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchJadwal();
  }

  Future<void> _fetchJadwal() async {
    setState(() => _loading = true);
    try {
      final response = await _api.getPosyanduSchedule();
      final body = ScheduleListResponse.fromJson(response.data);
      if (body.success) {
        setState(() {
          _jadwalList = body.schedules
              .where((j) => j.namaKegiatan.toLowerCase().contains('lansia'))
              .toList();
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LansiaColors.light,
      appBar: AppBar(
        title: const Text('Jadwal Posyandu Lansia'),
        backgroundColor: LansiaColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchJadwal,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: LansiaColors.primary))
          : RefreshIndicator(
              onRefresh: _fetchJadwal,
              color: LansiaColors.primary,
              child: _jadwalList.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 80),
                        Center(
                          child: Column(
                            children: [
                              Icon(Icons.event_busy, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('Belum ada jadwal posyandu lansia.',
                                  style: TextStyle(color: Colors.grey, fontSize: 15)),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _jadwalList.length,
                      itemBuilder: (ctx, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ScheduleAdapter(schedule: _jadwalList[i]),
                      ),
                    ),
            ),
    );
  }
}
