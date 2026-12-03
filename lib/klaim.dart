import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'foto.dart';
import 'klaim_service.dart';
import 'laporan_service.dart';
import 'widgets.dart';

class KlaimPage extends StatefulWidget {
  const KlaimPage({super.key, required this.laporan});

  final Laporan laporan;

  @override
  State<KlaimPage> createState() => _KlaimPageState();
}

class _KlaimPageState extends State<KlaimPage> {
  final _deskripsiCtrl = TextEditingController();
  String? _bukti;
  bool _loading = false;

  @override
  void dispose() {
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihBukti() async {
    final foto = await pilihFotoBase64();
    if (foto != null && mounted) setState(() => _bukti = foto);
  }

  Future<void> _kirim() async {
    final deskripsi = _deskripsiCtrl.text.trim();
    if (_bukti == null) {
      showSnack(context, 'Unggah foto/gambar bukti terlebih dahulu');
      return;
    }
    if (deskripsi.isEmpty) {
      showSnack(context, 'Deskripsi wajib diisi');
      return;
    }

    setState(() => _loading = true);
    final user = await AuthService.currentUser();
    if (user == null) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, 'Sesi berakhir, silakan masuk lagi');
      return;
    }

    try {
      await KlaimService.ajukan(
        laporan: widget.laporan,
        user: user,
        deskripsi: deskripsi,
        bukti: _bukti!,
      );
    } on KlaimException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, e.pesan);
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, 'Gagal mengirim klaim. Coba pakai foto yang lebih kecil.');
      return;
    }
    if (!mounted) return;
    showSnack(context, 'Klaim berhasil dikirim. Pembuat laporan akan memeriksanya.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const BackHeader(title: 'Klaim'),
                    const SizedBox(height: 16),
                    const Text(
                      'Bukti Foto / Gambar',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    UploadBox(
                      height: 190,
                      label: 'Ketuk untuk unggah foto/gambar bukti',
                      base64: _bukti,
                      onTap: _pilihBukti,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Deskripsi',
                      hintText: 'Jelaskan bukti kepemilikan barang...',
                      controller: _deskripsiCtrl,
                      height: 140,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Batal',
                      type: AppButtonType.gray,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: 'Kirim Klaim',
                      onPressed: _kirim,
                      loading: _loading,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}