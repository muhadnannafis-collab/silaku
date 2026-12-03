import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';
import 'foto.dart';
import 'laporan_service.dart';

/// Kesalahan yang pesannya boleh langsung ditampilkan ke pengguna.
class KlaimException implements Exception {
  const KlaimException(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}

class StatusKlaim {
  static const menunggu = 'Menunggu';
  static const disetujui = 'Disetujui';
  static const ditolak = 'Ditolak';
  static const ditutup = 'Ditutup';
  static const selesai = 'Selesai';
}

DateTime _waktu(dynamic v) => DateTime.parse(v as String).toLocal();

class Klaim {
  const Klaim({
    required this.id,
    required this.laporanId,
    required this.laporanNama,
    required this.laporanStatus,
    required this.pelapor,
    required this.pelaporNama,
    required this.pengklaim,
    required this.pengklaimNama,
    required this.deskripsi,
    required this.bukti,
    required this.status,
    required this.waktu,
  });

  final String id;
  final String laporanId; // kosong kalau laporannya sudah dihapus
  final String laporanNama;
  final String laporanStatus; // status laporan: 'Hilang' / 'Ditemukan'
  final String pelapor; // pembuat laporan (yang memeriksa klaim)
  final String pelaporNama;
  final String pengklaim; // yang mengajukan klaim
  final String pengklaimNama;
  final String deskripsi;
  final String bukti; // URL foto bukti
  final String status;
  final DateTime waktu;

  /// Pemilik asli barang = yang menekan "Barang Diterima".
  /// - Laporan "Ditemukan": barang milik pengklaim.
  /// - Laporan "Hilang": barang milik pembuat laporan.
  String get pemilik => laporanStatus == 'Ditemukan' ? pengklaim : pelapor;

  bool get aktif =>
      status == StatusKlaim.menunggu || status == StatusKlaim.disetujui;

  factory Klaim.fromRow(Map<String, dynamic> r) => Klaim(
        id: r['id'] as String,
        laporanId: (r['laporan_id'] as String?) ?? '',
        laporanNama: r['laporan_nama'] as String,
        laporanStatus: r['laporan_status'] as String,
        pelapor: r['pelapor_id'] as String,
        pelaporNama: r['pelapor_nama'] as String,
        pengklaim: r['pengklaim_id'] as String,
        pengklaimNama: r['pengklaim_nama'] as String,
        deskripsi: r['deskripsi'] as String,
        bukti: r['bukti'] as String,
        status: r['status'] as String,
        waktu: _waktu(r['created_at']),
      );
}

class Pesan {
  const Pesan({
    required this.id,
    required this.klaimId,
    required this.pengirim,
    required this.teks,
    required this.waktu,
  });

  final String id;
  final String klaimId;
  final String pengirim; // kosong = pesan sistem
  final String teks;
  final DateTime waktu;

  bool get sistem => pengirim.isEmpty;

  factory Pesan.fromRow(Map<String, dynamic> r) => Pesan(
        id: r['id'] as String,
        klaimId: r['klaim_id'] as String,
        pengirim: (r['pengirim_id'] as String?) ?? '',
        teks: r['teks'] as String,
        waktu: _waktu(r['created_at']),
      );
}

class Notif {
  const Notif({
    required this.id,
    required this.untuk,
    required this.judul,
    required this.isi,
    required this.klaimId,
    required this.jenis,
    required this.waktu,
    required this.dibaca,
  });

  final String id;
  final String untuk;
  final String judul;
  final String isi;
  final String klaimId; // kosong = notifikasi tanpa chat
  final String jenis; // klaim, setuju, tolak, selesai, tutup, pesan, pelanggaran
  final DateTime waktu;
  final bool dibaca;

  factory Notif.fromRow(Map<String, dynamic> r) => Notif(
        id: r['id'] as String,
        untuk: r['untuk_id'] as String,
        judul: r['judul'] as String,
        isi: r['isi'] as String,
        klaimId: (r['klaim_id'] as String?) ?? '',
        jenis: r['jenis'] as String,
        waktu: _waktu(r['created_at']),
        dibaca: r['dibaca'] as bool,
      );
}

class ChatItem {
  const ChatItem({
    required this.klaim,
    required this.namaLawan,
    required this.preview,
    required this.waktu,
    required this.belumDibaca,
  });

  final Klaim klaim;
  final String namaLawan;
  final String preview;
  final DateTime waktu;
  final bool belumDibaca;
}

/// Klaim, chat, dan notifikasi lewat Supabase.
/// Aturan penting (siapa boleh menyetujui, dll.) dijaga di server (lihat supabase.sql).
class KlaimService {
  static SupabaseClient get _db => Supabase.instance.client;

  static Future<dynamic> _rpc(String fungsi, Map<String, dynamic> params) async {
    try {
      return await _db.rpc(fungsi, params: params);
    } on PostgrestException catch (e) {
      throw KlaimException(e.message);
    }
  }

  // ---------- klaim ----------

  static Future<Klaim?> cari(String id) async {
    final row = await _db.from('klaim').select().eq('id', id).maybeSingle();
    return row == null ? null : Klaim.fromRow(row);
  }

