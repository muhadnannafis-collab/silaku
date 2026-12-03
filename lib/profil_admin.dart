import 'package:flutter/material.dart';

import 'admin_nav.dart';
import 'admin_service.dart';
import 'app_colors.dart';
import 'auth_service.dart';
import 'login.dart';
import 'widgets.dart';

class ProfilAdminPage extends StatefulWidget {
  const ProfilAdminPage({super.key});

  @override
  State<ProfilAdminPage> createState() => _ProfilAdminPageState();
}

class _ProfilAdminPageState extends State<ProfilAdminPage> {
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

  Future<void> _keluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun admin?'),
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
    await AuthService.logoutAdmin();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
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

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            const AppHeader(title: 'Profil'),
            const SizedBox(height: 12),
            Padding(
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
                    child: const AppIcon('user',
                        size: 48, color: AppColors.primary),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Administrator',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _statistik('${d?.masuk.length ?? 0}', 'Laporan Masuk',
                    AppColors.primary, AppColors.primaryLight),
                const SizedBox(width: 10),
                _statistik('${d?.semua.length ?? 0}', 'Total Laporan',
                    AppColors.text, AppColors.gray),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Keluar',
              type: AppButtonType.outline,
              height: 46,
              onPressed: _keluar,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(aktif: 2),
    );
  }
}