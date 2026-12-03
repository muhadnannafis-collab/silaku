import 'package:flutter/material.dart';

import 'daftar_barang_view.dart';

class DaftarLaporanPage extends StatelessWidget {
  const DaftarLaporanPage({super.key, this.infoMessage});

  /// Pesan singkat yang ditampilkan saat halaman dibuka (mis. "Laporan berhasil dikirim").
  final String? infoMessage;

  @override
  Widget build(BuildContext context) {
    return DaftarBarangView(
      judul: 'Daftar Laporan',
      navAktif: 1,
      infoMessage: infoMessage,
    );
  }
}