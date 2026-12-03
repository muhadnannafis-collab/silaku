import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'otp.dart';
import 'widgets.dart';

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});

  @override
  State<RegistrasiPage> createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _lanjutkan() async {
    final email = _emailCtrl.text.trim();
    final pw = _pwCtrl.text;
    final nama = _namaCtrl.text.trim();

    if (email.isEmpty || pw.isEmpty || nama.isEmpty) {
      showSnack(context, 'Semua data wajib diisi');
      return;
    }
    if (!AuthService.isValidEmail(email)) {
      showSnack(context, 'Masukkan email yang valid');
      return;
    }
    if (pw.length < 6) {
      showSnack(context, 'Password minimal 6 karakter');
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService.mulaiRegistrasi(
        email: email,
        password: pw,
        username: nama,
      );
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

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpPage(email: AuthService.normalize(email)),
      ),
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
                const Text(
                  'Buat Akun',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Isi data berikut untuk mendaftar.',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Masuk Menggunakan Email',
                  hintText: 'Masukkan email',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Buat Password',
                  hintText: 'Buat password',
                  controller: _pwCtrl,
                  obscure: true,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Nama Pengguna',
                  hintText: 'Masukkan nama pengguna',
                  controller: _namaCtrl,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _lanjutkan(),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Lanjutkan',
                  onPressed: _lanjutkan,
                  loading: _loading,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Sudah punya akun? Masuk',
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