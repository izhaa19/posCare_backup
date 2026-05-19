import 'package:flutter/material.dart';
import 'ScheduleModel.dart';

class ScheduleAdapter extends StatelessWidget {
  final ScheduleModel schedule;
  const ScheduleAdapter({super.key, required this.schedule});

  // Tentukan warna berdasarkan tanggal
  _ScheduleTheme _getTheme() {
    try {
      final jadwalDate = DateTime.parse(schedule.tanggal);
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);
      final jadwalOnly = DateTime(jadwalDate.year, jadwalDate.month, jadwalDate.day);

      if (jadwalOnly.isAtSameMomentAs(todayOnly)) {
        // Hari ini — hijau dengan badge "Hari Ini"
        return _ScheduleTheme(
          gradient: const LinearGradient(
            colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          badge: '🔔 Hari Ini',
          badgeColor: Colors.white.withValues(alpha: 0.3),
        );
      } else if (jadwalOnly.isBefore(todayOnly)) {
        // Sudah lewat — abu-abu
        return _ScheduleTheme(
          gradient: const LinearGradient(
            colors: [Color(0xFF616161), Color(0xFF9E9E9E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          badge: 'Selesai',
          badgeColor: Colors.white.withValues(alpha: 0.2),
        );
      } else {
        // Akan datang — biru
        return _ScheduleTheme(
          gradient: const LinearGradient(
            colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          badge: schedule.status,
          badgeColor: Colors.white.withValues(alpha: 0.25),
        );
      }
    } catch (_) {
      return _ScheduleTheme(
        gradient: const LinearGradient(
          colors: [Color(0xFF757575), Color(0xFF9E9E9E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        badge: schedule.status,
        badgeColor: Colors.white.withValues(alpha: 0.2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = _getTheme();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: theme.badgeColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                theme.badge,
                style: const TextStyle(
                    fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 6),
            // Nama kegiatan — max 2 baris
            Expanded(
              child: Text(
                schedule.namaKegiatan,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Info tanggal, waktu, lokasi
            Row(children: [
              const Icon(Icons.calendar_today, size: 11, color: Colors.white70),
              const SizedBox(width: 4),
              Flexible(
                child: Text(_formatDate(schedule.tanggal),
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.access_time, size: 11, color: Colors.white70),
              const SizedBox(width: 4),
              Flexible(
                child: Text(schedule.waktuMulai,
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.location_on, size: 11, color: Colors.white70),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  schedule.lokasi,
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final d = DateTime.parse(raw);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return raw;
    }
  }
}

class _ScheduleTheme {
  final LinearGradient gradient;
  final String badge;
  final Color badgeColor;

  _ScheduleTheme({
    required this.gradient,
    required this.badge,
    required this.badgeColor,
  });
}
