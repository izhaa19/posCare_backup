import 'package:flutter/material.dart';
import 'KunjunganLansia.dart';
import 'LansiaColors.dart';
import '../utils/DateUtils.dart';

class KunjunganAdapter extends StatelessWidget {
  final KunjunganLansia kunjungan;
  const KunjunganAdapter({super.key, required this.kunjungan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header tanggal
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: LansiaColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.calendar_today,
                      size: 18, color: LansiaColors.primary),
                ),
                const SizedBox(width: 10),
                Text(
                  AppDateUtils.formatDate(kunjungan.tanggalKunjungan),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: LansiaColors.dark),
                ),
                const Spacer(),
                if (kunjungan.adaKeluhan)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Ada Keluhan',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            const Divider(height: 16),

            // Data kesehatan
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (kunjungan.tekananDarah != null)
                  _healthCard(
                    Icons.favorite,
                    'Tekanan Darah',
                    kunjungan.tekananDarah!,
                    kunjungan.getStatusTensiDisplay(),
                    _statusColor(kunjungan.statusTensi),
                  ),
                if (kunjungan.gulaDarah != null)
                  _healthCard(
                    Icons.water_drop,
                    'Gula Darah',
                    '${kunjungan.gulaDarah} mg/dL',
                    kunjungan.getStatusGulaDisplay(),
                    _statusColor(kunjungan.statusGula),
                  ),
                if (kunjungan.beratBadan != null)
                  _healthCard(
                    Icons.monitor_weight,
                    'Berat Badan',
                    '${kunjungan.beratBadan} kg',
                    '',
                    LansiaColors.primary,
                  ),
                if (kunjungan.kolesterol != null)
                  _healthCard(
                    Icons.bloodtype,
                    'Kolesterol',
                    '${kunjungan.kolesterol} mg/dL',
                    kunjungan.getStatusKolesterolDisplay(),
                    _statusColor(kunjungan.statusKolesterol),
                  ),
                if (kunjungan.asamUrat != null)
                  _healthCard(
                    Icons.science,
                    'Asam Urat',
                    '${kunjungan.asamUrat} mg/dL',
                    kunjungan.getStatusAsamUratDisplay(),
                    _statusColor(kunjungan.statusAsamUrat),
                  ),
              ],
            ),

            if (kunjungan.keluhan != null && kunjungan.keluhan!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline,
                        size: 14, color: Colors.orange),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Keluhan: ${kunjungan.keluhan}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (kunjungan.catatanBidan != null &&
                kunjungan.catatanBidan!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Catatan: ${kunjungan.catatanBidan}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _healthCard(
      IconData icon, String label, String value, String status, Color color) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          if (status.isNotEmpty)
            Text(status,
                style: TextStyle(fontSize: 10, color: color)),
        ],
      ),
    );
  }

  Color _statusColor(String? status) {
    if (status == null) return LansiaColors.primary;
    if (status.contains('normal')) return const Color(0xFF10B981);
    if (status.contains('tinggi') || status.contains('hipertensi'))
      return Colors.red;
    if (status.contains('pre') || status.contains('batas'))
      return Colors.orange;
    return Colors.grey;
  }
}
