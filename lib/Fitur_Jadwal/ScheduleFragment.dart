import 'package:flutter/material.dart';
import '../ApiService.dart';
import 'ScheduleListResponse.dart';
import 'ScheduleModel.dart';
import 'ScheduleAdapter.dart';

class ScheduleFragment extends StatefulWidget {
  const ScheduleFragment({super.key});

  @override
  State<ScheduleFragment> createState() => _ScheduleFragmentState();
}

class _ScheduleFragmentState extends State<ScheduleFragment> {
  final _api = ApiService();
  List<ScheduleModel> _schedules = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadScheduleData();
  }

  Future<void> _loadScheduleData() async {
    setState(() { _loading = true; _error = null; });
    try {
      final response = await _api.getPosyanduSchedule();
      final body = ScheduleListResponse.fromJson(response.data);
      if (body.success) {
        setState(() { _schedules = body.schedules; _loading = false; });
      } else {
        setState(() { _error = 'Gagal memuat data: ${body.message}'; _loading = false; });
      }
    } catch (e) {
      setState(() { _error = 'Koneksi gagal. Coba lagi nanti.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));
    if (_schedules.isEmpty) {
      return const Center(child: Text('Belum ada jadwal Posyandu yang akan datang.'));
    }
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _schedules.length,
        itemBuilder: (ctx, i) => ScheduleAdapter(schedule: _schedules[i]),
      ),
    );
  }
}
