import 'package:flutter/material.dart';

import 'admin_nav.dart';
import 'admin_service.dart';
import 'app_colors.dart';
import 'barang_card.dart';
import 'detail_laporan_admin.dart';
import 'laporan_service.dart';
import 'widgets.dart';

class BerandaAdminPage extends StatefulWidget {
  const BerandaAdminPage({super.key});

  @override
  State<BerandaAdminPage> createState() => _BerandaAdminPageState();
}

class _BerandaAdminPageState extends State<BerandaAdminPage> {
  static const _maksTampil = 3;

  DataAdmin? _data;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final d = await AdminService.muat();
    if (mounted) setState(() => _data = d);
  }

  Future<void> _buka(Laporan l) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => DetailLaporanAdminPage(laporan: l)),
    );
    _muat();
  }

  Widget _statistik(String nilai, String label, Color warnaNilai, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nilai,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: warnaNilai,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _judul(String teks) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          teks,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        GestureDetector(
          onTap: () => bukaTabAdmin(context, 1),
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Lihat semua',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _daftar(List<Laporan> data, String kosong) {
    if (data.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              kosong,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
        ),
      ];
    }
    final d = _data!;
    final out = <Widget>[];
    for (var i = 0; i < data.length && i < _maksTampil; i++) {
      if (i > 0) out.add(const SizedBox(height: 12));
      final l = data[i];
      out.add(
        BarangCard(
          laporan: l,
          lencanaTambahan: d.sudahDitinjau(l) ? null : badgeBelumDitinjau(),
          onTap: () => _buka(l),
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: d == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  AppHeader(
                    title: 'Beranda Admin',
                    onProfile: () => dialogProfilAdmin(context),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statistik('${d.masuk.length}', 'Laporan Masuk',
                          AppColors.primary, AppColors.primaryLight),
                      const SizedBox(width: 10),
                      _statistik('${d.semua.length}', 'Total Laporan',
                          AppColors.text, AppColors.gray),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _judul('Laporan Masuk'),
                  const SizedBox(height: 12),
                  ..._daftar(d.masuk, 'Tidak ada laporan baru'),
                  const SizedBox(height: 12),
                  _judul('Daftar Laporan Barang'),
                  const SizedBox(height: 12),
                  ..._daftar(d.semua, 'Belum ada laporan'),
                ],
              ),
      ),
      bottomNavigationBar: const AdminBottomNav(aktif: 0),
    );
  }
}