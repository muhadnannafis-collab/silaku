import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'barang_card.dart';
import 'detail_laporan.dart';
import 'laporan_service.dart';
import 'login.dart';
import 'user_nav.dart';
import 'widgets.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  AppUser? _user;
  List<Laporan>? _laporan;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final user = await AuthService.currentUser();
    if (user == null) return;
    final semua = await LaporanService.semua();
    if (!mounted) return;
    setState(() {
      _user = user;
      _laporan = semua.where((l) => l.pelapor == user.identifier).toList();
    });
  }

  Future<void> _keluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu bisa masuk lagi kapan saja.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _info() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const AppIcon('user', size: 48, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            _user?.username ?? '',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          // Menampilkan email yang dipakai saat registrasi.
          Text(
            _user?.email ?? '',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  List<Widget> _daftarLaporan() {
    final data = _laporan;
    if (data == null) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (data.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(
              'Kamu belum membuat laporan',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
        ),
      ];
    }
    final out = <Widget>[];
    for (var i = 0; i < data.length; i++) {
      if (i > 0) out.add(const SizedBox(height: 12));
      final l = data[i];
      out.add(
        BarangCard(
          laporan: l,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DetailLaporanPage(laporan: l)),
          ),
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            const AppHeader(title: 'Profil'),
            const SizedBox(height: 12),
            _info(),
            const SizedBox(height: 12),
            const Text(
              'Laporan Saya',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ..._daftarLaporan(),
            const SizedBox(height: 12),
            AppButton(
              label: 'Keluar',
              type: AppButtonType.outline,
              height: 44,
              onPressed: _keluar,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const UserBottomNav(aktif: 5),
    );
  }
}