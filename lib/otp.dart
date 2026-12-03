import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'login.dart';
import 'widgets.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key, required this.email});

  /// Email tujuan kode OTP (kode sudah dikirim saat registrasi).
  final String email;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  static const _panjang = 6;

  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _sisa = 60;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _mulaiTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showSnack(context, 'Kode OTP dikirim ke ${widget.email}. Cek juga folder spam.');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _mulaiTimer() {
    _timer?.cancel();
    setState(() => _sisa = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_sisa <= 1) {
        t.cancel();
      }
      setState(() => _sisa = _sisa - 1);
    });
  }

  String get _waktu {
    final m = (_sisa ~/ 60).toString().padLeft(2, '0');
    final s = (_sisa % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _kirimUlang() async {
    try {
      await AuthService.kirimUlangOtp(widget.email);
    } on AuthGagal catch (e) {
      if (mounted) showSnack(context, e.pesan);
      return;
    } catch (_) {
      if (mounted) {
        showSnack(context, 'Tidak bisa terhubung. Periksa koneksi internet.');
      }
      return;
    }
    if (!mounted) return;
    _ctrl.clear();
    _mulaiTimer();
    showSnack(context, 'Kode baru dikirim ke ${widget.email}');
  }

  Future<void> _buatAkun() async {
    final kode = _ctrl.text;
    if (kode.length < _panjang) {
      showSnack(context, 'Masukkan $_panjang digit kode OTP');
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService.verifikasiOtp(widget.email, kode);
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

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            const LoginPage(infoMessage: 'Akun berhasil dibuat. Silakan masuk.'),
      ),
      (route) => false,
    );
  }

  Widget _kotak(int i) {
    final teks = _ctrl.text;
    final isi = i < teks.length ? teks[i] : '';
    final aktif = _focus.hasFocus &&
        i == (teks.length >= _panjang ? _panjang - 1 : teks.length);
    return Expanded(
      child: Container(
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: aktif ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          isi,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kotak = <Widget>[];
    for (var i = 0; i < _panjang; i++) {
      if (i > 0) kotak.add(const SizedBox(width: 10));
      kotak.add(_kotak(i));
    }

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
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const AppIcon('chat',
                      size: 34, color: AppColors.primary),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Verifikasi OTP',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Text(
                  'Kami mengirim kode OTP ke ${widget.email}',
                  style:
                      const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 58,
                  child: Stack(
                    children: [
                      Row(children: kotak),
                      // Input asli (transparan) di atas kotak-kotak.
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0,
                          child: TextField(
                            controller: _ctrl,
                            focusNode: _focus,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            maxLength: _panjang,
                            enableInteractiveSelection: false,
                            showCursor: false,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(_panjang),
                            ],
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              counterText: '',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: _sisa > 0
                      ? Text(
                          'Kirim ulang kode dalam $_waktu',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.muted),
                        )
                      : GestureDetector(
                          onTap: _kirimUlang,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              'Kirim ulang kode',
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
                const SizedBox(height: 16),
                AppButton(
                  label: 'Buat Akun',
                  onPressed: _buatAkun,
                  loading: _loading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}