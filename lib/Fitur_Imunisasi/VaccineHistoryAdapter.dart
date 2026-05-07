import 'package:flutter/material.dart';
import 'VaccineHistoryResponse.dart';
import '../utils/DateUtils.dart';

class VaccineHistoryAdapter extends StatelessWidget {
  final VaccineRecord record;
  const VaccineHistoryAdapter({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF42A5F5)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.vaccines, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.namaVaksin,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(AppDateUtils.formatDate(record.tanggal),
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(width: 12),
                    const Icon(Icons.child_care, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('${record.umurBulan} bulan',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ]),
                  if (record.keterangan.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(record.keterangan,
                        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('✓', style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
