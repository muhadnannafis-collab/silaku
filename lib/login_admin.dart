import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'beranda_admin.dart';
import 'widgets.dart';

class LoginAdminPage extends StatefulWidget {
  const LoginAdminPage({super.key});

  @override
  State<LoginAdminPage> createState() => _LoginAdminPageState();
}

class _LoginAdminPageState extends State<LoginAdminPage> {
  final _userCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    final username = _userCtrl.text.trim();
    final pw = _pwCtrl.text;
    if (username.isEmpty || pw.isEmpty) {
      showSnack(context, 'Username dan password wajib diisi');
      return;
    }

    setState(() => _loading = true);
    AdminLoginStatus status;
    try {
      status = await AuthService.loginAdmin(username, pw);
    } on AuthGagal catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, e.pesan);
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, 'Tidak bisa terhubung. Periksa koneksi internet.');
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);

    switch (status) {
      case AdminLoginStatus.emailTidakTerdaftar:
        showSnack(context, 'Username tidak ditemukan');
        return;
      case AdminLoginStatus.passwordSalah:
        showSnack(context, 'Password salah');
        return;
      case AdminLoginStatus.bukanAdmin:
        showSnack(context, 'Akun ini bukan admin');
        return;
      case AdminLoginStatus.berhasil:
        break;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const BerandaAdminPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(color: AppColors.text, icon: 'shield'),
                const SizedBox(height: 16),
                const Text(
                  'Login Admin',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Masuk untuk mengelola laporan pengguna.',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Username',
                  hintText: 'Masukkan username',
                  controller: _userCtrl,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Password',
                  hintText: 'Masukkan password',
                  controller: _pwCtrl,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _masuk(),
                ),
                const SizedBox(height: 16),
                AppButton(label: 'Masuk', onPressed: _masuk, loading: _loading),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Kembali ke login pengguna',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}