  /// Mengajukan klaim. [bukti] berupa foto base64.
  static Future<String> ajukan({
    required Laporan laporan,
    required AppUser user,
    required String deskripsi,
    required String bukti,
  }) async {
    if (laporan.pelapor == user.identifier) {
      throw const KlaimException('Kamu tidak bisa mengklaim laporanmu sendiri');
    }
    String url;
    try {
      url = await unggahFoto(bukti, folder: 'bukti');
    } on StorageException catch (e) {
      throw KlaimException('Gagal mengunggah foto: ${e.message}');
    }
    final id = await _rpc('ajukan_klaim', {
      'p_laporan_id': laporan.id,
      'p_deskripsi': deskripsi,
      'p_bukti': url,
    });
    return id as String;
  }

  /// Pembuat laporan menyetujui klaim.
  static Future<void> setujui(String klaimId, String oleh) =>
      _rpc('setujui_klaim', {'p_klaim_id': klaimId});

  /// Pembuat laporan menolak klaim (alasan wajib).
  static Future<void> tolak(String klaimId, String oleh, String alasan) =>
      _rpc('tolak_klaim', {'p_klaim_id': klaimId, 'p_alasan': alasan});

  /// Pemilik asli barang menekan "Barang Diterima": klaim selesai, laporan dihapus.
  static Future<void> selesai(String klaimId, String oleh) =>
      _rpc('selesai_klaim', {'p_klaim_id': klaimId});

  // ---------- chat ----------

  static Future<List<Pesan>> pesanDari(String klaimId) async {
    final rows = await _db
        .from('pesan')
        .select()
        .eq('klaim_id', klaimId)
        .order('created_at', ascending: true);
    return rows.map<Pesan>(Pesan.fromRow).toList();
  }

  static Future<void> kirimPesan(Klaim k, AppUser dari, String teks) =>
      _rpc('kirim_pesan', {'p_klaim_id': k.id, 'p_teks': teks});

  /// Menandai chat sudah dibaca + notifikasi chat itu ikut dibaca.
  static Future<void> tandaiDibaca(String user, String klaimId) =>
      _rpc('tandai_chat_dibaca', {'p_klaim_id': klaimId});

  static Future<List<ChatItem>> daftarChat(String user) async {
    final klaimRows = await _db.from('klaim').select();
    final klaim = klaimRows.map<Klaim>(Klaim.fromRow).toList();
    if (klaim.isEmpty) return [];

    final ids = klaim.map((k) => k.id).toList();
    final pesanRows = await _db.from('pesan').select().inFilter('klaim_id', ids);
    final pesan = pesanRows.map<Pesan>(Pesan.fromRow).toList();

    final bacaRows = await _db.from('chat_baca').select().eq('user_id', user);
    final baca = <String, DateTime>{
      for (final r in bacaRows) r['klaim_id'] as String: _waktu(r['waktu']),
    };

    final hasil = <ChatItem>[];
    for (final k in klaim) {
      final p = pesan.where((e) => e.klaimId == k.id).toList()
        ..sort((a, b) => a.waktu.compareTo(b.waktu));

      String preview;
      DateTime waktu;
      String terakhirOleh;
      if (p.isEmpty) {
        preview = 'Klaim: ${k.laporanNama}';
        waktu = k.waktu;
        terakhirOleh = k.pengklaim;
      } else {
        final l = p.last;
        waktu = l.waktu;
        terakhirOleh = l.pengirim;
        preview = l.sistem
            ? l.teks
            : (l.pengirim == user ? 'Kamu: ${l.teks}' : l.teks);
      }

      final dibaca = baca[k.id];
      final belum =
          terakhirOleh != user && (dibaca == null || waktu.isAfter(dibaca));

      hasil.add(ChatItem(
        klaim: k,
        namaLawan: user == k.pelapor ? k.pengklaimNama : k.pelaporNama,
        preview: preview,
        waktu: waktu,
        belumDibaca: belum,
      ));
    }
    hasil.sort((a, b) => b.waktu.compareTo(a.waktu));
    return hasil;
  }

  static Future<bool> adaChatBelumDibaca(String user) async =>
      (await daftarChat(user)).any((c) => c.belumDibaca);

  // ---------- notifikasi ----------

  static Future<List<Notif>> notifUntuk(String user) async {
    final rows = await _db
        .from('notif')
        .select()
        .eq('untuk_id', user)
        .order('created_at', ascending: false);
    return rows.map<Notif>(Notif.fromRow).toList();
  }

  static Future<bool> adaNotifBelumDibaca(String user) async {
    final rows = await _db
        .from('notif')
        .select('id')
        .eq('untuk_id', user)
        .eq('dibaca', false)
        .limit(1);
    return rows.isNotEmpty;
  }

  static Future<void> tandaiNotifDibaca(String notifId) async {
    await _db.from('notif').update({'dibaca': true}).eq('id', notifId);
  }

  static Future<void> tandaiSemuaNotifDibaca(String user) async {
    await _db
        .from('notif')
        .update({'dibaca': true})
        .eq('untuk_id', user)
        .eq('dibaca', false);
  }
}