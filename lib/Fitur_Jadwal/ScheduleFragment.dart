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
        // Jika Unauthorized (tidak punya akses), diam saja — tidak tampilkan error
        final msg = body.message.toLowerCase();
        if (msg.contains('unauthorized') || msg.contains('role')) {
          setState(() { _loading = false; });
        } else {
          setState(() { _error = body.message; _loading = false; });
        }
      }
    } catch (e) {
      setState(() { _error = 'Koneksi gagal. Coba lagi nanti.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    // Error koneksi — tampilkan card rapi, bukan teks mentah
    if (_error != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
        ),
        child: Row(children: [
          const Icon(Icons.wifi_off_outlined, color: Colors.orange, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_error!,
                style: const TextStyle(fontSize: 13, color: Colors.grey)),
          ),
          TextButton(
            onPressed: _loadScheduleData,
            child: const Text('Coba Lagi',
                style: TextStyle(fontSize: 12, color: Color(0xFF1565C0))),
          ),
        ]),
      );
    }

    // Tidak ada jadwal — tampilkan info singkat
    if (_schedules.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
        ),
        child: const Row(children: [
          Icon(Icons.event_busy_outlined, color: Colors.grey, size: 22),
          SizedBox(width: 10),
          Text('Belum ada jadwal posyandu yang akan datang.',
              style: TextStyle(fontSize: 13, color: Colors.grey)),
        ]),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 140, maxHeight: 160),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _schedules.length,
        itemBuilder: (ctx, i) => SizedBox(
          width: MediaQuery.of(ctx).size.width * 0.70,
          child: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ScheduleAdapter(schedule: _schedules[i]),
          ),
        ),
      ),
    );
  }
}
