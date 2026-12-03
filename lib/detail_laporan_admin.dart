import 'package:flutter/material.dart';

import 'admin_service.dart';
import 'app_colors.dart';
import 'kelola_laporan.dart';
import 'laporan_service.dart';
import 'widgets.dart';

class DetailLaporanAdminPage extends StatefulWidget {
  const DetailLaporanAdminPage({super.key, required this.laporan});

  final Laporan laporan;

  @override
  State<DetailLaporanAdminPage> createState() => _DetailLaporanAdminPageState();
}

class _DetailLaporanAdminPageState extends State<DetailLaporanAdminPage> {
  bool _ditinjau = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final set = await LaporanService.idDitinjau();
    if (mounted) setState(() => _ditinjau = set.contains(widget.laporan.id));
  }

  Future<void> _tandaiAman() async {
    setState(() => _loading = true);
    await AdminService.tandaiAman(widget.laporan.id);
    if (!mounted) return;
    showSnack(context, 'Laporan ditandai aman');
    Navigator.of(context).pop(true);
  }

  Future<void> _tindakLanjuti() async {
    final dihapus = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KelolaLaporanPage(laporan: widget.laporan),
      ),
    );
    if (dihapus == true && mounted) Navigator.of(context).pop(true);
  }

  Widget _baris(String label, Widget nilai) {
    return Row(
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
    final l = widget.laporan;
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
              height: 190,
              radius: 16,
              iconSize: 48,
              base64: l.foto,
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
                  _baris('Nama barang', _teks(l.nama)),
                  const SizedBox(height: 10),
                  _baris('Kategori', _teks(l.kategori)),
                  const SizedBox(height: 10),
                  _baris('Warna', _teks(l.warna)),
                  const SizedBox(height: 10),
                  _baris('Lokasi', _teks(l.lokasi)),
                  const SizedBox(height: 10),
                  _baris('Tanggal', _teks(formatTanggal(l.tanggal))),
                  const SizedBox(height: 10),
                  _baris('Status', StatusBadge(l.status)),
                  const SizedBox(height: 10),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Text(l.deskripsi, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_ditinjau)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Laporan ini sudah ditandai aman.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.green,
                  ),
                ),
              )
            else
              AppButton(
                label: 'Tandai sebagai Aman',
                type: AppButtonType.success,
                loading: _loading,
                onPressed: _tandaiAman,
              ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Tindak Lanjuti Pelanggaran',
              type: AppButtonType.destructive,
              onPressed: _tindakLanjuti,
            ),
          ],
        ),
      ),
    );
  }
}