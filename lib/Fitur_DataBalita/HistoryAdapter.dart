import 'package:flutter/material.dart';
import 'PengukuranHistory.dart';
import '../utils/DateUtils.dart';

class HistoryAdapter extends StatelessWidget {
  final PengukuranHistory history;
  const HistoryAdapter({super.key, required this.history});

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('baik') || s.contains('normal')) return const Color(0xFF43A047);
    if (s.contains('kurang')) return const Color(0xFFFFA726);
    if (s.contains('buruk') || s.contains('stunting')) return const Color(0xFFE53935);
    return const Color(0xFF9E9E9E);
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(history.statusGizi);
    return SizedBox(
      width: 155,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 8, offset: const Offset(0, 2))],
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.calendar_today, size: 11, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(child: Text(AppDateUtils.formatDate(history.tanggalUkur),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF1565C0)))),
              ]),
              const Divider(height: 10),
              _row(Icons.monitor_weight, 'BB', '${history.bb.toStringAsFixed(1)} kg'),
              _row(Icons.height, 'TB', '${history.tb.toStringAsFixed(1)} cm'),
              _row(Icons.circle_outlined, 'LK', '${history.lk.toStringAsFixed(1)} cm'),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(history.statusGizi.isEmpty ? '-' : history.statusGizi,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Icon(icon, size: 11, color: Colors.grey),
          const SizedBox(width: 4),
          Text('$label: ', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      );
}
