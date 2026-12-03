import 'package:flutter/material.dart';

import 'admin_nav.dart';
import 'admin_service.dart';
import 'app_colors.dart';
import 'barang_card.dart';
import 'detail_laporan_admin.dart';
import 'laporan_service.dart';
import 'widgets.dart';

class DaftarLaporanAdminPage extends StatefulWidget {
  const DaftarLaporanAdminPage({super.key});

  @override
  State<DaftarLaporanAdminPage> createState() => _DaftarLaporanAdminPageState();
}

class _DaftarLaporanAdminPageState extends State<DaftarLaporanAdminPage> {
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

  List<Widget> _daftar(DataAdmin d) {
    if (d.semua.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Text(
              'Belum ada laporan',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
        ),
      ];
    }
    final out = <Widget>[];
    for (var i = 0; i < d.semua.length; i++) {
      if (i > 0) out.add(const SizedBox(height: 12));
      final l = d.semua[i];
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
                  const AppHeader(title: 'Daftar Laporan'),
                  const SizedBox(height: 12),
                  ..._daftar(d),
                ],
              ),
      ),
      bottomNavigationBar: const AdminBottomNav(aktif: 1),
    );
  }
}