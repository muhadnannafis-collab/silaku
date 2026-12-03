import 'package:supabase_flutter/supabase_flutter.dart';

import 'foto.dart';

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Contoh: 8 Nov 2026
String formatTanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// Contoh: 08/11/2026
String formatTanggalInput(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Contoh: 14.05
String formatJam(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

/// Contoh: "Baru saja", "5 menit lalu", "2 jam lalu", "Kemarin", "8 Nov 2026"
String waktuRelatif(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Baru saja';
  if (d.inMinutes < 60) return '${d.inMinutes} menit lalu';
  if (d.inHours < 24) return '${d.inHours} jam lalu';
  if (d.inDays < 2) return 'Kemarin';
  return formatTanggal(t);
}

/// Waktu di daftar chat: jam kalau hari ini, "Kemarin", atau tanggal.
String waktuChat(DateTime t) {
  final n = DateTime.now();
  bool sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  if (sama(t, n)) return formatJam(t);
  if (sama(t, n.subtract(const Duration(days: 1)))) return 'Kemarin';
  return formatTanggal(t);
}

const kategoriList = [
  'Dompet',
  'Tas',
  'Kunci',
  'Elektronik',
  'Dokumen / Kartu',
  'Pakaian',
  'Lainnya',
];

class Laporan {
  const Laporan({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.warna,
    required this.lokasi,
    required this.tanggal,
    required this.status,
    required this.deskripsi,
    this.foto,
    this.pelapor = '',
    this.pelaporNama = '',
    this.ditinjau = false,
  });

  final String id;
  final String nama;
  final String kategori;
  final String warna;
  final String lokasi;
  final DateTime tanggal;
  final String status; // 'Hilang' atau 'Ditemukan'
  final String deskripsi;

  /// Saat membuat laporan: foto dalam base64. Saat dibaca dari server: URL foto.
  final String? foto;
  final String pelapor; // ID pengguna pembuat laporan
  final String pelaporNama;
  final bool ditinjau; // sudah ditandai aman oleh admin

  factory Laporan.fromRow(Map<String, dynamic> r) => Laporan(
        id: r['id'] as String,
        nama: r['nama'] as String,
        kategori: r['kategori'] as String,
        warna: r['warna'] as String,
        lokasi: r['lokasi'] as String,
        tanggal: DateTime.parse(r['tanggal'] as String),
        status: r['status'] as String,
        deskripsi: r['deskripsi'] as String,
        foto: r['foto'] as String?,
        pelapor: r['pelapor_id'] as String,
        pelaporNama: r['pelapor_nama'] as String,
        ditinjau: r['ditinjau'] as bool,
      );
}

/// Laporan barang, disimpan di Supabase.
class LaporanService {
  static SupabaseClient get _db => Supabase.instance.client;

  /// Semua laporan, terbaru di atas.
  static Future<List<Laporan>> semua() async {
    final rows =
        await _db.from('laporan').select().order('created_at', ascending: false);
    return rows.map<Laporan>(Laporan.fromRow).toList();
  }

  static Future<void> tambah(Laporan laporan) async {
    String? urlFoto;
    if (laporan.foto != null) {
      urlFoto = await unggahFoto(laporan.foto!, folder: 'laporan');
    }
    await _db.from('laporan').insert({
      'nama': laporan.nama,
      'kategori': laporan.kategori,
      'warna': laporan.warna,
      'lokasi': laporan.lokasi,
      'tanggal': laporan.tanggal.toIso8601String().substring(0, 10),
      'status': laporan.status,
      'deskripsi': laporan.deskripsi,
      'foto': urlFoto,
      'pelapor_id': laporan.pelapor,
    });
  }

  /// ID laporan yang sudah ditinjau admin (ditandai aman).
  static Future<Set<String>> idDitinjau() async {
    final rows = await _db.from('laporan').select('id').eq('ditinjau', true);
    return rows.map<String>((r) => r['id'] as String).toSet();
  }

  /// Khusus admin: menandai laporan aman.
  static Future<void> tandaiDitinjau(String id) async {
    await _db.rpc('admin_tandai_aman', params: {'p_laporan_id': id});
  }
}