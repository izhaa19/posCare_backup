import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'EdukasiModel.dart';

class EdukasiAdapter extends StatelessWidget {
  final EdukasiModel article;
  final VoidCallback onTap;
  const EdukasiAdapter({super.key, required this.article, required this.onTap});

  Color _platformColor(String platform) {
    if (platform == 'youtube') return const Color(0xFFFF0000);
    if (platform == 'tiktok') return const Color(0xFF010101);
    return const Color(0xFF1565C0);
  }

  IconData _platformIcon(String platform) {
    if (platform == 'youtube') return Icons.play_circle_fill;
    if (platform == 'tiktok') return Icons.music_video;
    return Icons.article;
  }

  @override
  Widget build(BuildContext context) {
    final platform = article.platform.toLowerCase();
    final color = _platformColor(platform);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
              child: SizedBox(
                width: 110, height: 100,
                child: article.urlGambar.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: article.urlGambar,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: const Color(0xFFE3F2FD),
                            child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                        errorWidget: (_, __, ___) => Container(
                            color: const Color(0xFFE3F2FD),
                            child: Icon(_platformIcon(platform), size: 36, color: color)),
                      )
                    : Container(
                        color: const Color(0xFFE3F2FD),
                        child: Icon(_platformIcon(platform), size: 36, color: color)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(article.judul,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, height: 1.3),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    if (article.tanggalPublikasi.isNotEmpty)
                      Text(article.tanggalPublikasi,
                          style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(_platformIcon(platform), size: 12, color: color),
                          const SizedBox(width: 4),
                          Text(article.platform.toUpperCase(),
                              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.chevron_right, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
