import 'package:flutter/material.dart';

import 'daftar_barang_view.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DaftarBarangView(
      judul: 'Temu Barang',
      navAktif: 0,
      tombolLapor: true,
    );
  }
}