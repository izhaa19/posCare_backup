import 'package:flutter/material.dart';
import 'KunjunganLansia.dart';
import 'LansiaColors.dart';
import '../utils/DateUtils.dart';

class KunjunganAdapter extends StatefulWidget {
  final KunjunganLansia kunjungan;
  final bool initiallyExpanded;

  const KunjunganAdapter({
    super.key,
    required this.kunjungan,
    this.initiallyExpanded = false,
  });

  @override
  State<KunjunganAdapter> createState() => _KunjunganAdapterState();
}

class _KunjunganAdapterState extends State<KunjunganAdapter> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.kunjungan;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          //Header
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: LansiaColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.calendar_today,
                      size: 16, color: LansiaColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppDateUtils.formatDate(k.tanggalKunjungan),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: LansiaColors.dark),
                      ),
                      // Ringkasan singkat di header
                      Text(
                        _buildSummary(k),
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Badge keluhan
                if (k.adaKeluhan)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Keluhan',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold)),
                  ),
                Icon(
                  _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.grey,
                  size: 20,
                ),
              ]),
            ),
          ),

          //Detail (hanya muncul saat expanded)
          if (_expanded) ...[
            const Divider(height: 1, indent: 14, endIndent: 14),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Grid data kesehatan
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (k.tekananDarah != null)
                        _healthCard(Icons.favorite, 'Tekanan Darah',
                            k.tekananDarah!, k.getStatusTensiDisplay(),
                            _statusColor(k.statusTensi)),
                      if (k.gulaDarah != null)
                        _healthCard(Icons.water_drop, 'Gula Darah',
                            '${k.gulaDarah} mg/dL', k.getStatusGulaDisplay(),
                            _statusColor(k.statusGula)),
                      if (k.beratBadan != null)
                        _healthCard(Icons.monitor_weight, 'Berat Badan',
                            '${k.beratBadan} kg', '', LansiaColors.primary),
                      if (k.tinggiBadan != null)
                        _healthCard(Icons.height, 'Tinggi Badan',
                            '${k.tinggiBadan} cm', '', const Color(0xFF0EA5E9)),
                      if (k.kolesterol != null)
                        _healthCard(Icons.bloodtype, 'Kolesterol',
                            '${k.kolesterol} mg/dL', k.getStatusKolesterolDisplay(),
                            _statusColor(k.statusKolesterol)),
                      if (k.asamUrat != null)
                        _healthCard(Icons.science, 'Asam Urat',
                            '${k.asamUrat} mg/dL', k.getStatusAsamUratDisplay(),
                            _statusColor(k.statusAsamUrat)),
                    ],
                  ),

                  // Keluhan
                  if (k.keluhan != null && k.keluhan!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline, size: 14, color: Colors.orange),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text('Keluhan: ${k.keluhan}',
                                style: const TextStyle(fontSize: 12, color: Colors.black87)),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Catatan bidan
                  if (k.catatanBidan != null && k.catatanBidan!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Catatan Bidan: ${k.catatanBidan}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],

                  // Obat diberikan
                  if (k.obatDiberikan.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.medication, size: 14, color: Color(0xFF6366F1)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('Obat yang diberikan: ${k.obatDiberikan.join(", ")}',
                              style: const TextStyle(fontSize: 12, color: Colors.black87)),
                        ),
                      ],
                    ),
                  ],

                  // Vitamin diberikan
                  if (k.vitaminDiberikan.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.local_pharmacy, size: 14, color: Color(0xFF10B981)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('Vitamin yang diberikan: ${k.vitaminDiberikan.join(", ")}',
                              style: const TextStyle(fontSize: 12, color: Colors.black87)),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Ringkasan singkat untuk header
  String _buildSummary(KunjunganLansia k) {
    final parts = <String>[];
    if (k.tekananDarah != null) parts.add('TD: ${k.tekananDarah}');
    if (k.gulaDarah != null) parts.add('GD: ${k.gulaDarah}');
    if (k.beratBadan != null) parts.add('BB: ${k.beratBadan} kg');
    if (parts.isEmpty) return 'Tap untuk lihat detail';
    return parts.join(' • ');
  }

  Widget _healthCard(IconData icon, String label, String value,
      String status, Color color) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 130, maxWidth: 160),
      child: Container(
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
              Flexible(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 10, color: color, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            if (status.isNotEmpty)
              Text(status,
                  style: TextStyle(fontSize: 10, color: color),
                  overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String? status) {
    if (status == null) return LansiaColors.primary;
    if (status.contains('normal')) return const Color(0xFF10B981);
    if (status.contains('tinggi') || status.contains('hipertensi')) return Colors.red;
    if (status.contains('pre') || status.contains('batas')) return Colors.orange;
    return Colors.grey;
  }
}
