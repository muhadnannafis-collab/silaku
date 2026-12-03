import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'foto.dart';
import 'laporan_service.dart';
import 'user_nav.dart';
import 'widgets.dart';

class LaporBarangPage extends StatefulWidget {
  const LaporBarangPage({super.key});

  @override
  State<LaporBarangPage> createState() => _LaporBarangPageState();
}

class _LaporBarangPageState extends State<LaporBarangPage> {
  final _namaCtrl = TextEditingController();
  final _kategoriCtrl = TextEditingController();
  final _warnaCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _tanggalCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();

  String _status = 'Hilang';
  DateTime? _tanggal;
  String? _foto;
  bool _loading = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _kategoriCtrl.dispose();
    _warnaCtrl.dispose();
    _lokasiCtrl.dispose();
    _tanggalCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihKategori() async {
    FocusScope.of(context).unfocus();
    final hasil = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Pilih Kategori',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              for (final k in kategoriList)
                ListTile(
                  title: Text(k),
                  onTap: () => Navigator.pop(ctx, k),
                ),
            ],
          ),
        ),
      ),
    );
    if (hasil != null) setState(() => _kategoriCtrl.text = hasil);
  }

  Future<void> _pilihTanggal() async {
    FocusScope.of(context).unfocus();
    final sekarang = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? sekarang,
      firstDate: DateTime(2020),
      lastDate: sekarang,
    );
    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
        _tanggalCtrl.text = formatTanggalInput(hasil);
      });
    }
  }

  Future<void> _pilihFoto() async {
    final foto = await pilihFotoBase64();
    if (foto != null && mounted) setState(() => _foto = foto);
  }

  Future<void> _kirim() async {
    final nama = _namaCtrl.text.trim();
    final warna = _warnaCtrl.text.trim();
    final lokasi = _lokasiCtrl.text.trim();
    final deskripsi = _deskripsiCtrl.text.trim();

    if (nama.isEmpty ||
        _kategoriCtrl.text.isEmpty ||
        warna.isEmpty ||
        lokasi.isEmpty ||
        _tanggal == null ||
        deskripsi.isEmpty) {
      showSnack(context, 'Lengkapi semua data laporan terlebih dahulu');
      return;
    }

    setState(() => _loading = true);
    final user = await AuthService.currentUser();
    try {
      await LaporanService.tambah(
        Laporan(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          nama: nama,
          kategori: _kategoriCtrl.text,
          warna: warna,
          lokasi: lokasi,
          tanggal: _tanggal!,
          status: _status,
          deskripsi: deskripsi,
          foto: _foto,
          pelapor: user?.identifier ?? '',
          pelaporNama: user?.username ?? '',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, 'Gagal menyimpan laporan. Coba pakai foto yang lebih kecil.');
      return;
    }
    if (!mounted) return;
    bukaTab(context, 1, info: 'Laporan berhasil dikirim');
  }

  Widget _pilihanStatus(String label) {
    final aktif = _status == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _status = label),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: aktif ? AppColors.primaryLight : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: aktif ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: aktif ? AppColors.primary : AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: aktif ? AppColors.primary : AppColors.hint,
                  ),
                ),
                alignment: Alignment.center,
                child: aktif
                    ? const AppIcon('check', size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: aktif ? AppColors.primary : AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String teks) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          teks,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            AppHeader(
              title: 'Form Laporan',
              onProfile: () => dialogProfil(context),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Nama Barang',
              hintText: 'Contoh: Dompet kulit coklat',
              controller: _namaCtrl,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Kategori',
              hintText: 'Pilih kategori',
              controller: _kategoriCtrl,
              readOnly: true,
              onTap: _pilihKategori,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Warna',
              hintText: 'Contoh: Coklat',
              controller: _warnaCtrl,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Lokasi',
              hintText: 'Lokasi barang hilang/ditemukan',
              controller: _lokasiCtrl,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Tanggal',
              hintText: 'DD/MM/YYYY',
              controller: _tanggalCtrl,
              readOnly: true,
              onTap: _pilihTanggal,
            ),
            const SizedBox(height: 12),
            _label('Status'),
            Row(
              children: [
                _pilihanStatus('Hilang'),
                const SizedBox(width: 12),
                _pilihanStatus('Ditemukan'),
              ],
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Deskripsi',
              hintText: 'Tuliskan ciri-ciri barang...',
              controller: _deskripsiCtrl,
              height: 96,
            ),
            const SizedBox(height: 12),
            _label('Foto Barang'),
            UploadBox(
              height: 130,
              label: 'Ketuk untuk unggah foto',
              base64: _foto,
              onTap: _pilihFoto,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Kirim Laporan',
              onPressed: _kirim,
              loading: _loading,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const UserBottomNav(aktif: 2),
    );
  }
}