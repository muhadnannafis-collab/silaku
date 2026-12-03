import 'package:supabase_flutter/supabase_flutter.dart';

import 'laporan_service.dart';

/// Data yang dibutuhkan halaman admin dalam sekali muat.
class DataAdmin {
  const DataAdmin(this.semua, this.ditinjau);

  final List<Laporan> semua;
  final Set<String> ditinjau;

  /// "Laporan Masuk" = laporan yang belum ditinjau admin.
  List<Laporan> get masuk =>
      semua.where((l) => !ditinjau.contains(l.id)).toList();

  bool sudahDitinjau(Laporan l) => ditinjau.contains(l.id);
}

/// Aksi admin terhadap laporan (aturannya dijaga di server).
class AdminService {
  static Future<DataAdmin> muat() async {
    final semua = await LaporanService.semua();
    final ditinjau = <String>{
      for (final l in semua)
        if (l.ditinjau) l.id,
    };
    return DataAdmin(semua, ditinjau);
  }

  /// Laporan dinyatakan tidak melanggar: tetap tampil, hilang dari "Laporan Masuk".
  static Future<void> tandaiAman(String laporanId) =>
      LaporanService.tandaiDitinjau(laporanId);

  /// Laporan melanggar: dihapus dari aplikasi, pembuatnya diberi tahu,
  /// dan klaim yang sedang berjalan ikut ditutup.
  static Future<void> tindakPelanggaran(Laporan laporan, String alasan) async {
    try {
      await Supabase.instance.client.rpc('admin_hapus_laporan', params: {
        'p_laporan_id': laporan.id,
        'p_alasan': alasan,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }
}