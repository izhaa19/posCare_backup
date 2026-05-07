import 'package:flutter/material.dart';
import 'LansiaModel.dart';
import 'LansiaColors.dart';
import '../utils/DateUtils.dart';

class LansiaAdapter extends StatelessWidget {
  final LansiaModel lansia;
  final VoidCallback onTap;

  const LansiaAdapter({super.key, required this.lansia, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final usia = lansia.getUsia();
    final isLaki = lansia.jenisKelamin.toUpperCase() == 'L';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LansiaColors.headerGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    lansia.namaLengkap.isNotEmpty
                        ? lansia.namaLengkap[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lansia.namaLengkap,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${lansia.getGenderDisplay()} • $usia tahun',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        _badge(
                          isLaki ? Icons.male : Icons.female,
                          isLaki ? 'Laki-laki' : 'Perempuan',
                          isLaki ? Colors.blue : Colors.pink,
                        ),
                        if (lansia.namaWali.isNotEmpty)
                          _badge(
                            Icons.people_outline,
                            lansia.namaWali,
                            LansiaColors.primary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(IconData icon, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 3),
            Text(label,
                style: TextStyle(
                    fontSize: 10, color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
