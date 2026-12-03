import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'beranda.dart';
import 'beranda_admin.dart';
import 'login_admin.dart';
import 'registrasi.dart';
import 'widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.infoMessage});

  /// Pesan singkat (mis. "Akun berhasil dibuat") yang ditampilkan saat halaman dibuka.
  final String? infoMessage;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final msg = widget.infoMessage;
    if (msg != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showSnack(context, msg);
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    final email = _emailCtrl.text.trim();
    final pw = _pwCtrl.text;
    if (email.isEmpty || pw.isEmpty) {
      showSnack(context, 'Email dan password wajib diisi');
      return;
    }

    setState(() => _loading = true);
    LoginResult hasil;
    try {
      hasil = await AuthService.login(email, pw);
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

    switch (hasil.status) {
      case LoginStatus.emailTidakTerdaftar:
        showSnack(context, 'Email belum terdaftar');
        return;
      case LoginStatus.passwordSalah:
        showSnack(context, 'Password salah');
        return;
      case LoginStatus.berhasil:
        break;
    }

    final tujuan = (hasil.user?.isAdmin ?? false)
        ? const BerandaAdminPage()
        : const BerandaPage();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => tujuan),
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
                const AppLogo(),
                const SizedBox(height: 16),
                const Text(
                  'Selamat Datang',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Masuk untuk melaporkan atau mencari barang yang hilang.',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Email',
                  hintText: 'Masukkan email',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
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
                const SizedBox(
                  width: double.infinity,
                  child: Text(
                    'Belum punya akun?',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Buat Akun',
                  type: AppButtonType.outline,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegistrasiPage()),
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Masuk sebagai Admin',
                  type: AppButtonType.gray,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginAdminPage()),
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