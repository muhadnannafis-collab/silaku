import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'laporan_service.dart';
import 'widgets.dart';

/// Kartu satu barang: foto di kiri, nama - tanggal - status di kanan.
class BarangCard extends StatelessWidget {
  const BarangCard({
    super.key,
    required this.laporan,
    this.onTap,
    this.lencanaTambahan,
  });

  final Laporan laporan;
  final VoidCallback? onTap;

  /// Label tambahan di samping status (dipakai admin: "Belum ditinjau").
  final Widget? lencanaTambahan;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            FotoBox(
              width: 72,
              height: 72,
              radius: 12,
              iconSize: 26,
              base64: laporan.foto,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    laporan.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${laporan.status} - ${formatTanggal(laporan.tanggal)}',
                    style:
                        const TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StatusBadge(laporan.status),
                      if (lencanaTambahan != null) ...[
                        const SizedBox(width: 6),
                        lencanaTambahan!,
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}