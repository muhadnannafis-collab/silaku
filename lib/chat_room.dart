import 'dart:async';

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'auth_service.dart';
import 'klaim_service.dart';
import 'laporan_service.dart';
import 'widgets.dart';

/// Ruang chat untuk satu klaim: kartu bukti, pesan, dan tombol keputusan.
class ChatRoomPage extends StatefulWidget {
  const ChatRoomPage({super.key, required this.klaimId});

  final String klaimId;

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  Klaim? _k;
  AppUser? _me;
  List<Pesan> _pesan = [];
  bool _busy = false;
  bool _tidakAda = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _muat(keBawah: true);
    // Cek pesan baru setiap 3 detik.
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _muat({bool keBawah = false}) async {
    final me = await AuthService.currentUser();
    final k = await KlaimService.cari(widget.klaimId);
    if (!mounted) return;
    if (me == null || k == null) {
      setState(() => _tidakAda = true);
      return;
    }
    final p = await KlaimService.pesanDari(k.id);
    await KlaimService.tandaiDibaca(me.identifier, k.id);
    if (!mounted) return;
    setState(() {
      _me = me;
      _k = k;
      _pesan = p;
      _tidakAda = false;
    });
    if (keBawah) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    }
  }

  void _keBawah() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _poll() async {
    if (_busy || !mounted || _k == null || _me == null) return;
    try {
      final k = await KlaimService.cari(widget.klaimId);
      if (k == null || !mounted) return;
      final p = await KlaimService.pesanDari(k.id);
      if (!mounted) return;
      if (p.length != _pesan.length || k.status != _k!.status) {
        final baru = p.length > _pesan.length;
        setState(() {
          _k = k;
          _pesan = p;
        });
        await KlaimService.tandaiDibaca(_me!.identifier, k.id);
        if (baru) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _keBawah());
        }
      }
    } catch (_) {
      // Abaikan gangguan jaringan sesaat.
    }
  }

  Future<void> _jalankan(Future<void> Function() aksi,
      {bool keBawah = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await aksi();
    } on KlaimException catch (e) {
      if (mounted) showSnack(context, e.pesan);
    } catch (_) {
      if (mounted) showSnack(context, 'Terjadi kesalahan. Coba lagi.');
    }
    if (mounted) setState(() => _busy = false);
    await _muat(keBawah: keBawah);
  }

  Future<void> _kirim() async {
    final teks = _ctrl.text.trim();
    if (teks.isEmpty || _k == null || _me == null) return;
    _ctrl.clear();
    await _jalankan(() => KlaimService.kirimPesan(_k!, _me!, teks),
        keBawah: true);
  }

  Future<bool> _konfirmasi(String judul, String isi, String tombol) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tombol),
          ),
        ],
      ),
    );
    return ya == true;
  }

  Future<String?> _dialogAlasan() {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Tolak klaim'),
          content: TextField(
            controller: c,
            autofocus: true,
            maxLines: 3,
            onChanged: (_) => setS(() {}),
            decoration:
                const InputDecoration(hintText: 'Tulis alasan penolakan...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed:
                  c.text.trim().isEmpty ? null : () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Tolak'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setujui() async {
    final ya = await _konfirmasi(
      'Setujui klaim?',
      'Pastikan bukti sesuai dengan barangnya. Setelah disetujui, klaim lain '
          'untuk laporan ini akan ditutup.',
      'Setujui',
    );
    if (!ya) return;
    await _jalankan(() => KlaimService.setujui(_k!.id, _me!.identifier),
        keBawah: true);
  }

  Future<void> _tolak() async {
    final alasan = await _dialogAlasan();
    if (alasan == null) return;
    await _jalankan(() => KlaimService.tolak(_k!.id, _me!.identifier, alasan),
        keBawah: true);
  }

  Future<void> _diterima() async {
    final ya = await _konfirmasi(
      'Barang sudah diterima?',
      'Laporan akan dihapus dan klaim dinyatakan selesai. '
          'Tindakan ini tidak bisa dibatalkan.',
      'Ya, sudah diterima',
    );
    if (!ya) return;
    await _jalankan(() => KlaimService.selesai(_k!.id, _me!.identifier),
        keBawah: true);
  }

  // ---------- tampilan ----------

  Widget _lencana(String status) {
    Color bg = AppColors.gray;
    Color fg = AppColors.muted;
    if (status == StatusKlaim.menunggu) {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFFB45309);
    } else if (status == StatusKlaim.disetujui) {
      bg = AppColors.greenLight;
      fg = AppColors.green;
    } else if (status == StatusKlaim.ditolak) {
      bg = AppColors.redLight;
      fg = AppColors.red;
    } else if (status == StatusKlaim.selesai) {
      bg = AppColors.primaryLight;
      fg = AppColors.primary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status,
        style:
            TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: fg),
      ),
    );
  }

  Widget _header(Klaim k) {
    final lawan = _me!.identifier == k.pelapor ? k.pengklaimNama : k.pelaporNama;
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: const AppIcon('back', size: 20, color: AppColors.text),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const AppIcon('user', size: 22, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lawan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  k.laporanNama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuKlaim(Klaim k) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pengajuan Klaim',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              _lencana(k.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${k.laporanNama} (laporan ${k.laporanStatus.toLowerCase()})',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          FotoBox(
            width: double.infinity,
            height: 170,
            radius: 12,
            iconSize: 36,
            base64: k.bukti,
          ),
          const SizedBox(height: 10),
          const Text(
            'Deskripsi bukti',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text(k.deskripsi, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            'Diajukan oleh ${k.pengklaimNama} - ${formatTanggal(k.waktu)}, ${formatJam(k.waktu)}',
            style: const TextStyle(fontSize: 11, color: AppColors.hint),
          ),
        ],
      ),
    );
  }

  Widget _gelembung(Pesan p) {
    if (p.sistem) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gray,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                p.teks,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          ),
        ),
      );
    }

    final saya = p.pengirim == _me!.identifier;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: saya ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Column(
            crossAxisAlignment:
                saya ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: saya ? AppColors.primary : AppColors.white,
                  border: saya ? null : Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(saya ? 16 : 4),
                    bottomRight: Radius.circular(saya ? 4 : 16),
                  ),
                ),
                child: Text(
                  p.teks,
                  style: TextStyle(
                    fontSize: 14,
                    color: saya ? AppColors.white : AppColors.text,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatJam(p.waktu),
                style: const TextStyle(fontSize: 10, color: AppColors.hint),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tombol keputusan sesuai peran dan status klaim.
  Widget _panelAksi(Klaim k) {
    final saya = _me!.identifier;
    final pelapor = saya == k.pelapor;
    final pemilik = saya == k.pemilik;

    String? info;
    Widget? tombol;

    if (k.status == StatusKlaim.menunggu) {
      if (pelapor) {
        info = 'Periksa bukti di atas. Setujui jika kamu yakin barangnya cocok.';
        tombol = Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Tolak',
                type: AppButtonType.danger,
                height: 44,
                onPressed: _busy ? null : _tolak,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: 'Setujui',
                height: 44,
                onPressed: _busy ? null : _setujui,
              ),
            ),
          ],
        );
      } else {
        info = 'Menunggu ${k.pelaporNama} memeriksa klaimmu.';
      }
    } else if (k.status == StatusKlaim.disetujui) {
      if (pemilik) {
        info = 'Klaim disetujui. Atur pertemuan lewat chat, lalu tekan tombol '
            'di bawah setelah barangmu kembali.';
        tombol = AppButton(
          label: 'Barang Diterima',
          height: 44,
          onPressed: _busy ? null : _diterima,
        );
      } else {
        info = 'Klaim disetujui. Atur pertemuan lewat chat. Laporan akan '
            'dihapus setelah pemilik barang menekan "Barang Diterima".';
      }
    }

    if (info == null && tombol == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (info != null)
            Text(info,
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          if (info != null && tombol != null) const SizedBox(height: 10),
          if (tombol != null) tombol,
        ],
      ),
    );
  }

  Widget _inputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _kirim(),
              cursorColor: AppColors.primary,
              style: const TextStyle(fontSize: 14, color: AppColors.text),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: AppColors.background,
                hintText: 'Tulis pesan...',
                hintStyle:
                    const TextStyle(fontSize: 14, color: AppColors.hint),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _kirim,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const AppIcon('send', size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tutup(Klaim k) {
    String teks = 'Percakapan ditutup.';
    if (k.status == StatusKlaim.ditolak) {
      teks = 'Klaim ditolak. Percakapan ditutup.';
    } else if (k.status == StatusKlaim.ditutup) {
      teks = 'Klaim ditutup. Percakapan ditutup.';
    } else if (k.status == StatusKlaim.selesai) {
      teks = 'Barang sudah diterima. Laporan telah diselesaikan dan dihapus.';
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Text(
          teks,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final k = _k;

    if (k == null || _me == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: _tidakAda
              ? const Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BackHeader(title: 'Chat'),
                      SizedBox(height: 32),
                      Center(
                        child: Text(
                          'Percakapan tidak ditemukan',
                          style:
                              TextStyle(fontSize: 14, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                )
              : const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(k),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                children: [
                  _kartuKlaim(k),
                  const SizedBox(height: 14),
                  for (final p in _pesan) _gelembung(p),
                ],
              ),
            ),
            _panelAksi(k),
            if (k.aktif) SafeArea(top: false, child: _inputBar()) else _tutup(k),
          ],
        ),
      ),
    );
  }
}