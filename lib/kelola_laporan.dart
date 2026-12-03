import 'package:flutter/material.dart';

import 'admin_service.dart';
import 'app_colors.dart';
import 'barang_card.dart';
import 'laporan_service.dart';
import 'widgets.dart';

class KelolaLaporanPage extends StatefulWidget {
  const KelolaLaporanPage({super.key, required this.laporan});

  final Laporan laporan;

  @override
  State<KelolaLaporanPage> createState() => _KelolaLaporanPageState();
}

class _KelolaLaporanPageState extends State<KelolaLaporanPage> {
  final _alasanCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _alasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _konfirmasi() async {
    final alasan = _alasanCtrl.text.trim();
    if (alasan.isEmpty) {
      showSnack(context, 'Deskripsi pelanggaran wajib diisi');
      return;
    }

    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus postingan?'),
        content: const Text(
          'Laporan akan dihapus dari aplikasi dan pembuatnya akan diberi tahu. '
          'Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;

    setState(() => _loading = true);
    try {
      await AdminService.tindakPelanggaran(widget.laporan, alasan);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, 'Gagal menghapus postingan. Coba lagi.');
      return;
    }
    if (!mounted) return;
    showSnack(context, 'Postingan dihapus. Pembuat laporan sudah diberi tahu.');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            const BackHeader(title: 'Kelola Laporan'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.redLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const AppIcon('warn', size: 26, color: AppColors.red),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hapus Postingan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.red,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Postingan akan dihapus dari aplikasi dan pengguna akan diberi tahu.',
                          style:
                              TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            BarangCard(laporan: widget.laporan),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Deskripsi Pelanggaran',
              hintText: 'Tuliskan alasan pelanggaran...',
              controller: _alasanCtrl,
              height: 150,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 160,
                child: AppButton(
                  label: 'Konfirmasi',
                  type: AppButtonType.destructive,
                  loading: _loading,
                  onPressed: _konfirmasi,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}