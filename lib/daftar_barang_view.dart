import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'barang_card.dart';
import 'detail_laporan.dart';
import 'laporan_service.dart';
import 'user_nav.dart';
import 'widgets.dart';

/// Tampilan daftar barang yang dipakai bersama oleh Beranda dan Daftar Laporan:
/// header, kotak cari, filter status, dan daftar barang.
class DaftarBarangView extends StatefulWidget {
  const DaftarBarangView({
    super.key,
    required this.judul,
    required this.navAktif,
    this.tombolLapor = false,
    this.infoMessage,
  });

  final String judul;
  final int navAktif;
  final bool tombolLapor;
  final String? infoMessage;

  @override
  State<DaftarBarangView> createState() => _DaftarBarangViewState();
}

class _DaftarBarangViewState extends State<DaftarBarangView> {
  static const _filter = ['Semua', 'Hilang', 'Ditemukan'];

  int _filterAktif = 0;
  String _query = '';
  List<Laporan>? _data;

  @override
  void initState() {
    super.initState();
    _muat();
    final msg = widget.infoMessage;
    if (msg != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showSnack(context, msg);
      });
    }
  }

  Future<void> _muat() async {
    final d = await LaporanService.semua();
    if (mounted) setState(() => _data = d);
  }

  List<Laporan> get _hasil {
    return (_data ?? []).where((b) {
      final cocokStatus =
          _filterAktif == 0 || b.status == _filter[_filterAktif];
      final cocokCari =
          b.nama.toLowerCase().contains(_query.trim().toLowerCase());
      return cocokStatus && cocokCari;
    }).toList();
  }

  Widget _chips() {
    final chips = <Widget>[];
    for (var i = 0; i < _filter.length; i++) {
      final aktif = i == _filterAktif;
      if (i > 0) chips.add(const SizedBox(width: 8));
      chips.add(
        GestureDetector(
          onTap: () => setState(() => _filterAktif = i),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: aktif ? AppColors.primary : AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: aktif ? null : Border.all(color: AppColors.border),
            ),
            child: Text(
              _filter[i],
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: aktif ? AppColors.white : AppColors.text,
              ),
            ),
          ),
        ),
      );
    }
    return Row(children: chips);
  }

  List<Widget> _daftar() {
    if (_data == null) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final hasil = _hasil;
    if (hasil.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Text(
              _data!.isEmpty
                  ? 'Belum ada laporan barang'
                  : 'Barang tidak ditemukan',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
        ),
      ];
    }
    final out = <Widget>[];
    for (var i = 0; i < hasil.length; i++) {
      if (i > 0) out.add(const SizedBox(height: 12));
      final l = hasil[i];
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
            AppHeader(
              title: widget.judul,
              onProfile: () => dialogProfil(context),
            ),
            const SizedBox(height: 12),
            SearchBox(
              hint: 'Cari barang...',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),
            _chips(),
            const SizedBox(height: 12),
            if (widget.tombolLapor) ...[
              AppButton(
                label: '+ Lapor Barang',
                height: 44,
                onPressed: () => bukaTab(context, 2),
              ),
              const SizedBox(height: 12),
            ],
            ..._daftar(),
          ],
        ),
      ),
      bottomNavigationBar: UserBottomNav(aktif: widget.navAktif),
    );
  }
}