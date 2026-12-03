import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'klaim.dart';
import 'laporan_service.dart';
import 'widgets.dart';

class DetailLaporanPage extends StatelessWidget {
  const DetailLaporanPage({super.key, required this.laporan});

  final Laporan laporan;

  Widget _baris(String label, Widget nilai) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Align(alignment: Alignment.centerLeft, child: nilai)),
      ],
    );
  }

  Widget _teks(String t) => Text(
        t,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            const BackHeader(title: 'Detail Laporan'),
            const SizedBox(height: 12),
            FotoBox(
              width: double.infinity,
              height: 210,
              radius: 16,
              iconSize: 48,
              base64: laporan.foto,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _baris('Nama barang', _teks(laporan.nama)),
                  const SizedBox(height: 10),
                  _baris('Kategori', _teks(laporan.kategori)),
                  const SizedBox(height: 10),
                  _baris('Warna', _teks(laporan.warna)),
                  const SizedBox(height: 10),
                  _baris('Lokasi', _teks(laporan.lokasi)),
                  const SizedBox(height: 10),
                  _baris('Tanggal', _teks(formatTanggal(laporan.tanggal))),
                  const SizedBox(height: 10),
                  _baris('Status', StatusBadge(laporan.status)),
                  const SizedBox(height: 10),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Text(laporan.deskripsi, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Klaim',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => KlaimPage(laporan: laporan),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}